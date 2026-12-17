#Requires AutoHotkey v2.0
#SingleInstance Off
Persistent
; ==============================================================================
; 窗口示例 3 — 外观：置顶 / 窗口透明度 / 自定义边框
; ==============================================================================
;
; 【功能说明】
;   三个窗口都在当前桌面，分别演示：
;     A: 置顶 + 窗口不透明度 85% + 纯色圆角整框
;     B: 渐变圆角整框（三色）+ 窗口不透明度 70%
;     C: 置顶 + 顶条边框（bmode=top）
;   稍后通过 POS: 指令改写 A 的边框并关闭 B 的边框/置顶/透明度。
;
; 【外观参数（WINDOW: 和 POS: 通用，全部可选）】
;   top=on|off                  置顶（AlwaysOnTop）与否
;   wop=10..100 | wop=off       窗口不透明度（%）；off 取消透明度
;   border=on|off               是否绘制外部边框（省略时若带 b* 参数则自动开启）
;   bcolor=RRGGBB[+RRGGBB...]   边框颜色；用 + 连接多个颜色表示渐变
;   bmode=full|top              整框 / 顶条
;   bthick=0..100               粗细，与 [Border] Thickness 同为 0-100 刻度
;   boffset=0..100              间距（外扩），同 [Border] Offset 刻度
;   boffsettop=0..100           顶边额外外扩，同 [Border] OffsetTop 刻度
;   bopacity=0..100             边框不透明度（%）
;   brounded=on|off             圆角开关（同 RoundedCorners）
;   bradius=N                   圆角半径 px（同 Radius）
;   短别名：bc= bm= bt= bo= bot= bop= br= brad=
;   省略的参数回退到 wm_config.ini 的 [Border]/[Theme] 当前值（默认色 BorderDrag）。
;
; 【与 PUT/置顶边框的区别】
;   外部边框属于外部接口，由统一边框引擎跟随窗口 z-order 并被上方窗口裁剪，
;   不写入 AlwaysVisible / PinBorder，也不影响 Alt+T 状态。
;
; 【使用方法】
;   双击运行后切到当前桌面查看；几秒后 A/B 会被 POS: 改样式。
; ==============================================================================

global ChildGui := ""

; 子窗口模式：本脚本被自已以 --child <名称> 启动时，创建一个普通窗口并保持运行
if (A_Args.Length >= 2 && A_Args[1] = "--child") {
    CreateChildWindow(A_Args[2])
    return
}

Main()

Main() {
    pidA := AHK_WM_LaunchChild("StyleA")
    pidB := AHK_WM_LaunchChild("StyleB")
    pidC := AHK_WM_LaunchChild("StyleC")
    Sleep(50)

    ; ---- 窗口 A：置顶 + 85% 不透明 + 纯色圆角整框 ----
    ra := AHK_WM_Send("WINDOW:pid=" pidA ",title=StyleA,timeout=5000"
        . ",top=on,wop=85,border=on,bcolor=FF5555,bmode=full"
        . ",bthick=30,boffset=10,boffsettop=5,bradius=12,brounded=on,bopacity=90"
        . ",pos=0,1/4,1/2,1/2")

    ; ---- 窗口 B：三色渐变圆角整框 + 70% 不透明 ----
    rb := AHK_WM_Send("WINDOW:pid=" pidB ",title=StyleB,timeout=5000"
        . ",top=off,wop=70,border=on,bcolor=FF5555+FFAA00+66CCFF,bmode=full"
        . ",bthick=40,boffset=15,bradius=18,brounded=on,bopacity=75"
        . ",pos=1/2,1/4,1/2,1/2")

    ; ---- 窗口 C：置顶 + 顶条边框 ----
    rc := AHK_WM_Send("WINDOW:pid=" pidC ",title=StyleC,timeout=5000"
        . ",top=on,wop=100,border=on,bcolor=00FF99,bmode=top,bthick=60,bopacity=100"
        . ",pos=1/4,0,1/2,1/8")

    Sleep(2500)
    ; ---- POS: 改写已存在窗口的样式 ----
    hA := 0, hB := 0
    try hA := WinExist("ahk_pid " pidA " ahk_class AutoHotkeyGUI")
    try hB := WinExist("ahk_pid " pidB " ahk_class AutoHotkeyGUI")
    p1 := 0, p2 := 0
    if hA
        p1 := AHK_WM_Send("POS:hwnd=" Format("0x{:X}", hA)
            . ",bcolor=00FF88+0099FF,bthick=50,bradius=24,bopacity=100,top=off")
    if hB
        p2 := AHK_WM_Send("POS:hwnd=" Format("0x{:X}", hB) ",border=off,wop=off")

    MsgBox("WINDOW 返回: A=" ra " B=" rb " C=" rc "`n"
         . "POS 返回: 改A=" p1 " 关B=" p2,
         "Window Example 3", "Iconi")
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
