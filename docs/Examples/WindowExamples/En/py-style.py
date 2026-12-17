# -*- coding: utf-8 -*-
"""
Window Example (Python 2) — Advanced: on-top / window opacity / custom border / POS update

[What this does]
  1. Queries the current desktop
  2. Window 1 (current desktop, centered):
       top=on, window opacity 85%, 3-color gradient rounded border
  3. Window 2 (next desktop, right half):
       top-strip border bmode=top, solid color, window opacity 70%
  4. After 2.5s POS: restyles window 1 (2-color gradient, thicker, rounded,
     top off) and clears window 2's border and opacity

[Appearance keys (shared by WINDOW: / POS:)]
  top=on|off                  always-on-top
  wop=10..100 | wop=off       window opacity (%); off removes transparency
  border=on|off               draw external border (b* keys imply on)
  bcolor=RRGGBB[+RRGGBB...]   border color, + joins colors into a gradient
  bmode=full|top              full frame / top strip
  bthick=0..100               thickness (same 0-100 scale as [Border] Thickness)
  boffset=0..100              offset (same scale as [Border] Offset)
  boffsettop=0..100           extra top offset (same scale as OffsetTop)
  bopacity=0..100             border opacity (%)
  brounded=on|off             rounded corners
  bradius=N                   corner radius px
  Short aliases: bc= bm= bt= bo= bot= bop= br= brad=

[Usage]
  python py-style.py
  Switch to the next desktop to see window 2; styles change after 2.5s.
"""
import ctypes
import os
import time
import tkinter as tk
from ctypes import wintypes

# ------------------------------------------------------------------------------
# Generic helpers — copy these into your own Python scripts.
# ------------------------------------------------------------------------------
# WM_COPYDATA struct: dwData / cbData (bytes) / lpData (UTF-16 buffer pointer)
class COPYDATASTRUCT(ctypes.Structure):
    _fields_ = [
        ("dwData", ctypes.c_size_t),
        ("cbData", wintypes.DWORD),
        ("lpData", ctypes.c_void_p),
    ]

user32 = ctypes.windll.user32
user32.SendMessageW.restype = ctypes.c_ssize_t
user32.SendMessageW.argtypes = [
    wintypes.HWND, wintypes.UINT, wintypes.WPARAM, wintypes.LPARAM
]
user32.GetForegroundWindow.restype = wintypes.HWND


def find_wm_window() -> int:
    """Find the hidden wm.ahk main window (class=AutoHotkey, title contains wm.ahk)."""
    found = []

    def cb(h, _):
        cls = ctypes.create_unicode_buffer(128)
        title = ctypes.create_unicode_buffer(600)
        user32.GetClassNameW(h, cls, 128)
        user32.GetWindowTextW(h, title, 600)
        if cls.value == "AutoHotkey" and "wm.ahk" in title.value.lower():
            found.append(h)
        return True

    user32.EnumWindows(ctypes.WINFUNCTYPE(ctypes.c_bool, wintypes.HWND, wintypes.LPARAM)(cb), 0)
    return found[0] if found else 0


def send_wm(wm_hwnd: int, text: str, sender: int = 0) -> int:
    """Send WM_COPYDATA; the return value is the interface LRESULT (WINDOW/POS=1, QUERY=desktop)."""
    buf = ctypes.create_unicode_buffer(len(text) + 1)
    buf.value = text
    cds = COPYDATASTRUCT(0, (len(text) + 1) * 2, ctypes.cast(buf, ctypes.c_void_p).value)
    return int(user32.SendMessageW(wm_hwnd, 0x4A, sender, ctypes.addressof(cds)))


def query_desktop(wm_hwnd: int, hwnd: int) -> int:
    """Ask which desktop a window is on (1-9, 0 = unknown)."""
    return send_wm(wm_hwnd, f"QUERY:DESKTOP:hwnd={hwnd}")


def hwnd_of_foreground() -> int:
    """Foreground window handle (normally the terminal/editor running this script)."""
    return int(user32.GetForegroundWindow())

