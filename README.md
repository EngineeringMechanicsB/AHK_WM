<div align="center">

# 🔲 AHK WM <sub>v2.16.0</sub>

<p>
  <img src="https://img.shields.io/badge/AutoHotkey-v2.0-cba6f7?style=flat-square" alt="AutoHotkey v2" />
  <img src="https://img.shields.io/badge/platform-Windows_7_~_11-b4befe?style=flat-square" alt="Platform" />
  <img src="https://img.shields.io/badge/license-MIT-f5c2e7?style=flat-square" alt="License" />
  <img src="https://img.shields.io/badge/version-v2.16.0-cba6f7?style=flat-square" alt="Version" />
</p>

<p>
  <a href="README.md"><img src="https://img.shields.io/badge/README-English-cba6f7?style=flat-square" alt="English" /></a>
  <a href="docs/README-zh.md"><img src="https://img.shields.io/badge/README-简体中文-b4befe?style=flat-square" alt="简体中文" /></a>
</p>

**A lightweight, fast, single-file window manager for Windows — powered by AutoHotkey v2**

</div>

<p align="center">
  <img src="docs/images/tagline.svg" alt="AHK WM tagline" width="85%">
</p>

<p align="center">
  <img src="docs/images/banner.png" alt="AHK WM Banner" width="90%">
</p>

---

## 📑 Contents

