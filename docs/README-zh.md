<div align="center">

# 🔲 AHK WM <sub>v2.16.0</sub>

<p>
  <img src="https://img.shields.io/badge/AutoHotkey-v2.0-cba6f7?style=flat-square" alt="AutoHotkey v2" />
  <img src="https://img.shields.io/badge/平台-Windows_7_~_11-b4befe?style=flat-square" alt="平台" />
  <img src="https://img.shields.io/badge/许可-MIT-f5c2e7?style=flat-square" alt="许可" />
  <img src="https://img.shields.io/badge/版本-v2.16.0-cba6f7?style=flat-square" alt="版本" />
</p>

<p>
  <a href="../README.md"><img src="https://img.shields.io/badge/README-English-cba6f7?style=flat-square" alt="English" /></a>
  <a href="README-zh.md"><img src="https://img.shields.io/badge/README-简体中文-b4befe?style=flat-square" alt="简体中文" /></a>
</p>

**轻量、快速、单文件的 Windows 窗口管理器 — AutoHotkey v2 驱动**

</div>

<p align="center">
  <img src="images/tagline-zh.svg" alt="AHK WM 标语" width="85%">
</p>

<p align="center">
  <img src="images/banner.png" alt="AHK WM Banner" width="90%">
</p>

---

## 📑 目录

