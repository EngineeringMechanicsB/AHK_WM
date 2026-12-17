#Requires AutoHotkey v2.0
#SingleInstance Off
Persistent
; ==============================================================================
; 窗口示例 2 — 位置：分数坐标 / 显示器 / 自动平铺
; ==============================================================================
;
; 【功能说明】
;   演示 WINDOW: 的定位参数：
;     A: 桌面 2 居中            pos=1/4,1/4,1/2,1/2
;     B: 桌面 3 右半边          pos=1/2,0,1/2,1
;     C: 桌面 4 不传 pos，tile=on（切到桌面 4 时自动平铺）
;
; 【定位写法（与配置文件写法对齐）】
;   pos=x,y,w,h   四个分数，相对目标显示器的工作区（扣除状态栏）
;     x=0,y=0      左上角
;     w=1,h=1      占满整个工作区（等同于 Rules 里的 X=1,Y=1）
;     1/2 = 一半；也可写 0.5 或 50%
;   x= / y= / w= / h=  也可拆开单传，缺省值分别为 0,0,1,1
;   mon=N         定位/平铺参照的显示器编号；也支持 mon=cursor / mon=primary
;                 省略时使用窗口当前所在显示器，否则主屏
;   tile=on       定位后对 mon 执行智能平铺
;                 目标桌面非当前桌面时，记录到切过去后再平铺
;                 若目标桌面处于 WTM/卷轴模式，位置与平铺交给 WTM 自动布局
;
; 【使用方法】
;   双击运行，然后依次切到桌面 2 / 3 / 4 查看效果。
; ==============================================================================

global ChildGui := ""

; 子窗口模式：本脚本被自已以 --child <名称> 启动时，创建一个普通窗口并保持运行
if (A_Args.Length >= 2 && A_Args[1] = "--child") {
    CreateChildWindow(A_Args[2])
    return
}

Main()

Main() {
    pidA := AHK_WM_LaunchChild("PosA")
    pidB := AHK_WM_LaunchChild("PosB")
    pidC := AHK_WM_LaunchChild("PosC")
    Sleep(50)

    ra := AHK_WM_Send("WINDOW:desktop=2,pid=" pidA ",timeout=5000,pos=1/4,1/4,1/2,1/2")
    rb := AHK_WM_Send("WINDOW:desktop=3,pid=" pidB ",timeout=5000,pos=1/2,0,1/2,1")
    rc := AHK_WM_Send("WINDOW:desktop=4,pid=" pidC ",timeout=5000,tile=on")

    MsgBox("A -> 桌面 2 居中      ret=" ra "`n"
         . "B -> 桌面 3 右半边    ret=" rb "`n"
         . "C -> 桌面 4 自动平铺  ret=" rc,
         "Window Example 2", "Iconi")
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
