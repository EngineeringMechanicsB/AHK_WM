#Requires AutoHotkey v2.0
#SingleInstance Off
Persistent
; ==============================================================================
; Window Example 1 — Basics: send a new window to a chosen desktop
; ==============================================================================
;
; [What this does]
;   Launches a normal window A and moves it to desktop 2 through the
;   WINDOW: interface.  If you are already on desktop 2 you see it; otherwise
;   it is hidden and appears when you switch to desktop 2.
;
; [Protocol]
;   WINDOW:<key=value,...>
;     desktop=N   target desktop 1-9 (default = current desktop)
;     pid=N       PID of the new window's process (async wait for it to show)
;     hwnd=0x...  existing window handle (instead of pid)
;     title=text  extra title filter (substring)
;     timeout=ms  wait timeout for the window, default 3000, max 60000
;   Return: 1 = executed or queued, 0 = failed.
;
; [Usage]
;   1. AHK_WM (wm.ahk) must be running
;   2. Double-click this script; a message box shows the return value
;   3. Switch to desktop 2 to see window SimpleA
;   4. Close SimpleA when done
;
; [Next examples]
;   window-position.ahk — fraction positioning / monitor / smart tiling
;   window-style.ahk    — on-top / gradient border / radius / opacity
;   window-query.ahk    — query which desktop a window is on
; ==============================================================================

global ChildGui := ""

; Child mode: when launched with --child <name>, create a normal window and stay alive
if (A_Args.Length >= 2 && A_Args[1] = "--child") {
    CreateChildWindow(A_Args[2])
    return
}

Main()

Main() {
    pidA := AHK_WM_LaunchChild("SimpleA")
    ; pid match: request is sent immediately; the interface catches the window when it shows
    res := AHK_WM_Send("WINDOW:desktop=2,pid=" pidA ",title=SimpleA,timeout=5000")
    MsgBox("Sent to wm.ahk`nWindow SimpleA -> desktop 2`nReturn: " res
        . "`n`nSwitch to desktop 2 to see it (1=ok/queued, -1=wm.ahk not found)",
        "Window Example 1", "Iconi")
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