- [✨ Features](#-features)
- [📸 Screenshots](#-screenshots)
- [📦 Installation](#-installation)
- [🚀 Quick Start](#-quick-start)
- [🧰 Detailed Features](#-detailed-features)
- [🔌 External Interfaces](#-external-interfaces)
- [⚙️ Configuration](#️-configuration)
- [🛠️ Changelog](docs/CHANGELOG.md)
- [🔮 Roadmap](#-roadmap)
- [❓ Troubleshooting](#-troubleshooting)
- [🤝 Contributing](#-contributing)
- [📄 License](#-license)

---

## ✨ Features

|  |  |  |
|---|---|---|
| 🖥️ **Virtual Desktops** | Switch, move and gather windows by hotkey | 🧩 **Smart Tiling** | One key arranges every window |
| 📊 **Status Bar** | Gradients, rounded corners, multi-monitor | 🎨 **20+ Themes** | Nord, Dracula, Catppuccin, … |
| 🥧 **Pie Menu** | Space + Right Mouse | ⌨️ **WTM Mode** | Keyboard-driven tiling |
| ✋ **KDE-style Drag** | Alt + drag anywhere to move/resize | 🔤 **WinSelect** | Quick pick among stacked windows |
| 📋 **Clipboard History** | Built-in logging and viewer | 🔌 **External API** | OSD & bar widgets from other scripts |
| ⏱️ **Work Timer** | Configurable progress bar | 📐 **Snapping** | Drag-to-snap, configurable distances |

> Two years of daily-use polish, with as little interruption as possible.

<p align="center">
  <img src="docs/images/sep-tile.svg" alt="" width="85%">
</p>

---

## 📸 Screenshots

| Preview | Description |
|---------|-------------|
| ![Screenshots](docs/images/Screenshots.png) | Desktop overview — borders, tiling, multi-window layout |
| ![Smart Tile](docs/images/Smart-tile.gif) | Smart Tiling — one key arranges all windows |
| ![Pie Menu](docs/images/pie-menu.gif) | Pie Menu — Space + Right Mouse |
| ![WinSelect](docs/images/window-Select.gif) | WinSelect — quick pick among stacked windows |
| ![Bar Widgets](docs/images/bar-widgets-2.png) | Status Bar — gradient widgets, rounded corners |
| ![Border Gradient](docs/images/border-gradient.png) | Borders — highlight the window being dragged |
| ![Border Fullscreen](docs/images/border-fullscreen.png) | Gradient borders — any color frame you want |
| ![wtm mode](docs/images/wtm.gif) | WTM Mode — keyboard-driven tiling with fully customizable layouts and animation support |
| ![Scrollable Tiling](docs/images/scrollable-tiling.gif) | Scrollable Tiling — an infinite horizontal strip; windows keep moving off-screen and scroll back on demand |
| ![Help](docs/images/help-menu.png) | Built-in Help — check every hotkey at a glance |

---

<p align="center">
  <img src="docs/images/divider.svg" alt="divider" width="85%">
</p>

## 📦 Installation

1. Install **AutoHotkey v2** → https://www.autohotkey.com/
2. Download `wm.ahk` from the [latest release](https://github.com/EngineeringMechanicsB/AHK_WM/releases/latest)
3. **Run as Administrator** (otherwise elevated windows ignore it)

<p align="center">
  <a href="https://github.com/EngineeringMechanicsB/AHK_WM/releases/latest">
    <img src="https://img.shields.io/badge/Download-Latest_Release-cba6f7?style=flat-square" alt="Download Latest Release" />
  </a>
</p>

> ⚠️ The pie menu, external script calls and other advanced features need AHK v2. Installing AHK and running the `.ahk` script directly is recommended.

---

## 🚀 Quick Start

| Action | Hotkey |
|--------|--------|
| 📖 Help | `Alt + /` |
| 🧩 Tile current monitor | `Alt + D` |
| ✋ Drag to move a window | `Alt + Left Mouse` |
| 📐 Drag to resize a window | `Alt + Right Mouse` |
| 🔄 Switch desktop 1~9 | `Alt + 1 ~ 9` |
| 📦 Move window to desktop | `Alt + Shift + 1 ~ 9` |
| 🚀 Move and follow | `Ctrl + Alt + 1 ~ 9` |
| 📊 Toggle status bar | `Ctrl + Alt + B` |
| ⌨️ WTM mode (toggle) | `Alt + Shift + D` |
| ⌨️ WTM: move focus | `Alt + H / J / K / L` |
| ⌨️ WTM: swap windows | `Alt + Shift + H / J / K / L` |
| ⌨️ WTM: resize window | `Ctrl + Shift + H / J / K / L` |
| ⌨️ WTM: send window to adjacent monitor | `Ctrl + Alt + Shift + H / L / K / J` |
| ⌨️ WTM: focus adjacent monitor | `Ctrl + Alt + H / L / K / J` |
| ⌨️ WTM: fullscreen (keep bar) | `Alt + F` |
| ⌨️ WTM: true maximize | `Alt + Shift + F` |
| 🗺️ WTM: overview | `Alt + O` |
| 💾 Save layout | `Alt + Shift + S` |
| 🧲 Gather all windows | `Alt + Shift + G` |
| 📌 Always on top | `Alt + T` |
| 🔃 Reload script | `Alt + R` |
| 🥧 Pie menu | `Space + Right Mouse` drag |
| ⚡ Power menu | `Alt + X` |

<p align="center">
  <img src="docs/images/sep-drag.svg" alt="" width="85%">
</p>

---

## 🧰 Detailed Features

| Feature | Description |
|---------|-------------|
| 🖥️ **Virtual Desktops** | Several independent desktops. Switch (`Alt+N`), move windows (`Alt+Shift+N`) or move and follow (`Ctrl+Alt+N`) with your own hotkeys. Windows on other desktops can be minimized or hidden. |
| 🧩 **Smart Tiling** | Arranges every window on the current monitor with one key. Custom per-monitor layout rules and gaps. |
| ✋ **KDE-style Drag** | Hold `Alt` and drag anywhere on a window to move it. `Alt + Right Mouse` drags to resize. |
| 🥧 **Pie Menu** | Hold `Space` and right-click: a radial menu appears. Move the mouse in a direction and release to trigger that action. |
| 📊 **Status Bar** | Multi-monitor status bar with gradients, rounded corners and per-element alignment. Shows desktop labels, time, date, progress bars, system stats and custom widgets — external scripts can push to it too. |
| 🖼️ **Window Borders** | Fully customizable colored window borders with gradient support. Pin, drag, WTM, all-window and external-interface borders share one border engine: each border follows its owner's z-order and is clipped by the rectangles of windows above it — no flicker, no overlap. |
| ⌨️ **WTM Mode** | Entering it arranges every monitor by your rules; `Alt + H/J/K/L` moves focus, `Alt + Shift + H/J/K/L` moves the window, `Ctrl + Shift + H/J/K/L` resizes it, `Ctrl + Alt + Shift + H/L/K/J` sends the window to the adjacent monitor, and `Ctrl + Alt + H/L/K/J` focuses that monitor. A fullscreen or maximized window suspends tiling on that monitor; `[Tiling] AnimationDuration` and `AnimationFrameMs` control animated moves. Scroll mode is toggled per desktop at runtime with its own hotkey (`ScrollToggle`; scroll takes priority over plain WTM, `WTMToggleCurrent` toggles WTM on the current desktop only — both unbound by default and configurable in `[Hotkeys]`) instead of a config list; `ScrollMonitors=1,2` fixes the global chain order, `ScrollAxis=vertical` handles stacked screens. Each card of windows is re-tiled by the rules of the monitor it currently occupies. `Alt+O` opens the overview (all cards; `Enter`/`Space` confirms). |
| 📐 **Window Snapping** | Windows snap when dragged to screen edges or other windows. Configurable snap and release distances. |
| 🖱️ **Mouse-targeted actions** | Outside WTM, every window action (close, minimize, maximize, always-on-top, transparency, snap, pin, move to desktop, exclude, diagnose, terminal/editor lookup) uses the window under the cursor — the focused window is irrelevant. Inside WTM every one of them uses the focused tiled window instead. The close target is configurable via `[General] CloseWindowTarget=auto\|cursor\|focused`; in WTM/scroll a topmost, excluded or unmanaged window under the cursor always closes itself, and nothing is closed when the cursor is over no window. |
| 🎨 **Themes** | 20+ built-in themes. Export the current theme as a custom palette in one click. |
| ⏱️ **Work Timer** | Configurable work periods, shown as a progress bar on the status bar. |
| 📋 **Clipboard History** | Records every copied text to a file, with timestamps. |
| ⚡ **Power Menu** | Shutdown / sleep / restart menu with gradient buttons. |

---

## 🔌 External Interfaces

AHK_WM listens for `WM_COPYDATA` messages, so other scripts can push text to the **status bar** or pop up a notification **on screen** — with full visual customization.

### OSD (on-screen display)

```ahk
; Basic — uses the config defaults
AHK_WM_OSD("Build passed!", 3000)

; Per-call overrides (every key is optional)
AHK_WM_OSD("Disk full!", 5000, "fs=36,bg=CC3333,tx=FFFFFF,op=95,pos=30")
```

**Available override keys** (full table in `docs/config-reference.md`):

| Key | Meaning | Default |
|-----|---------|---------|
| `fs` | Font size | Config `OSDFontSize` (20) |
| `op` | Opacity % | Config `OSDOpacity` (78) |
| `pos` | Vertical position % | Config `OSDPositionPct` (80) |
| `x` / `y` | Pixel/percentage coordinates | *(center / config)* |
| `bg` / `tx` | Background / text color | Theme colors |
| `wr` | Max width (auto-wrap) | 85% of screen width |
| `rd` / `rr` | Rounded corners on/off + radius | Config values |
| `fn` | Font face | Config `FontName` |
| `tag` | Logical label (same-tag OSDs replace each other) | *(none)* |

External OSDs run in a separate instance pool — they never interfere with
`wm.ahk`'s own internal OSD popups.

### Bar custom widgets (`external_N`)

Like OSD, the bar exposes an external interface — push content from any script:
```ahk
WMBarPush(1, "0.5/0.8", "Now Playing: Hey Jude — The Beatles")
WMBarPush(2, "(200-550)/1920", "Take a sad song`nand make it better")  ; `n = newline, renders as 2 lines
```

### Window delivery & appearance (`WINDOW:` / `POS:` / `QUERY:DESKTOP`)

External scripts can open a window on desktop *n* and control its position, always-on-top
state, window opacity and a custom border:

```ahk
; Open a new process window on desktop 2: centered, topmost, 85% opacity, 3-color gradient rounded border
AHK_WM_Send("WINDOW:desktop=2,pid=" pid ",title=MyWin,timeout=5000"
          . ",pos=1/4,1/4,1/2,1/2,top=on,wop=85"
          . ",border=on,bcolor=FF5555+FFAA00+66CCFF,bmode=full"
          . ",bthick=40,boffset=15,bradius=18,brounded=on,bopacity=80")

; Restyle an existing window: change border color / turn border, topmost and opacity off
AHK_WM_Send("POS:hwnd=0x123456,bcolor=00FF88+0099FF,bradius=24,top=off")

; Ask which desktop this window is on (returns 1-9)
d := AHK_WM_QueryDesktop(myHwnd)
```

- `WINDOW:` waits asynchronously for the new window (pid / exe / class / title / hwnd) and never blocks the caller.
- `pos=x,y,w,h` uses the same fractions as config `Rules` (`1` = full, `1/2` = half, `0.5` / `50%` also work), relative to the monitor work area.
- `tile=on` smart-tiles the target monitor; if that desktop is in WTM / scroll mode, WTM layout takes over.
- Border keys mirror `[Border]` / `[Theme]`: `bcolor`, `bmode`, `bthick`, `boffset`, `boffsettop`, `bopacity`, `brounded`, `bradius` (short aliases `bc/bm/bt/bo/bot/bop/br/brad`); join gradient colors with `+`.
- Per-desktop desktop assignment, WTM/scroll toggles, pinned windows and focus survive Reload (`Alt+R`); if a new window opened meanwhile, its focus is not stolen.

### Bundled examples

Ready-to-run examples are in `docs/Examples/OSDExamples/`, `docs/Examples/BarExamples/` and
`docs/Examples/WindowExamples/` (window delivery, positioning, appearance and queries; AutoHotkey and Python),
each with English (`En/`) and Chinese (`Ch/`) variants, heavily commented with full parameter docs.

### Claude Code integration

```json
{
  "hooks": {
    "Stop": [
      { "command": "C:\\Users\\Administrator\\Desktop\\AHK_WM\\docs\\Examples\\OSDExamples\\En\\osd-simple.ahk" }
    ]
  }
}
```

A simple config lets Claude Code pop an OSD when it finishes — the same idea works for task schedulers, CI pipelines, Pomodoro timers, whatever.

📂 `docs/Examples/OSDExamples/`, `docs/Examples/BarExamples/` and `docs/Examples/WindowExamples/` — several ready-to-run demos to learn from.

<p align="center">
  <img src="docs/images/sep-config.svg" alt="" width="85%">
</p>

---

## ⚙️ Configuration

<p align="center">
  <a href="docs/config-reference.md">
    <img src="https://img.shields.io/badge/Config_Reference-docs/config--reference.md-cba6f7?style=flat-square" alt="Config Reference" />
  </a>
</p>

All configuration lives in `%USERPROFILE%\.config\AHK_WM\wm_config.ini`. Edit it, then press `Alt + R` to reload — no restart needed.

---

## 🔮 Roadmap

- **Per-monitor desktops** — independent desktop switching per monitor
- **Stable scroll-chain identity** — key cards by monitor hardware identity instead of the Windows monitor index, so a replug cannot shuffle the chain
- **Scroll state across reload** — persist cards and the current card in `wm_layout.dat`, not only the desktop window lists
- **Overview pagination** — collapse distant cards when a chain holds many of them, instead of scaling the whole strip down
- **Hidden-card side effects** — cards hidden because they overlap a monitor outside the chain disappear from Alt-Tab / the taskbar; offer a park-only fallback
- **Package managers** — Scoop, Chocolatey, winget distribution
- **Exclusion rule editor** — edit `[User-*]` rules in a GUI instead of hand-writing `exclude.ini`
- **Bar auto-hide & reveal** — currently only full hide; add occlusion-based auto-hide or transparency mode
- **Window rules** — apply a special layout when a matching window appears
- **Border animation polish** — smoother window-border and Overview-divider transitions

---

## ❓ Troubleshooting

| Symptom | Fix |
|---------|-----|
| Hotkeys fail in admin windows | Run script as Administrator |
| Pie menu customization broken | Install AHK v2 (not just the .exe) |
| Borders look offset | Adjust `Border` thickness or radius |

---

## 🤝 Contributing

- 🐛 **Bug reports** — Open an issue with repro steps and Windows version
- 💡 **Feature requests** — Open an issue with the `enhancement` label
- 🔧 **Pull requests** — Welcome. For large changes, open an issue first.

### Development tooling

Everything lives in `docs/tools/`:

| Tool | What it does |
|---|---|
| `validate.sh` | Syntax-check `wm.ahk` with `AutoHotkey64.exe /validate` (it is never executed). |
| `mk_testslots.sh` + `run_testslots.sh` | Extract the pure functions out of `wm.ahk` into a standalone script and run the 204 assertions over the slot model, layouts and exclusion rules. |
| `probe_pick.ahk` | Cross-check the two directional-pick orders over random layouts. |
| `sync_version.sh [--check]` | Push `global WM_Version` (the single version source) into the four documents that quote it. |
| `release.sh <X.Y.Z> [--commit] [--publish]` | bump → sync → validate → test → Ahk2Exe x86/x64 into `dist/`. Commits and tags only with `--commit`, pushes and creates the GitHub release only with `--publish`. |
| `migrate_config.py <old.ini> <out.ini>` | Merge an old `wm_config.ini` onto the current config template. |

Two things that bite when compiling by hand: the base for a v2 script is
`...\AutoHotkey\v2\AutoHotkey64.exe` (`Compiler\Unicode 64-bit.bin` is the **v1** base and
fails with `Failed to compile`), and in Git Bash you need `export MSYS2_ARG_CONV_EXCL='*'`
or `/in` / `/out` get rewritten into `C:/Program Files/Git/in` and Ahk2Exe complains about an
unrecognised parameter.

---

<p align="center">
  <img src="docs/images/thanks.svg" alt="Thanks" width="75%">
</p>

## 📄 License

[MIT](LICENSE) © 2024-2026 EngineeringMechanicsB
