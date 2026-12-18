# -*- coding: utf-8 -*-
"""
Window Example (Python 1) — Basics: query desktop, open windows on current + next

[What this does]
  1. Uses QUERY:DESKTOP to ask which desktop the script is running on
     (queries the foreground window, normally the terminal)
  2. Opens window 1 on the current desktop (centered)
  3. Opens window 2 on the next desktop (right half)

[Protocol]
  QUERY:DESKTOP:hwnd=0x...           returns desktop 1-9
  WINDOW:desktop=N,pid=PID,title=... open/deliver a window
    pos=x,y,w,h   fraction position (1=full, 1/2=half; 0.5 / 50% also work)
    timeout=ms    wait timeout for the window (default 3000)

[Workflow]
  1. find_wm_window() enumerates top-level windows and picks the hidden main
     window with class=AutoHotkey whose title contains wm.ahk
  2. query_desktop() sends "QUERY:DESKTOP:hwnd=0x..."; wm.ahk synchronously
     returns that window's desktop 1-9 (0 if unknown)
  3. Show window 1 and immediately send WINDOW:desktop=<current>,pid=<own pid>,
     title=API-Py-Current,...,pos=1/4,1/4,1/2,1/2 (centered)
  4. Show window 2 and send WINDOW:desktop=<current+1>,...,pos=1/2,0,1/2,1
     (right half of the next desktop; hidden while that desktop is not current)
  5. Keep both Tk windows alive in a loop; exit after all windows are closed
  If wm.ahk is not running the script reports it and exits cleanly.

[Return values]
  WINDOW returns 1 = executed or queued; 0 = failed/bad syntax; -1 = wm.ahk not
  found or send timed out.

[Expected result]
  API-Py-Current appears centered on the current desktop; switch to the next
  desktop to find API-Py-Next on the right half.

[Troubleshooting]
  - Query returns 0: make sure wm.ahk is running and the terminal is foreground
  - Title matching fails: Window titles must match exactly; you may also pass
    hwnd= to select a handle directly
  - Window not moved: keep the process PID stable (this script uses os.getpid)

[Usage]
  Run in a terminal: python py-simple.py
  Switch to the next desktop to see window 2 on the right half; close all windows to exit.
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

    # 1. Query current desktop
    fg = hwnd_of_foreground()
    cur = query_desktop(wm_hwnd, fg)
    print(f"foreground hwnd=0x{fg:x}, current desktop={cur}")
    if cur < 1:
        raise SystemExit("Failed to query current desktop (returned 0)")
    nxt = cur + 1
    if nxt > 9:
        raise SystemExit(f"Current desktop {cur} is 9; no next desktop")

    pid = os.getpid()

    # 2. Window on current desktop (centered)
    root1 = make_window("API-Py-Current", "Python API window / current desktop")
    r1 = send_wm(wm_hwnd, f"WINDOW:desktop={cur},pid={pid},title=API-Py-Current,"
                          f"timeout=5000,pos=1/4,1/4,1/2,1/2")
    print("window 1 ->", r1)

    # 3. Window on next desktop (right half)
    root2 = make_window("API-Py-Next", "Python API window / next desktop, right half", "#283020")
    r2 = send_wm(wm_hwnd, f"WINDOW:desktop={nxt},pid={pid},title=API-Py-Next,"
                          f"timeout=5000,pos=1/2,0,1/2,1")
    print("window 2 ->", r2)
    if not (r1 and r2):
        print("Interface returned 0: check syntax or wm.log")

    try:
        while root1.winfo_exists() or root2.winfo_exists():
            if root1.winfo_exists():
                root1.update()
            if root2.winfo_exists():
                root2.update()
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
