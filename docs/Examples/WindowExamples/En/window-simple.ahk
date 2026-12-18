#Requires AutoHotkey v2.0
#SingleInstance Force
; ==============================================================================
; Window Example 1 — Basics: deliver a new window to a chosen desktop
; ==============================================================================
;
; [What this does]
;   Demonstrates the simplest use of the AHK_WM external interface:
;     1. Start a normal app (Notepad) and get its PID
;     2. Send one WINDOW: command to move that new window to virtual desktop 2
;     3. If desktop 2 is current it appears immediately; from another desktop
;        the window is hidden and restored when you switch to desktop 2
;
;   This example uses only two keys: desktop and pid. More keys (position,
;   topmost, border, opacity) are introduced step by step in the next files:
;     window-position.ahk  fractions / monitor / smart tiling
;     window-style.ahk     topmost / window opacity / custom border
;     window-query.ahk     query which desktop a window is on
;
; [Prerequisites]
;   1. AHK_WM (wm.ahk) is running
;   2. Run this script with AutoHotkey v2
;   3. The interface uses WM_COPYDATA on the hidden window
;      "wm.ahk ahk_class AutoHotkey", so DetectHiddenWindows(true) is required
;      (handled by the helper at the bottom).
;
; [Protocol]
;   WINDOW:<key=value,key=value,...>
;
;   Keys used here:
;     desktop=N    target virtual desktop 1-9; omitted = current desktop.
;                  For a non-current desktop the window is hidden right away
;                  and shown again when you switch there.
;     pid=N        PID of the new window's process. WINDOW is asynchronous:
;                  after the command wm.ahk watches for window-show events and
;                  captures the window when it appears; it never blocks the
;                  caller or fails just because the window is slow.
;     timeout=ms   wait timeout for the window, default 3000 ms, max 60000.
;                  On timeout wm.ahk logs a WARN and drops the request.
;
;   Other matching keys (shown in later examples):
;     hwnd=0x...   existing window handle (instead of pid)
;     title=...    title substring (or title_re= regex)
;     exe=... / class=...  process name / window class
;     pos=x,y,w,h  fraction position (example 2)
;     top= / wop= / border= / b*  appearance keys (example 3)
;
;   Return: 1 = executed or queued; 0 = failed; -1 = wm.ahk not found.
;
; [Workflow]
;   1. Run("notepad.exe",,, &pid) starts Notepad and returns its PID
;   2. AHK_WM_Send("WINDOW:desktop=2,pid=...") sends the command
;      - if the window already exists: matched immediately by pid
;      - otherwise: queued; the WinEvent SHOW hook catches it when it appears,
;        and a 100 ms fallback scan runs until timeout
;   3. wm.ahk records the window on desktop 2; hides it if desktop 2 is not current
;   4. A message box shows the return value; the script exits, Notepad stays
;
; [Usage]
;   Double-click this script -> see the result box -> switch to desktop 2.
;   Close Notepad when done (or use the wm.ahk close hotkey).
;
; [Troubleshooting]
;   - Return -1: wm.ahk is not running
;   - Return 0: syntax error (use English commas with no extra spaces)
;   - Return 1 but nothing on desktop 2: check Notepad actually started and
;     look for "Ext window" in %USERPROFILE%\.config\AHK_WM\wm.log
; ==============================================================================

pid := 0
Run("notepad.exe", , , &pid)                 ; start a real normal window
res := AHK_WM_Send("WINDOW:desktop=2,pid=" pid ",timeout=5000")
MsgBox("Sent WINDOW command`n"
     . "target: desktop 2    process PID: " pid "`n"
     . "return: " res "`n`n"
     . "1  = executed or queued for capture`n"
     . "0  = failed / bad syntax`n"
     . "-1 = running wm.ahk not found`n`n"
     . "Switch to desktop 2 to see Notepad.", "Window Example 1", "Iconi")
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
