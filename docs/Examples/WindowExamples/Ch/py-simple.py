# -*- coding: utf-8 -*-
"""
窗口示例（Python 1）— 基础：查询所在桌面并在当前/下一桌面打开窗口

【功能说明】
  1. 用 QUERY:DESKTOP 查询脚本运行所在的桌面（取当前前台窗口，通常是终端）
  2. 在当前桌面打开窗口 1（居中）
  3. 在当前桌面的后一个桌面打开窗口 2（屏幕右半边）

【协议格式】
  QUERY:DESKTOP:hwnd=0x...           返回桌面号 1-9
  WINDOW:desktop=N,pid=PID,title=... 打开/投递窗口
    pos=x,y,w,h   分数坐标（1=满，1/2=一半；也支持 0.5 / 50%）
    timeout=ms    等待窗口出现超时（默认 3000）

【工作流程】
  1. find_wm_window() 枚举顶层窗口，按 class=AutoHotkey 且标题含 wm.ahk
     找到隐藏主窗口
  2. query_desktop() 发送 "QUERY:DESKTOP:hwnd=0x..."；wm.ahk 同步返回
     该窗口所在桌面 1-9，取不到时返回 0
  3. 创建并显示窗口 1，立刻发送 WINDOW:desktop=当前桌面,pid=本进程PID,
     title=API-Py-Current,...,pos=1/4,1/4,1/2,1/2（居中）
  4. 创建窗口 2，发送 WINDOW:desktop=当前桌面+1,...,pos=1/2,0,1/2,1
     （后一个桌面的右半边；目标桌面非当前桌面时被隐藏）
  5. 循环刷新两个 Tk 窗口保持存活；关闭全部窗口后脚本退出
  若 wm.ahk 未运行，脚本会提示并退出，不会留下无人管理的窗口。

【返回值】
  WINDOW 返回 1=已执行或已进入等待捕获队列；0=失败或格式错误；
  -1 表示没找到 wm.ahk 或发送超时。

【预期结果】
  当前桌面居中看到 API-Py-Current；切到后一个桌面，右侧半边是 API-Py-Next。

【常见问题】
  - 查询返回 0：确认 wm.ahk 正在运行，且运行脚本的终端是前台窗口
  - 标题匹配失败：title 必须与 Tk 窗口标题完全一致（包含匹配也可，但
    不要和已有窗口重名）；也可以用 hwnd= 直接指定窗口句柄
  - 窗口没被隐藏到别的桌面：脚本进程 PID 应保持不变（本脚本用 os.getpid）

【使用方法】
  在终端里运行：python py-simple.py
  切到后一个桌面，可看到右半边的窗口 2；关闭所有窗口后脚本退出。
"""
import ctypes
import os
import time
import tkinter as tk
from ctypes import wintypes

# ------------------------------------------------------------------------------
# 通用辅助函数 —— 可直接复制到自己的 Python 脚本中使用
# ------------------------------------------------------------------------------
# WM_COPYDATA 结构体：dwData / cbData(字节数) / lpData(UTF-16 缓冲指针)
class COPYDATASTRUCT(ctypes.Structure):
    _fields_ = [
        ("dwData", ctypes.c_size_t),
        ("cbData", wintypes.DWORD),
        ("lpData", ctypes.c_void_p),
    ]

user32 = ctypes.windll.user32
user32.SendMessageW.restype = ctypes.c_ssize_t
user32.SendMessageW.argtypes = [
    wintypes.HWND, wintypes.UINT, wintypes.WPARAM, wintypes.LPARAM
]
user32.GetForegroundWindow.restype = wintypes.HWND


def find_wm_window() -> int:
    """找到 wm.ahk 的隐藏主窗口（class=AutoHotkey，标题含 wm.ahk）。"""
    found = []

    def cb(h, _):
        cls = ctypes.create_unicode_buffer(128)
        title = ctypes.create_unicode_buffer(600)
        user32.GetClassNameW(h, cls, 128)
        user32.GetWindowTextW(h, title, 600)
        if cls.value == "AutoHotkey" and "wm.ahk" in title.value.lower():
            found.append(h)
        return True

    user32.EnumWindows(ctypes.WINFUNCTYPE(ctypes.c_bool, wintypes.HWND, wintypes.LPARAM)(cb), 0)
    return found[0] if found else 0


