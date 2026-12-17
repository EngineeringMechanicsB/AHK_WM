#Requires AutoHotkey v2.0
#SingleInstance Off
Persistent
; ==============================================================================
; 窗口示例 1 — 最基础：把新窗口投递到指定桌面
; ==============================================================================
;
; 【功能说明】
;   启动一个普通窗口 A，然后用 WINDOW: 接口把它放到桌面 2。
;   如果当前就在桌面 2 会直接看到它；否则它会被隐藏，切到桌面 2 时显示。
;
; 【协议格式】
;   WINDOW:<键=值,...>
;     desktop=N   目标桌面 1-9（省略 = 当前桌面）
;     pid=N       新窗口所属进程 PID（异步等待窗口出现）
;     hwnd=0x...  直接指定已存在的窗口句柄（与 pid 二选一）
;     title=文本  进一步限定窗口标题（包含匹配）
;     timeout=ms  等待窗口出现的超时，默认 3000，最大 60000
;   返回 1 = 已执行或已进入等待捕获队列。
;
; 【使用方法】
;   1. AHK_WM (wm.ahk) 必须正在运行
;   2. 双击运行本脚本，弹窗提示返回结果
;   3. 切到桌面 2，应能看到窗口 SimpleA
;   4. 关闭窗口 SimpleA 即可清理
;
; 【后续示例】
;   window-position.ahk —— 分数定位 / monitor / 自动平铺
;   window-style.ahk    —— 置顶 / 边框颜色渐变 / 圆角粗细 / 透明度
;   window-query.ahk    —— 查询窗口所在桌面
; ==============================================================================

global ChildGui := ""

; 子窗口模式：本脚本被自已以 --child <名称> 启动时，创建一个普通窗口并保持运行
if (A_Args.Length >= 2 && A_Args[1] = "--child") {
    CreateChildWindow(A_Args[2])
    return
}

Main()

Main() {
    pidA := AHK_WM_LaunchChild("SimpleA")
    ; pid 匹配：请求会立即发出，窗口出现时由接口捕获
    res := AHK_WM_Send("WINDOW:desktop=2,pid=" pidA ",title=SimpleA,timeout=5000")
    MsgBox("已发送指令到 wm.ahk`n窗口 SimpleA -> 桌面 2`n返回: " res
        . "`n`n切到桌面 2 查看（1=已执行/已受理，-1=未找到 wm.ahk）",
        "Window Example 1", "Iconi")
    ExitApp
}

CreateChildWindow(name) {
    global ChildGui
    ChildGui := Gui("+Resize", name)
    ChildGui.BackColor := "202830"
    ChildGui.SetFont("s16 cFFFFFF", "Segoe UI")
    ChildGui.AddText("x20 y20 w460 h100 Center", "窗口 " name)
    ChildGui.SetFont("s10 cAAAAAA", "Segoe UI")
    ChildGui.AddText("x20 y130 w460 h30 Center", "通过 AHK_WM 外部接口打开")
    ChildGui.Show("w500 h220")
}

; ------------------------------------------------------------------------------
; AHK_WM_Send(payload) —— 通用辅助函数，可直接复制到你的脚本中使用
; ------------------------------------------------------------------------------
; 参数：
;   payload — 发送给 wm.ahk 的消息文本（UTF-16）
; 返回值：
;   WINDOW:/POS: 返回 1=已执行或已受理，0=失败，-1=未找到 wm.ahk
;   QUERY:DESKTOP 返回桌面编号（1-9），0=未知
;
; 实现细节：
;   1. 通过 DetectHiddenWindows 找到隐藏的 wm.ahk 主窗口
;   2. 按 WM_COPYDATA 要求构造 COPYDATASTRUCT（dwData=0）
;   3. wParam 传本脚本窗口句柄（接口用于排除调用者自身窗口）
; ------------------------------------------------------------------------------
AHK_WM_Send(payload) {
    DetectHiddenWindows(true)
    h := WinExist("wm.ahk ahk_class AutoHotkey")
    if !h
        return -1
    size := (StrLen(payload) + 1) * 2
    buf  := Buffer(size, 0)
    StrPut(payload, buf, "UTF-16")
    cds := Buffer(A_PtrSize * 3, 0)
    NumPut("Ptr",  0,       cds, 0)
    NumPut("UInt", size,    cds, A_PtrSize)
    NumPut("Ptr",  buf.Ptr, cds, A_PtrSize * 2)
    res := 0
    ok := DllCall("User32\SendMessageTimeoutW", "Ptr", h, "UInt", 0x4A
        , "Ptr", A_ScriptHwnd, "Ptr", cds.Ptr
        , "UInt", 0x2, "UInt", 3000, "UInt*", &res, "Ptr")
    return ok ? res : -1
}

; 查询某个窗口所在的虚拟桌面（1-9，0=未知）
AHK_WM_QueryDesktop(hwnd) {
    return AHK_WM_Send("QUERY:DESKTOP:hwnd=" Format("0x{:X}", hwnd))
}

; 启动一个本脚本的子窗口进程（模拟一个普通应用窗口），返回 PID
AHK_WM_LaunchChild(tag) {
    pid := 0
    Run('"' A_AhkPath '" "' A_ScriptFullPath '" --child ' tag, A_ScriptDir, , &pid)
    return pid
}
