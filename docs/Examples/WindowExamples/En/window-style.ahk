#Requires AutoHotkey v2.0
#SingleInstance Force
; ==============================================================================
; Window Example 3 — Appearance: topmost / opacity / custom border / POS update
; ==============================================================================
;
; [What this does]
;   Three Notepad windows on the current desktop demonstrate different
;   combinations of the appearance keys:
;     A: topmost + 85% window opacity + solid rounded full frame
;     B: normal z-order + 70% opacity + 3-color gradient rounded full frame
;     C: topmost + top-strip border (bmode=top, only a thick top line)
;   After 2.5 s POS: restyles them:
;     A: 2-color gradient, thicker/rounder border, topmost off
;     B: border off, window opacity removed
;
; [Appearance keys (shared by WINDOW: and POS:, all optional)]
;   top=on|off                 topmost (AlwaysOnTop). on = always in front;
;                              off = normal z-order. Does not touch
;                              AlwaysVisible / PinBorder.
;   wop=10..100 | wop=off      window opacity percent (100 = opaque); off =
;                              remove transparency.
;   border=on|off              draw the external custom border; any b* key
;                              also turns it on automatically.
;   bcolor=RRGGBB[+RRGGBB...]  single color, or join colors with + for a
;                              gradient, e.g. FF5555+FFAA00+66CCFF. # prefix OK.
;   bmode=full|top             full frame / top strip.
;   bthick=0..100              thickness, same 0-100 scale as [Border] Thickness
;                              (mapped to 0-20 px; e.g. 40 ≈ 8 px).
;   boffset=0..100             outward gap from the window, same scale as
;                              [Border] Offset (15 ≈ 3 px); larger = more margin.
;   boffsettop=0..100          extra top offset, same scale as OffsetTop.
;   bopacity=0..100            border's own opacity percent.
;   brounded=on|off            rounded corners (RoundedCorners).
;   bradius=N                  corner radius in px (Radius); ignored if rounded off.
;
;   Short aliases:
;     bc=bcolor  bm=bmode  bt=bthick  bo=boffset  bot=boffsettop
;     bop=bopacity  br=brounded  brad=bradius
;
;   Omitted values fall back to the current [Border] / [Theme] config values;
;   default color = BorderDrag. The external border uses the unified border
;   engine (directly above its owner, clipped by windows above), is not added
;   to AlwaysVisible / PinBorder, and does not touch the Alt+T state.
;
; [Why POS:]
;   Colors/thickness/radius may change at runtime; POS: recomputes them for an
;   existing window and rebuilds the border without touching position/content.
;
; [Usage]
;   Double-click (on the current desktop) -> inspect the three windows ->
;   after 2.5 s a message box reports results and A/B change appearance.
;   Close the three Notepads to clean up.
; ==============================================================================

pidA := 0, pidB := 0, pidC := 0
Run("notepad.exe", , , &pidA)
Run("notepad.exe", , , &pidB)
Run("notepad.exe", , , &pidC)

; ---- A: topmost + 85% opacity + solid rounded full frame (left half) ----
ra := AHK_WM_Send("WINDOW:pid=" pidA ",timeout=5000"
    . ",top=on,wop=85,border=on,bcolor=FF5555,bmode=full"
    . ",bthick=30,boffset=10,boffsettop=5,bradius=12,brounded=on,bopacity=90"
    . ",pos=0,1/4,1/2,1/2")

; ---- B: 3-color gradient rounded frame + 70% opacity (right half) ----
rb := AHK_WM_Send("WINDOW:pid=" pidB ",timeout=5000"
    . ",top=off,wop=70,border=on,bcolor=FF5555+FFAA00+66CCFF,bmode=full"
    . ",bthick=40,boffset=15,bradius=18,brounded=on,bopacity=75"
    . ",pos=1/2,1/4,1/2,1/2")

; ---- C: topmost + top-strip border (centered strip on top) ----
rc := AHK_WM_Send("WINDOW:pid=" pidC ",timeout=5000"
    . ",top=on,wop=100,border=on,bcolor=00FF99,bmode=top,bthick=60,bopacity=100"
    . ",pos=1/4,0,1/2,1/8")

Sleep(2500)
; Restyle existing windows via POS:
hA := AHK_WM_HwndOfPid(pidA)
hB := AHK_WM_HwndOfPid(pidB)
p1 := 0, p2 := 0
if hA
    p1 := AHK_WM_Send("POS:hwnd=" Format("0x{:X}", hA)
        . ",bcolor=00FF88+0099FF,bthick=50,bradius=24,bopacity=100,top=off")
if hB
    p2 := AHK_WM_Send("POS:hwnd=" Format("0x{:X}", hB) ",border=off,wop=off")

MsgBox("WINDOW return: A=" ra "  B=" rb "  C=" rc "`n"
     . "POS return:   restyle A=" p1 "   clear B=" p2,
     "Window Example 3", "Iconi")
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
