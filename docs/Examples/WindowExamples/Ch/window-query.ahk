#Requires AutoHotkey v2.0
#SingleInstance Off
Persistent
; ==============================================================================
; 窗口示例 4 — 组合：QUERY:DESKTOP + 当前/下一桌面 + 样式
; ==============================================================================
;
; 【功能说明】
;   1. 先创建一个小面板窗口，用 QUERY:DESKTOP 查询它在哪个桌面（当前桌面）
;   2. 在当前桌面打开窗口 A（居中、渐变圆角边框、置顶、85% 不透明）
;   3. 在后一个桌面打开窗口 B（右半边、纯色边框）
;   4. 如果当前桌面已是 9，则不打开后一个桌面
;
; 【查询接口】
;   QUERY:DESKTOP                使用发送方窗口（WM_COPYDATA 的 wParam）
;   QUERY:DESKTOP:hwnd=0x...     指定窗口
;   QUERY:DESKTOP:pid=N          指定进程（取该进程第一个可见有标题窗口）
;   返回值 = 桌面号 1-9；0 = 未知
;   常驻窗口（置顶/固定）返回当前桌面；普通窗口返回所属桌面。
;
; 【提示】
;   如果要在 Python / PowerShell 中查询“当前终端所在桌面”，先取前台窗口
;   句柄（GetForegroundWindow），再用 QUERY:DESKTOP:hwnd=0x... 查询。
; ==============================================================================

global ChildGui := ""

; 子窗口模式：本脚本被自已以 --child <名称> 启动时，创建一个普通窗口并保持运行
if (A_Args.Length >= 2 && A_Args[1] = "--child") {
    CreateChildWindow(A_Args[2])
    return
}

Main()

Main() {
    ; 小面板窗口：用来演示查询自身所在桌面
    panel := Gui("+AlwaysOnTop -Resize", "QueryPanel")
    panel.BackColor := "202830"
    panel.SetFont("s12 cFFFFFF", "Segoe UI")
    panel.AddText("x20 y20 w320 h80 Center", "QUERY:DESKTOP 面板")
    panel.Show("w360 h120")

    cur := AHK_WM_QueryDesktop(panel.Hwnd)
    if (cur < 1) {
        MsgBox("查询桌面失败（返回 " cur "）", "Window Example 4", "Iconx")
        ExitApp
    }
    next := cur + 1

    pidA := AHK_WM_LaunchChild("QueryA")
    pidB := AHK_WM_LaunchChild("QueryB")
    Sleep(50)

    ra := AHK_WM_Send("WINDOW:desktop=" cur ",pid=" pidA ",title=QueryA,timeout=5000"
        . ",top=on,wop=85,border=on,bcolor=FF5555+FFAA00,bmode=full"
        . ",bthick=35,boffset=12,bradius=16,bopacity=85,pos=1/4,1/4,1/2,1/2")

    rb := 0
    if (next <= 9)
        rb := AHK_WM_Send("WINDOW:desktop=" next ",pid=" pidB ",title=QueryB,timeout=5000"
            . ",border=on,bcolor=00CCFF,bmode=full,bthick=25,boffset=8,bradius=10,bopacity=90"
            . ",pos=1/2,0,1/2,1")

    MsgBox("当前桌面 = " cur "`n"
         . "A -> 桌面 " cur " 居中       ret=" ra "`n"
         . "B -> 桌面 " next " 右半边     ret=" rb,
         "Window Example 4", "Iconi")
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
