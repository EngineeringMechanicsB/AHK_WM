#Requires AutoHotkey v2.0
#SingleInstance Force
; ==============================================================================
; Window Example 2 — Positioning: fractions / monitor / smart tiling / POS
; ==============================================================================
;
; [What this does]
;   Builds on example 1 with positioning keys and opens three Notepad windows:
;     A: desktop 2, centered     pos=1/4,1/4,1/2,1/2
;     B: desktop 3, right half   pos=1/2,0,1/2,1
;     C: desktop 4, no pos, tile=on (smart-tiled when you switch to desktop 4)
;   Then POS: rewrites the existing A window to the left half.
;
; [Position keys — aligned with the config file syntax]
;   pos=x,y,w,h   four fractions relative to the target monitor work area
;                 (status bar already excluded)
;       x=0,y=0   top-left; w=1,h=1 = whole work area (same as X=1,Y=1 in Rules)
;       1/2 = half; decimal 0.5 and percent 50% also work
;       pixel = work-area origin + fraction * work-area size
;   x= / y= / w= / h=  may be passed separately; defaults 0,0,1,1
;                 (e.g. w=1/2,h=1 = left half, full height)
;   mon=N         monitor used for placement / tiling (1-based); also
;                 mon=cursor (monitor under the cursor) / mon=primary
;                 omitted = monitor under the window if it exists, else primary.
;                 Multi-monitor users should pass mon explicitly.
;   tile=on       smart-tile mon after placement (same algorithm as Alt+D,
;                 uses [Tiling] Gap and Rules). For a background desktop it is
;                 saved and executed when you switch there. If the target
;                 desktop is in WTM / scroll mode, WTM layout takes over and
;                 pos/tile are ignored.
;
; [POS: command]
;   POS:<key=value,...>  modifies an existing window using the same keys as
;     WINDOW:. Usually hwnd=0x... selects the window; desktop= also moves it.
;     In this example A's handle is used after delivery to move it to the left
;     half, showing "open first, restyle later" as well.
;     Note: POS on a hidden/minimized background window restores it before
;     moving; if you do not want a background window to show early, pass pos
;     directly in the WINDOW: request.
;
; [Workflow]
;   1. Start Notepad A/B/C and get their PIDs
;   2. Send three WINDOW requests: A center desktop 2, B right half desktop 3,
;      C desktop 4 with deferred tile=on
;   3. Find A's handle with AHK_WM_HwndOfPid and send POS:hwnd=... left half
;   4. Message box reports every return value
;
; [Usage]
;   Double-click -> close the message box -> switch to desktops 2 / 3 / 4.
;
; [Expected result]
;   Desktop 2: Notepad A on the left half (after POS update)
;   Desktop 3: Notepad B flush right half, full work-area height
;   Desktop 4: Notepad C tiled together with other windows on that desktop
;
; [Troubleshooting]
;   - Use English commas between keys; do not use full-width commas
;   - pos itself contains commas: put pos last; the parser joins remaining parts
;   - A's handle not found: increase Sleep; the helper scans ahk_pid windows
;     including minimized ones
; ==============================================================================

pidA := 0, pidB := 0, pidC := 0
Run("notepad.exe", , , &pidA)
Run("notepad.exe", , , &pidB)
Run("notepad.exe", , , &pidC)

; A: desktop 2, centered (half width and half height)
ra := AHK_WM_Send("WINDOW:desktop=2,pid=" pidA ",timeout=5000"
                . ",pos=1/4,1/4,1/2,1/2")
; B: desktop 3, right half (x starts at 1/2, width 1/2, full height)
rb := AHK_WM_Send("WINDOW:desktop=3,pid=" pidB ",timeout=5000"
                . ",pos=1/2,0,1/2,1")
; C: desktop 4, no position, smart tile when switching there
rc := AHK_WM_Send("WINDOW:desktop=4,pid=" pidC ",timeout=5000,tile=on")

; Wait for A to be captured, then POS: move A to the left half
Sleep(800)
hA := AHK_WM_HwndOfPid(pidA)
rp := 0
if hA
    rp := AHK_WM_Send("POS:hwnd=" Format("0x{:X}", hA)
                    . ",desktop=2,pos=0,0,1/2,1")

MsgBox("WINDOW return:  A=" ra "  B=" rb "  C=" rc "`n"
     . "POS return:   " rp " (A handle " (hA ? Format("0x{:X}", hA) : "not found") ")`n`n"
     . "1=ok/queued, 0=failed, -1=wm.ahk not found`n"
     . "Switch to desktops 2 / 3 / 4 to inspect.", "Window Example 2", "Iconi")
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