- [✨ 功能概览](#-功能概览)
- [📸 截图](#-截图)
- [📦 安装](#-安装)
- [🚀 快速上手](#-快速上手)
- [🧰 详细功能](#-详细功能)
- [🔌 外部接口](#-外部接口)
- [⚙️ 配置](#️-配置)
- [🛠️ 更新日志](CHANGELOG-zh.md)
- [🔮 路线图](#-路线图)
- [❓ 常见问题](#-常见问题)
- [🤝 参与贡献](#-参与贡献)
- [📄 许可](#-许可)

---

## ✨ 功能概览

|  |  |  |
|---|---|---|
| 🖥️ **虚拟桌面** | 快捷键切换、移动、收集窗口 | 🧩 **智能平铺** |
| 📊 **状态栏** | 渐变、圆角、多显示器 | 🎨 **20+ 主题** |
| 🥧 **饼菜单** | 空格 + 右键 | ⌨️ **WTM 模式** |
| ✋ **KDE 风格拖拽** | Alt + 任意位置拖拽移动/缩放 | 🔤 **WinSelect** |
| 📋 **剪贴板历史** | 内置记录和查看 | 🔌 **外部接口** |
| ⏱️ **工作计时** | 可配置的进度条 | 📐 **吸附** |

> 两年日常使用打磨，尽可能减少干扰。

<p align="center">
  <img src="images/sep-tile.svg" alt="" width="85%">
</p>

---

## 📸 截图

| 预览 | 说明 |
|---------|-------------|
| ![Screenshots](images/Screenshots.png) | 桌面概览 — 边框、平铺、多窗口布局 |
| ![Smart Tile](images/Smart-tile.gif) | 智能平铺 — 一键排布所有窗口 |
| ![Pie Menu](images/pie-menu.gif) | 饼菜单 — 空格 + 右键 |
| ![WinSelect](images/window-Select.gif) | WinSelect — 快速选择堆叠窗口 |
| ![Bar Widgets](images/bar-widgets-2.png) | 状态栏 — 渐变部件、圆角 |
| ![Border Gradient](images/border-gradient.png) | 边框 — 高亮标识拖拽窗口 |
| ![Border Fullscreen](images/border-fullscreen.png) | 渐变边框 — 自定义您想要的彩色边框 |
| ![wtm mode](images/wtm.gif) | WTM 模式 — 键盘驱动的平铺模式，拥有完全可自定义的布局，简单的配置方式窗口动画支持。 |
| ![滚动平铺](images/scrollable-tiling.gif) | 无限滚动平铺 — 窗口在屏幕边缘继续外移，按需滚回；屏外页与屏内页使用同一套布局规则。 |
| ![Help](images/help-menu.png) | 内置帮助 —迅速查看所有快捷键 |

---

<p align="center">
  <img src="images/divider-zh.svg" alt="分隔线" width="85%">
</p>

## 📦 安装

1. 安装 **AutoHotkey v2** → https://www.autohotkey.com/
2. 下载 `wm.ahk`：[最新版本](https://github.com/EngineeringMechanicsB/AHK_WM/releases/latest)
3. **以管理员身份运行**（否则对管理员窗口无效）

<p align="center">
  <a href="https://github.com/EngineeringMechanicsB/AHK_WM/releases/latest">
    <img src="https://img.shields.io/badge/下载-最新版本-cba6f7?style=flat-square" alt="下载最新版本" />
  </a>
</p>

> ⚠️ 饼菜单运行以及外部脚本调用等高级功能需要 AHK v2。推荐安装AHK后直接运行 `.ahk` 脚本。

---

## 🚀 快速上手

| 操作 | 快捷键 |
|--------|--------|
| 📖 帮助 | `Alt + /` |
| 🧩 平铺当前显示器 | `Alt + D` |
| ✋ 拖拽移动窗口 | `Alt + 鼠标左键` |
| 📐 拖拽缩放窗口 | `Alt + 鼠标右键` |
| 🔄 切换桌面 1~9 | `Alt + 1 ~ 9` |
| 📦 移动窗口到桌面 | `Alt + Shift + 1 ~ 9` |
| 🚀 移动并跟随 | `Ctrl + Alt + 1 ~ 9` |
| 📊 开关状态栏 | `Ctrl + Alt + B` |
| ⌨️ WTM 模式（开关） | `Alt + Shift + D` |
| ⌨️ WTM 移动焦点 | `Alt + H / J / K / L` |
| ⌨️ WTM 交换窗口 | `Alt + Shift + H / J / K / L` |
| ⌨️ WTM 缩放窗口 | `Ctrl + Shift + H / J / K / L` |
| ⌨️ WTM 窗口发到相邻屏 | `Ctrl + Alt + Shift + H / L / K / J` |
| ⌨️ WTM 聚焦相邻屏 | `Ctrl + Alt + H / L / K / J` |
| ⌨️ WTM 单人全屏（保留状态栏） | `Alt + F` |
| ⌨️ WTM 真最大化（忽略状态栏） | `Alt + Shift + F` |
| 🗺️ WTM Overview 缩略图 | `Alt + O` |
| 💾 保存布局 | `Alt + Shift + S` |
| 🧲 收集所有窗口 | `Alt + Shift + G` |
| 📌 窗口置顶 | `Alt + T` |
| 🔃 重载脚本 | `Alt + R` |
| 🥧 饼菜单 | `空格 + 鼠标右键`拖拽 |
| ⚡ 电源菜单 | `Alt + X` |

<p align="center">
  <img src="images/sep-drag.svg" alt="" width="85%">
</p>

---

## 🧰 详细功能

| 功能 | 说明 |
|---------|-------------|
| 🖥️ **虚拟桌面** | 多个独立桌面，可通过自定义快捷键切换（`Alt+N`）、移动窗口（`Alt+Shift+N`）或带窗口切换（`Ctrl+Alt+N`）。非当前桌面窗口可最小化或隐藏。 |
| 🧩 **智能平铺** | 一键铺满当前显示器。支持按显示器自定义布局规则和间距。 |
| ✋ **KDE 风格拖拽** | 按住 `Alt` 在窗口任意位置拖拽即可移动。`Alt + 右键` 拖拽缩放。 |
| 🥧 **饼菜单** | 按住 `空格`，点右键出现径向菜单，朝不同方向移动鼠标释放后触发对应操作。 |
| 📊 **状态栏** | 多显示器状态栏，支持渐变色、圆角、每个元素独立对齐。显示桌面标签、时间、日期、进度条、系统状态等自定义部件，甚至支持外部脚本调用。 |
| 🖼️ **窗口边框** | 完全可自定义彩色窗口边框，支持渐变。置顶/拖拽/WTM/全窗口/外部接口边框共用一套边框引擎：紧跟所属窗口 z-order，并被上方窗口矩形裁剪，不闪烁、不叠合。 |
| ⌨️ **WTM 模式** | 进入即按规则铺满每块屏；`Alt + H/J/K/L` 移动焦点，`Alt + Shift + H/J/K/L` 移动窗口，`Ctrl + Shift + H/J/K/L` 缩放窗口，`Ctrl + Alt + Shift + H/L/K/J` 把窗口发到相邻屏，`Ctrl + Alt + H/L/K/J` 聚焦相邻屏。全屏/最大化窗口暂停该屏平铺；`[Tiling] AnimationDuration` 与 `AnimationFrameMs` 控制移动动画。没有配置项指定哪些桌面滚动，而是运行时用每桌面热键开关（`ScrollToggle`；卷轴优先于普通 WTM，`WTMToggleCurrent` 可只切换当前桌面的 WTM，二者均默认未绑定、在 `[Hotkeys]` 中自定义）；`ScrollMonitors=1,2` 指定全局链顺序，`ScrollAxis=vertical` 用于竖排屏幕。每张卡片按它当前所在显示器的规则重新平铺。`Alt+O` 打开 Overview（全部卡片；`Enter`/`Space` 确认）。 |
| 📐 **窗口吸附** | 拖拽窗口到屏幕边缘或其他窗口时自动吸附，可配置吸附距离和脱离距离。 |
| 🖱️ **光标下窗口操作** | 非 WTM 状态下，关闭、最小化、最大化、置顶、透明度、吸附、固定、移桌面、排除、诊断、终端/编辑器全部作用于**鼠标下**的窗口，与焦点窗口无关；WTM 状态下这些操作全部改为作用于**焦点窗口**。关闭热键的目标可用 `[General] CloseWindowTarget=auto\|cursor\|focused` 配置；在 WTM/卷轴中光标落在置顶/排除/未受管窗口上时始终关闭它自己；光标不在任何窗口上则不关闭。 |
| 🎨 **主题** | 20+ 内置主题，一键导出当前主题为自定义配色。 |
| ⏱️ **工作计时** | 可配置的工作时段，状态栏显示进度条。 |
| 📋 **剪贴板历史** | 自动记录所有复制文本到文件，带时间戳。 |
| ⚡ **电源菜单** | 关机 / 休眠 / 重启菜单，渐变按钮。 |

---

## 🔌 外部接口

AHK_WM 监听 `WM_COPYDATA` 消息，外部脚本可以向**状态栏**推送文本或在**屏幕**弹出通知——并支持完整的视觉自定义。

### OSD（屏幕提示）

```ahk
; 基础用法 — 使用配置文件默认值
AHK_WM_OSD("编译完成！", 3000)

; 逐次覆盖外观（所有键可选，未指定则回退配置文件值）
AHK_WM_OSD("磁盘满了！", 5000, "fs=36,bg=CC3333,tx=FFFFFF,op=95,pos=30")
```

**可用覆盖键**（完整表格见 `docs/config-reference-zh.md`）：

| 键 | 含义 | 默认值 |
|---|---|---|
| `fs` | 字体大小 | 配置 `OSDFontSize` (20) |
| `op` | 不透明度 % | 配置 `OSDOpacity` (78) |
| `pos` | 垂直位置 % | 配置 `OSDPositionPct` (80) |
| `x` / `y` | 像素/百分比坐标 | *(居中 / 配置)* |
| `bg` / `tx` | 背景色 / 文字色 | 主题颜色 |
| `wr` | 最大宽度（自动换行）| 屏幕宽 × 0.85 |
| `rd` / `rr` | 圆角开关 + 半径 | 配置值 |
| `fn` | 字体名称 | 配置 `FontName` |
| `tag` | 逻辑标签（同标签新 OSD 替换旧 OSD）| *(无)* |

外部 OSD 运行在独立实例池，与 `wm.ahk` 自身的内部 OSD 互不干扰。

### Bar 自定义部件（`external_N`）

Bar和OSD一样留下了外部接口，可以从其他脚本推送内容：
```ahk
WMBarPush(1, "0.5/0.8", "正在播放：Hey Jude — The Beatles")
WMBarPush(2, (200-550)/1920， "Take a sad song`nand make it better")  ; `n = 换行符，渲染为两行
```

### 窗口投递与外观（`WINDOW:` / `POS:` / `QUERY:DESKTOP`）

外部脚本不仅可以在桌面 n 打开新窗口，还能同时指定位置、置顶、窗口透明度与自定义边框：

```ahk
; 在桌面 2 打开新进程窗口：居中、置顶、85% 不透明、三色渐变圆角边框
AHK_WM_Send("WINDOW:desktop=2,pid=" pid ",title=MyWin,timeout=5000"
          . ",pos=1/4,1/4,1/2,1/2,top=on,wop=85"
          . ",border=on,bcolor=FF5555+FFAA00+66CCFF,bmode=full"
          . ",bthick=40,boffset=15,bradius=18,brounded=on,bopacity=80")

; 改写已有窗口：换边框颜色/关闭边框/取消置顶/取消透明度
AHK_WM_Send("POS:hwnd=0x123456,bcolor=00FF88+0099FF,bradius=24,top=off")

; 查询自己所在桌面（返回 1–9）
d := AHK_WM_QueryDesktop(myHwnd)
```

- `WINDOW:` 异步等待新窗口出现（pid / exe / class / title / hwnd 匹配），不阻塞调用方。
- `pos=x,y,w,h` 与配置 `Rules` 的分数写法一致（`1`=满，`1/2`=一半，也支持 `0.5`/`50%`），相对显示器工作区。
- `tile=on` 对目标显示器智能平铺；目标桌面同开 WTM/卷轴时由 WTM 自动布局接管。
- 边框参数与 `[Border]`/`[Theme]` 对齐：`bcolor`、`bmode`、`bthick`、`boffset`、`boffsettop`、`bopacity`、`brounded`、`bradius`（短别名 `bc/bm/bt/bo/bot/bop/br/brad`）；渐变用 `+` 连接颜色。
- 目标桌面、WTM/卷轴的每桌面开关、置顶窗口与焦点在 Reload（`Alt+R`）后完整恢复；若此时有窗口新打开则不会抢走焦点。

### 随附示例

开箱即用的示例脚本位于 `docs/Examples/OSDExamples/`、`docs/Examples/BarExamples/` 和
`docs/Examples/WindowExamples/`（窗口投递/定位/外观/查询，含 AutoHotkey 与 Python 版本），
每种均提供英文（`En/`）和中文（`Ch/`）双语版本，注释详尽含完整参数文档。

### Claude Code 集成

```json
{
  "hooks": {
    "Stop": [
      { "command": "C:\\Users\\Administrator\\Desktop\\AHK_WM\\docs\\Examples\\OSDExamples\\Ch\\osd-simple.ahk" }
    ]
  }
}
```

通过简单的配置，即可让Claude Code每次运行完成后弹出运行完成的提示，同样的思路可以拓展很多用法——任务计划、CI 流水线、番茄钟都行。

📂 `docs/Examples/OSDExamples/`、`docs/Examples/BarExamples/` 和 `docs/Examples/WindowExamples/` — 多个开箱即用的示例脚本，可以参考学习。

<p align="center">
  <img src="images/sep-config.svg" alt="" width="85%">
</p>

---

## ⚙️ 配置

<p align="center">
  <a href="config-reference-zh.md">
    <img src="https://img.shields.io/badge/配置参考-docs/config--reference--zh.md-cba6f7?style=flat-square" alt="配置参考" />
  </a>
</p>

所有配置在 `%USERPROFILE%\.config\AHK_WM\wm_config.ini` 中。编辑后按 `Alt + R` 重载即可，无需重启。

---

## 🔮 路线图

- **多显示器独立桌面** — 每显示器独立切换桌面
- **滚动链稳定身份** — 卡片按显示器硬件身份记忆，而不是 Windows 显示器编号，避免插拔后链条错位
- **重载后保留滚动状态** — 把卡片序列和当前卡片写进 `wm_layout.dat`，而不只是桌面窗口列表
- **Overview 分页** — 卡片很多时折叠远处卡片，而不是把整条带缩得很小
- **隐藏卡片副作用** — 压到链外显示器时卡片会隐藏，窗口从 Alt-Tab / 任务栏消失；提供只停靠不隐藏的降级模式
- **包管理器** — Scoop、Chocolatey、winget 分发
- **排除规则编辑器** — 用图形界面编辑 `[User-*]` 规则，不用手写 `exclude.ini`
- **BAR自动隐藏和显示** — 现在仅仅是全盘隐藏，添加一个遮挡自动隐藏或者降低透明度模式
- **窗口规则** — 特定窗口出现时自动套用特殊排列
- **边框动画优化** — 让窗口边框与 Overview 分割线的过渡更顺滑

---

## ❓ 常见问题

| 现象 | 解决 |
|------|------|
| 管理员窗口快捷键无效 | 以管理员身份运行脚本 |
| 饼菜单自定义不生效 | 安装 AHK v2（仅 exe 不够） |
| 边框偏移 | 调整 `Border` 粗细或圆角 |

---

## 🤝 参与贡献

- 🐛 **Bug 报告** — 提交 Issue，附重现步骤和 Windows 版本
- 💡 **功能建议** — 提交带 `enhancement` 标签的 Issue
- 🔧 **Pull Request** — 欢迎。大改动请先开 Issue 讨论。

### 开发工具

都在 `docs/tools/`：

| 工具 | 作用 |
|---|---|
| `validate.sh` | 用 `AutoHotkey64.exe /validate` 检查 `wm.ahk` 语法（不会真的执行脚本）。 |
| `mk_testslots.sh` + `run_testslots.sh` | 把 `wm.ahk` 里的纯函数抽出来拼成独立脚本，跑 204 条断言（槽位模型、布局、排除规则）。 |
| `probe_pick.ahk` | 在随机布局上交叉验证两套方向选取顺序。 |
| `sync_version.sh [--check]` | 把 `global WM_Version`（唯一版本源）注入引用了它的四个文档。 |
| `release.sh <X.Y.Z> [--commit] [--publish]` | bump → 同步 → 校验 → 断言 → Ahk2Exe 编译 x86/x64 到 `dist/`。只有 `--commit` 才提交打标签，只有 `--publish` 才 push 并创建 GitHub Release。 |
| `migrate_config.py <旧.ini> <新.ini>` | 把旧版 `wm_config.ini` 合并到当前配置模板上。 |

手动编译时的两个坑：v2 脚本的 base 是 `...\AutoHotkey\v2\AutoHotkey64.exe`
（`Compiler\Unicode 64-bit.bin` 是 **v1** base，会报 `Failed to compile`）；在 Git Bash 里必须
`export MSYS2_ARG_CONV_EXCL='*'`，否则 `/in` `/out` 会被改写成 `C:/Program Files/Git/in`，
Ahk2Exe 会弹「无法识别的参数」。

---

<p align="center">
  <img src="images/thanks-zh.svg" alt="致谢" width="75%">
</p>

## 📄 许可

[MIT](LICENSE) © 2024-2026 EngineeringMechanicsB
