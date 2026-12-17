# -*- coding: utf-8 -*-
"""
窗口示例（Python 2）— 进阶：置顶 / 窗口透明度 / 自定义边框 / POS 改写

【功能说明】
  1. 查询当前桌面
  2. 窗口 1（当前桌面，居中）：
       置顶 top=on、窗口不透明度 85%、三色渐变圆角边框
  3. 窗口 2（后一个桌面，右半边）：
       顶条边框 bmode=top、纯色、窗口不透明度 70%
  4. 2.5 秒后用 POS: 把窗口 1 改成双色渐变、更粗的圆角并取消置顶，
     把窗口 2 的边框和透明度关闭

【外观参数（WINDOW: / POS: 通用）】
  top=on|off                  置顶与否
  wop=10..100 | wop=off       窗口不透明度（%）；off 取消透明度
  border=on|off               是否绘制外部边框（带 b* 参数会自动开启）
  bcolor=RRGGBB[+RRGGBB...]   边框颜色，+ 连接表示渐变
  bmode=full|top              整框 / 顶条
  bthick=0..100               粗细（同 [Border] Thickness 0-100 刻度）
  boffset=0..100              间距（同 [Border] Offset 刻度）
  boffsettop=0..100           顶边额外间距（同 [Border] OffsetTop 刻度）
  bopacity=0..100             边框不透明度（%）
  brounded=on|off             圆角开关
  bradius=N                   圆角半径 px
  短别名：bc= bm= bt= bo= bot= bop= br= brad=

【使用方法】
  python py-style.py
  切到后一个桌面查看窗口 2；2.5 秒后样式变化。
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

    cur = query_desktop(wm_hwnd, hwnd_of_foreground())
    if cur < 1:
        raise SystemExit("查询当前桌面失败（返回 0）")
    nxt = cur + 1 if cur < 9 else cur
    pid = os.getpid()

    # 窗口 1：置顶 + 85% + 三色渐变圆角整框
    root1 = make_window("API-Py-Style1", "top on / opacity 85 / gradient border", "#202830")
    r1 = send_wm(wm_hwnd,
        f"WINDOW:desktop={cur},pid={pid},title=API-Py-Style1,timeout=5000"
        f",top=on,wop=85,border=on,bcolor=FF5555+FFAA00+66CCFF,bmode=full"
        f",bthick=40,boffset=15,bradius=18,brounded=on,bopacity=80"
        f",pos=1/4,1/4,1/2,1/2")
    print("window 1 ->", r1)

    # 窗口 2：后一个桌面右半边 + 顶条边框
    root2 = make_window("API-Py-Style2", "top strip border / opacity 70", "#283020")
    r2 = send_wm(wm_hwnd,
        f"WINDOW:desktop={nxt},pid={pid},title=API-Py-Style2,timeout=5000"
        f",top=off,wop=70,border=on,bcolor=00FF99,bmode=top,bthick=60,bopacity=95"
        f",pos=1/2,0,1/2,1")
    print("window 2 ->", r2)
    if not (r1 and r2):
        print("接口返回 0：查看 wm.log")

    # 取窗口句柄用于 POS: 改写
    def find_by_title(title: str) -> int:
        found = []
        def cb(h, _):
            t = ctypes.create_unicode_buffer(512)
            user32.GetWindowTextW(h, t, 512)
            if t.value == title:
                found.append(h)
            return True
        user32.EnumWindows(ctypes.WINFUNCTYPE(ctypes.c_bool, wintypes.HWND, wintypes.LPARAM)(cb), 0)
        return found[0] if found else 0

    h1 = find_by_title("API-Py-Style1")
    h2 = find_by_title("API-Py-Style2")
    print("handles:", hex(h1) if h1 else 0, hex(h2) if h2 else 0)

    start = time.time()
    phase = 0
    try:
        while root1.winfo_exists() or root2.winfo_exists():
            if root1.winfo_exists():
                root1.update()
            if root2.winfo_exists():
                root2.update()
            if phase == 0 and time.time() - start > 2.5:
                phase = 1
                if h1:
                    p1 = send_wm(wm_hwnd,
                        f"POS:hwnd=0x{h1:X},bcolor=00FF88+0099FF,bthick=50,bradius=24,bopacity=100,top=off")
                    print("POS restyle window 1 ->", p1)
                if h2:
                    p2 = send_wm(wm_hwnd, f"POS:hwnd=0x{h2:X},border=off,wop=off")
                    print("POS clear window 2 ->", p2)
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
