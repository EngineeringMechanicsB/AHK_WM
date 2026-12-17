#Requires AutoHotkey v2.0
#SingleInstance Off
Persistent
; ==============================================================================
; Window Example 4 — Combined: QUERY:DESKTOP + current/next desktop + styles
; ==============================================================================
;
; [What this does]
;   1. Shows a small panel window and asks QUERY:DESKTOP which desktop it is on
;   2. Opens window A on the current desktop (centered, gradient rounded border,
;      topmost, 85% window opacity)
;   3. Opens window B on the next desktop (right half, solid border)
;   4. If the current desktop is already 9, B is skipped
;
; [Query protocol]
;   QUERY:DESKTOP                uses the sender window (WM_COPYDATA wParam)
;   QUERY:DESKTOP:hwnd=0x...     specific window
;   QUERY:DESKTOP:pid=N          specific process (first visible titled window)
;   Return value = desktop number 1-9; 0 = unknown.
;   Pinned / always-visible windows return the current desktop.
;
; [Tip]
;   To query "which desktop is my terminal on" from Python / PowerShell, get
;   the foreground window handle (GetForegroundWindow) and send
;   QUERY:DESKTOP:hwnd=0x...
; ==============================================================================

global ChildGui := ""

; Child mode: when launched with --child <name>, create a normal window and stay alive
if (A_Args.Length >= 2 && A_Args[1] = "--child") {
    CreateChildWindow(A_Args[2])
    return
}

Main()

Main() {
    ; Small panel window used to demonstrate querying its own desktop
    panel := Gui("+AlwaysOnTop -Resize", "QueryPanel")
    panel.BackColor := "202830"
    panel.SetFont("s12 cFFFFFF", "Segoe UI")
    panel.AddText("x20 y20 w320 h80 Center", "QUERY:DESKTOP panel")
    panel.Show("w360 h120")

    cur := AHK_WM_QueryDesktop(panel.Hwnd)
    if (cur < 1) {
        MsgBox("Query failed (return " cur ")", "Window Example 4", "Iconx")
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

    MsgBox("Current desktop = " cur "`n"
         . "A -> desktop " cur " centered   ret=" ra "`n"
         . "B -> desktop " next " right half ret=" rb,
         "Window Example 4", "Iconi")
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
