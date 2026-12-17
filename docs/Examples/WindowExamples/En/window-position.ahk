#Requires AutoHotkey v2.0
#SingleInstance Off
Persistent
; ==============================================================================
; Window Example 2 — Positioning: fractions / monitor / smart tiling
; ==============================================================================
;
; [What this does]
;   Demonstrates the positioning keys of WINDOW:
;     A: desktop 2, centered         pos=1/4,1/4,1/2,1/2
;     B: desktop 3, right half       pos=1/2,0,1/2,1
;     C: desktop 4, no pos, tile=on  (smart-tiled when desktop 4 is shown)
;
; [Position syntax — aligned with the config file fractions]
;   pos=x,y,w,h   four fractions of the target monitor's work area (bar excluded)
;     x=0,y=0      top-left
;     w=1,h=1      full work area (same as X=1,Y=1 in Rules)
;     1/2 = half; 0.5 or 50% also accepted
;   x= / y= / w= / h=  may also be passed separately; defaults 0,0,1,1
;   mon=N         monitor used for placement/tiling; mon=cursor / mon=primary
;                 omitted = monitor under the window, else primary
;   tile=on       run smart tiling on mon after placement;
;                 for a background desktop it is deferred until you switch there;
;                 if that desktop is in WTM / scroll mode, WTM layout wins.
;
; [Usage]
;   Double-click, then switch to desktops 2 / 3 / 4 to inspect each result.
; ==============================================================================

global ChildGui := ""

; Child mode: when launched with --child <name>, create a normal window and stay alive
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

    MsgBox("A -> desktop 2 centered    ret=" ra "`n"
         . "B -> desktop 3 right half  ret=" rb "`n"
         . "C -> desktop 4 smart tile  ret=" rc,
         "Window Example 2", "Iconi")
    ExitApp
}

CreateChildWindow(name) {
    global ChildGui
    ChildGui := Gui("+Resize", name)
    ChildGui.BackColor := "202830"
    ChildGui.SetFont("s16 cFFFFFF", "Segoe UI")
    ChildGui.AddText("x20 y20 w460 h100 Center", "Window " name)
    ChildGui.SetFont("s10 cAAAAAA", "Segoe UI")
    ChildGui.AddText("x20 y130 w460 h30 Center", "Opened through AHK_WM external interface")
    ChildGui.Show("w500 h220")
}

; ------------------------------------------------------------------------------
; AHK_WM_Send(payload) — generic helper; copy this function into your scripts.
; ------------------------------------------------------------------------------
; Parameters:
;   payload — message text (UTF-16) sent to wm.ahk
; Returns:
;   WINDOW:/POS: 1 = executed or accepted, 0 = failed, -1 = wm.ahk not found
;   QUERY:DESKTOP: desktop number (1-9), 0 = unknown
;
; Implementation:
;   1. Finds the hidden wm.ahk main window via DetectHiddenWindows.
;   2. Builds COPYDATASTRUCT (dwData=0) as required by WM_COPYDATA.
;   3. Passes this script's window handle as wParam (the interface skips
;      the caller's own window when matching new windows).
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

; Ask which virtual desktop a window is on (1-9, 0 = unknown)
AHK_WM_QueryDesktop(hwnd) {
    return AHK_WM_Send("QUERY:DESKTOP:hwnd=" Format("0x{:X}", hwnd))
}

; Launch a child window process of this script (acts as a normal app window), return PID
AHK_WM_LaunchChild(tag) {
    pid := 0
    Run('"' A_AhkPath '" "' A_ScriptFullPath '" --child ' tag, A_ScriptDir, , &pid)
    return pid
}