# ------------------------------------------------------------------------------
# Tk window factory: normal top-level windows (independent Tk instances so the
# owner relationship does not interfere with hiding on other desktops)
# ------------------------------------------------------------------------------
def make_window(title: str, subtitle: str, bg: str = "#202830"):
    root = tk.Tk()
    root.title(title)
    root.geometry("520x360+120+120")
    root.configure(bg=bg)
    tk.Label(root, text=title, bg=bg, fg="white",
             font=("Segoe UI", 16)).pack(pady=(80, 8))
    tk.Label(root, text=subtitle, bg=bg, fg="#9aa0a6",
             font=("Segoe UI", 10)).pack()
    root.update()   # ensure the HWND exists
    return root


def main() -> None:
    wm_hwnd = find_wm_window()
    if not wm_hwnd:
        raise SystemExit("wm.ahk not found (hidden AutoHotkey window)")

    cur = query_desktop(wm_hwnd, hwnd_of_foreground())
    if cur < 1:
        raise SystemExit("Failed to query current desktop (returned 0)")
    nxt = cur + 1 if cur < 9 else cur
    pid = os.getpid()

    # Window 1: topmost + 85% + 3-color gradient rounded full border
    root1 = make_window("API-Py-Style1", "top on / opacity 85 / gradient border", "#202830")
    r1 = send_wm(wm_hwnd,
        f"WINDOW:desktop={cur},pid={pid},title=API-Py-Style1,timeout=5000"
        f",top=on,wop=85,border=on,bcolor=FF5555+FFAA00+66CCFF,bmode=full"
        f",bthick=40,boffset=15,bradius=18,brounded=on,bopacity=80"
        f",pos=1/4,1/4,1/2,1/2")
    print("window 1 ->", r1)

    # Window 2: next desktop right half + top-strip border
    root2 = make_window("API-Py-Style2", "top strip border / opacity 70", "#283020")
    r2 = send_wm(wm_hwnd,
        f"WINDOW:desktop={nxt},pid={pid},title=API-Py-Style2,timeout=5000"
        f",top=off,wop=70,border=on,bcolor=00FF99,bmode=top,bthick=60,bopacity=95"
        f",pos=1/2,0,1/2,1")
    print("window 2 ->", r2)
    if not (r1 and r2):
        print("Interface returned 0: check wm.log")

    # Find window handles by title for POS: updates
    def find_by_title(title: str) -> int:
        found = []
        def cb(h, _):
            t = ctypes.create_unicode_buffer(512)
            user32.GetWindowTextW(h, t, 512)
            if t.value == title:
                found.append(h)
            return True
        user32.EnumWindows(ctypes.WINFUNCTYPE(ctypes.c_bool, wintypes.HWND, wintypes.LPARAM)(cb), 0)
        return found[0] if found else 0

    h1 = find_by_title("API-Py-Style1")
    h2 = find_by_title("API-Py-Style2")
    print("handles:", hex(h1) if h1 else 0, hex(h2) if h2 else 0)

    start = time.time()
    phase = 0
    try:
        while root1.winfo_exists() or root2.winfo_exists():
            if root1.winfo_exists():
                root1.update()
            if root2.winfo_exists():
                root2.update()
            if phase == 0 and time.time() - start > 2.5:
                phase = 1
                if h1:
                    p1 = send_wm(wm_hwnd,
                        f"POS:hwnd=0x{h1:X},bcolor=00FF88+0099FF,bthick=50,bradius=24,bopacity=100,top=off")
                    print("POS restyle window 1 ->", p1)
                if h2:
                    p2 = send_wm(wm_hwnd, f"POS:hwnd=0x{h2:X},border=off,wop=off")
                    print("POS clear window 2 ->", p2)
            time.sleep(0.02)
    except KeyboardInterrupt:
        pass
    finally:
        for r in (root1, root2):
            try:
                r.destroy()
            except Exception:
                pass


if __name__ == "__main__":
    main()