def send_wm(wm_hwnd: int, text: str, sender: int = 0) -> int:
    """发送 WM_COPYDATA，返回值即接口 LRESULT（WINDOW/POS=1，QUERY=桌面号）。"""
    buf = ctypes.create_unicode_buffer(len(text) + 1)
    buf.value = text
    cds = COPYDATASTRUCT(0, (len(text) + 1) * 2, ctypes.cast(buf, ctypes.c_void_p).value)
    return int(user32.SendMessageW(wm_hwnd, 0x4A, sender, ctypes.addressof(cds)))


def query_desktop(wm_hwnd: int, hwnd: int) -> int:
    """查询某个窗口所在桌面（1-9，0=未知）。"""
    return send_wm(wm_hwnd, f"QUERY:DESKTOP:hwnd={hwnd}")


def hwnd_of_foreground() -> int:
    """当前前台窗口句柄（通常就是运行脚本的终端/编辑器窗口）。"""
    return int(user32.GetForegroundWindow())

# ------------------------------------------------------------------------------
# Tk 窗口工厂：创建普通顶层窗口（独立 Tk 实例，避免 owner 关系影响跨桌面隐藏）
# ------------------------------------------------------------------------------
def make_window(title: str, subtitle: str, bg: str = "#202830"):
    root = tk.Tk()
    root.title(title)
    root.geometry("520x360+120+120")
    root.configure(bg=bg)
    tk.Label(root, text=title, bg=bg, fg="white",
             font=("Segoe UI", 16)).pack(pady=(80, 8))
    tk.Label(root, text=subtitle, bg=bg, fg="#9aa0a6",
             font=("Segoe UI", 10)).pack()
    root.update()   # 确保 HWND 已创建
    return root


def main() -> None:
    wm_hwnd = find_wm_window()
    if not wm_hwnd:
        raise SystemExit("未找到正在运行的 wm.ahk（hidden AutoHotkey window）")

    # 1. 查询当前桌面
    fg = hwnd_of_foreground()
    cur = query_desktop(wm_hwnd, fg)
    print(f"foreground hwnd=0x{fg:x}, current desktop={cur}")
    if cur < 1:
        raise SystemExit("查询当前桌面失败（返回 0）")
    nxt = cur + 1
    if nxt > 9:
        raise SystemExit(f"当前桌面 {cur} 已是 9，没有后一个桌面")

    pid = os.getpid()

    # 2. 当前桌面窗口（居中）
    root1 = make_window("API-Py-Current", "Python API window / current desktop")
    r1 = send_wm(wm_hwnd, f"WINDOW:desktop={cur},pid={pid},title=API-Py-Current,"
                          f"timeout=5000,pos=1/4,1/4,1/2,1/2")
    print("window 1 ->", r1)

    # 3. 后一个桌面窗口（屏幕右半边）
    root2 = make_window("API-Py-Next", "Python API window / next desktop, right half", "#283020")
    r2 = send_wm(wm_hwnd, f"WINDOW:desktop={nxt},pid={pid},title=API-Py-Next,"
                          f"timeout=5000,pos=1/2,0,1/2,1")
    print("window 2 ->", r2)
    if not (r1 and r2):
        print("接口返回 0：指令格式有误或窗口未被捕获，查看 wm.log")

    try:
        while root1.winfo_exists() or root2.winfo_exists():
            if root1.winfo_exists():
                root1.update()
            if root2.winfo_exists():
                root2.update()
            time.sleep(0.02)
    except KeyboardInterrupt:
        pass
    finally:
        for r in (root1, root2):
            try:
                r.destroy()
            except Exception:
                pass


if __name__ == "__main__":
    main()
