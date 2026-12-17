#Requires AutoHotkey v2.0
#SingleInstance Off
Persistent
; ==============================================================================
; Window Example 3 — Appearance: on-top / window opacity / custom border
; ==============================================================================
;
; [What this does]
;   Three windows on the current desktop:
;     A: topmost + 85% window opacity + solid rounded full frame
;     B: 3-color gradient rounded full frame + 70% opacity
;     C: topmost + top-strip border (bmode=top)
;   A moment later POS: restyles A and turns off B's border/top/opacity.
;
; [Appearance keys (shared by WINDOW: and POS:, all optional)]
;   top=on|off                  always-on-top yes/no
;   wop=10..100 | wop=off       window opacity (%); off removes transparency
;   border=on|off               draw the external border (b* keys imply on)
;   bcolor=RRGGBB[+RRGGBB...]   border color; + joins colors for a gradient
;   bmode=full|top              full frame / top strip
;   bthick=0..100               thickness, same 0-100 scale as [Border] Thickness
;   boffset=0..100              outward offset, same scale as [Border] Offset
;   boffsettop=0..100           extra top offset, same scale as [Border] OffsetTop
;   bopacity=0..100             border opacity (%)
;   brounded=on|off             rounded corners (RoundedCorners)
;   bradius=N                   corner radius px (Radius)
;   Short aliases: bc= bm= bt= bo= bot= bop= br= brad=
;   Omitted values fall back to current [Border]/[Theme] config values
;   (default color = BorderDrag).
;
; [Difference from Alt+T pin border]
;   The custom border is owned by the external interface, uses the unified
;   border engine (follows window z-order, clipped by windows above), and
;   does not touch AlwaysVisible / PinBorder or the Alt+T state.
;
; [Usage]
;   Double-click, look at the current desktop, then A/B are restyled by POS:.
; ==============================================================================

global ChildGui := ""

; Child mode: when launched with --child <name>, create a normal window and stay alive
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

    ; ---- Window A: topmost + 85% opacity + solid rounded full frame ----
    ra := AHK_WM_Send("WINDOW:pid=" pidA ",title=StyleA,timeout=5000"
        . ",top=on,wop=85,border=on,bcolor=FF5555,bmode=full"
        . ",bthick=30,boffset=10,boffsettop=5,bradius=12,brounded=on,bopacity=90"
        . ",pos=0,1/4,1/2,1/2")

    ; ---- Window B: 3-color gradient rounded frame + 70% opacity ----
    rb := AHK_WM_Send("WINDOW:pid=" pidB ",title=StyleB,timeout=5000"
        . ",top=off,wop=70,border=on,bcolor=FF5555+FFAA00+66CCFF,bmode=full"
        . ",bthick=40,boffset=15,bradius=18,brounded=on,bopacity=75"
        . ",pos=1/2,1/4,1/2,1/2")

    ; ---- Window C: topmost + top strip border ----
    rc := AHK_WM_Send("WINDOW:pid=" pidC ",title=StyleC,timeout=5000"
        . ",top=on,wop=100,border=on,bcolor=00FF99,bmode=top,bthick=60,bopacity=100"
        . ",pos=1/4,0,1/2,1/8")

    Sleep(2500)
    ; ---- POS: restyle existing windows ----
    hA := 0, hB := 0
    try hA := WinExist("ahk_pid " pidA " ahk_class AutoHotkeyGUI")
    try hB := WinExist("ahk_pid " pidB " ahk_class AutoHotkeyGUI")
    p1 := 0, p2 := 0
    if hA
        p1 := AHK_WM_Send("POS:hwnd=" Format("0x{:X}", hA)
            . ",bcolor=00FF88+0099FF,bthick=50,bradius=24,bopacity=100,top=off")
    if hB
        p2 := AHK_WM_Send("POS:hwnd=" Format("0x{:X}", hB) ",border=off,wop=off")

    MsgBox("WINDOW return: A=" ra " B=" rb " C=" rc "`n"
         . "POS return: restyle A=" p1 " clear B=" p2,
         "Window Example 3", "Iconi")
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
