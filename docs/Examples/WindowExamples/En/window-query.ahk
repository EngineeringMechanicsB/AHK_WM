#Requires AutoHotkey v2.0
#SingleInstance Force
; ==============================================================================
; Window Example 4 — Combined: query desktop + current/next desktop + styles
; ==============================================================================
;
; [What this does]
;   Chains the earlier capabilities into a practical workflow:
;     1. Create a small panel window and query its virtual desktop (n) with
;        QUERY:DESKTOP
;     2. Open window A on desktop n: centered, topmost, 85% opacity, 2-color
;        gradient rounded border
;     3. Open window B on desktop n+1: right half, solid border (skipped if n=9)
;
;   This "query the desktop first, then open windows on a fixed desktop" pattern
;   is exactly what tools like ap need: the script may run on any desktop, while
;   new monitoring windows must land on one chosen desktop.
;
; [Query protocol]
;   QUERY:DESKTOP[:args]   returns the window's desktop 1-9 (0 = unknown)
;     no args: uses the WM_COPYDATA sender window (wParam)
;     hwnd=0x...: query a specific window (most common and reliable)
;     pid=N     : first visible titled top-level window of that process
;   The query is synchronous: the SendMessage return value is the desktop
;   number. Always-visible (AlwaysVisible) windows return the current desktop;
;   normal windows return their own desktop; visible non-minimized uncatalogued
;   windows fall back to the current desktop.
;
; [Other keys combined here]
;   WINDOW:desktop=N,pid=...,title=...  async capture and delivery
;   pos=1/4,1/4,1/2,1/2                  centered
;   pos=1/2,0,1/2,1                      right half
;   top=on / wop=85                       topmost / window opacity 85%
;   border=on,bcolor=FF5555+FFAA00,...    external border (+ joins gradient colors)
;   bmode, bthick, boffset, bradius, bopacity, brounded  border details
;
; [Workflow]
;   1. Create and show the panel Gui, take its HWND
;   2. AHK_WM_QueryDesktop(panel.Hwnd) sends QUERY:DESKTOP:hwnd=0x... -> cur
;   3. Start Notepads A/B and deliver them to cur and cur+1
;      - desktop cur is current: A appears centered right away
;      - desktop cur+1 is background: B is hidden and shown right-half on switch
;   4. Message box reports the queried desktop and both WINDOW return values
;
; [Usage]
;   Double-click (the panel stays for a few seconds) -> close the message box ->
;   switch to the next desktop to see B.
;
; [Troubleshooting]
;   - Query returns 0: wm.ahk is not running, or the hwnd is not top-level
;   - From Python/PowerShell, query the terminal's desktop by taking
;     GetForegroundWindow's handle and sending QUERY:DESKTOP:hwnd=0x...
;     (see py-simple.py)
; ==============================================================================

; Small panel window used to demonstrate querying its own desktop
panel := Gui("+AlwaysOnTop -Resize", "QueryPanel")
panel.BackColor := "202830"
panel.SetFont("s12 cFFFFFF", "Segoe UI")
panel.AddText("x20 y20 w340 h70 Center", "QUERY:DESKTOP panel")
panel.Show("w380 h110")

cur := AHK_WM_QueryDesktop(panel.Hwnd)
if (cur < 1) {
    MsgBox("Query failed (return " cur ")`nMake sure wm.ahk is running.",
         "Window Example 4", "Iconx")
    ExitApp
}
next := cur + 1

pidA := 0, pidB := 0
Run("notepad.exe", , , &pidA)
Run("notepad.exe", , , &pidB)

ra := AHK_WM_Send("WINDOW:desktop=" cur ",pid=" pidA ",timeout=5000"
    . ",top=on,wop=85,border=on,bcolor=FF5555+FFAA00,bmode=full"
    . ",bthick=35,boffset=12,bradius=16,bopacity=85,pos=1/4,1/4,1/2,1/2")

rb := 0
if (next <= 9)
    rb := AHK_WM_Send("WINDOW:desktop=" next ",pid=" pidB ",timeout=5000"
        . ",border=on,bcolor=00CCFF,bmode=full,bthick=25,boffset=8"
        . ",bradius=10,bopacity=90,pos=1/2,0,1/2,1")

MsgBox("Queried current desktop: " cur "`n"
     . "A -> desktop " cur " centered (gradient rounded border) ret=" ra "`n"
     . "B -> desktop " next " right half (solid border)       ret=" rb "`n`n"
     . "1=ok/queued, 0=failed, -1=wm.ahk not found",
     "Window Example 4", "Iconi")
ExitApp

; ------------------------------------------------------------------------------
; AHK_WM_Send(payload) — generic helper; copy this function into your own scripts.
; ------------------------------------------------------------------------------
; [Purpose]
;   Sends one WM_COPYDATA message to the running wm.ahk and returns the
;   interface LRESULT.
;
; [Parameter]
;   payload — UTF-16 text for wm.ahk, e.g. "WINDOW:desktop=2,pid=1234".
;             Full command syntax is documented in each example header and in
;             docs/config-reference.md -> "External interfaces (WM_COPYDATA)".
;
; [Return value]
;   WINDOW: / POS:       1 = executed or queued; 0 = failed/bad syntax; -1 = wm.ahk not found
;   QUERY:DESKTOP        desktop number 1-9 (0 = unknown)
;
; [Implementation]
;   1. After DetectHiddenWindows(true), find the hidden main window by
;      "wm.ahk ahk_class AutoHotkey" (the script main window, not the bar GUI).
;   2. WM_COPYDATA expects a COPYDATASTRUCT:
;        offset 0                 dwData (always 0)
;        offset A_PtrSize         cbData (UTF-16 bytes, including final null)
;        offset A_PtrSize * 2     lpData (pointer to the string buffer)
;   3. wParam is this script's window handle (A_ScriptHwnd); the interface
;      skips the caller's own window when matching new windows.
;   4. SendMessageTimeoutW with a 3000 ms timeout avoids hanging your script
;      if wm.ahk is busy; SMTO_ABORTIFHUNG = 0x2 and the 7th argument receives
;      the LRESULT.
;   5. Note: WINDOW is asynchronous — it does not wait for the window to be
;      created; it only returns "accepted".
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

; Ask which virtual desktop a window is on: 1-9, 0 = unknown
AHK_WM_QueryDesktop(hwnd) {
    return AHK_WM_Send("QUERY:DESKTOP:hwnd=" Format("0x{:X}", hwnd))
}

; Find a process's top-level window by PID (used for POS: restyling)
AHK_WM_HwndOfPid(pid) {
    for h in WinGetList("ahk_pid " pid) {
        try {
            if (WinGetTitle(h) != "")
                return h
        }
    }
    return 0
}
