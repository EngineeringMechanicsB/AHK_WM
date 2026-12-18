# AI 交接文档 — AHK_WM 项目结构、关键技术与修改指南

> 面向接手修改 `wm.ahk` 的 AI / 开发者。**本文不绑定版本号、不写具体行号**；
> 行号会随代码漂移，请用文中的函数 / 类名搜索定位。

配套文档：

| 文档 | 内容 |
|---|---|
| `docs/tools/01-算法说明.md` | 平铺、槽位、方向、卷轴、Overview、边框引擎的计算方式 |
| `docs/tools/02-常见问题与排障.md` | 常见现象、根因与排查方法（含历史坑） |
| `docs/tools/03-设计约定与扩展.md` | 设计决策、扩展点、未做功能 |
| `docs/tools/AI-NOTES.md` | 环境与 AHK v2 踩坑（编码、`/validate`、ByRef 等） |
| `docs/config-reference.md` / `-zh.md` | 配置项与外部接口完整参考 |
| `docs/Examples/` | OSD / Bar / Window 接口的中英双语示例（AHK + Python） |
| `docs/CHANGELOG.md` / `-zh.md` | 更新日志 |

---

## 1. 这台机器上的路径

| 角色 | 路径 |
|---|---|
| git 仓库（代码在此） | `C:\Users\Administrator\Desktop\AI\AHK_WM\repo` |
| 工作文档（不提交） | `C:\Users\Administrator\Desktop\AI\AHK_WM\work\docs` |
| 备份 | `C:\Users\Administrator\Desktop\AI\AHK_WM\history\backups` |
| **实际运行的副本** | `C:\Users\Administrator\Desktop\zxw\StartUp\wm.ahk` |
| 配置 | `C:\Users\Administrator\.config\AHK_WM\wm_config.ini`（UTF-16 LE） |
| 排除规则 | `C:\Users\Administrator\.config\AHK_WM\exclude.ini` |
| 运行日志 | `C:\Users\Administrator\.config\AHK_WM\wm.log`（+ `.old`） |
| AutoHotkey | `C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe` |

改仓库 ≠ 改运行中的脚本：改完并验证后复制到运行副本，用户按 `Alt+R` 重载。
不要直接编辑运行副本；改任何东西前先备份到 `history/backups/`。

### 编码

- `wm.ahk`：**UTF-8 带 BOM**（BOM 掉了中文会乱）。
- `wm_config.ini`、`docs/Examples/example-configs/wm_config.ini`：**UTF-16 LE**。
  用 UTF-8 工具重写会毁配置；Python 读写用 `encoding='utf-16'`，保留原换行风格。
- 修改 `wm.ahk` 用 Python 时：`encoding='utf-8-sig'`，注意换行（读进来统一 `\n`，写回按原文件的 CRLF/LF 恢复），否则会刷新整份 diff。

---

## 2. 项目一句话与代码地图

单文件 AutoHotkey v2 窗口管理器：虚拟桌面 + 智能平铺 + WTM（键盘平铺/卷轴/Overview）+
统一边框引擎 + 状态栏/OSD/饼菜单/WinSelect/剪贴板 + `WM_COPYDATA` 外部接口。

按功能找函数/类（不要背行号）：

| 区段 | 关键名字 | 说明 |
|---|---|---|
| 全局与配置 | `WM_Version`、`DefaultIni`、`LoadOrInitConfig`、`CfgRead`、`IniRead` | 默认配置模板、旧键回退、迁移 |
| 日志 | `WMLog`、`WMLogErr`、`WMGuard` | 分级、去重、轮转 |
| 热键 | `NormalizeHotkey`、`HotkeyOnce`、`RegHotkey`、`RegisterAllHotkeys` | 自然语法 → AHK 写法；按住只触发一次 |
| 桌面 | `Desktops`、`AlwaysVisible`、`DesktopFocus`、`SwitchDesktop`、`MoveWindowToDesktop`、`HideWin`/`ShowWin` | 虚拟桌面成员表与显隐 |
| 平铺数学 | `ParseLayoutRules`、`GetSlotTable`、`SlotAssign`、`GetTileArea`、`TileWindowsOnMonitor`、`TileCurrentMonitor` | 槽位表、规则优先、可见边框适配 |
| 窗口收集 | `GetVisibleWindow`、`GetVisibleWindowsOnMonitor`、`IsTilableWindow`、`GetWindowVisualRect`、`FitWindowRect` | DWM 可见矩形、过滤 |
| WTM | `class WTM`：`Activate`/`Deactivate`/`_StopMode`/`Toggle`/`ToggleCurrent`/`ToggleScroll`、`AutoTile`、`_RePlace`、`RebuildOrder`、`Tick`、`FocusDir`、`MoveDir`、`Resize`、`CloseFocused` | 平铺模式、每桌面状态、焦点/移动/缩放 |
| 卷轴链 | `WTM` 内 `ScrollChain`、`ScrollPages`（卡片数组）、`_ScrollInit`/`_ScrollRestore`/`_ScrollSync`/`_ScrollCompute`/`_ScrollApplyLayout`、`_ScrollMovePage` | 显示器链 + Card 模型 |
| Overview | `ToggleOverview`、`_OverviewEnter`、`_ComputeModelRects`、`_OverviewApplyViewport`、`_OverviewDrawDividers` | 画布坐标 + 视口平移 |
| 边框 | `class BorderFrame`、`BorderZInit`/`BorderZSnapshot`/`BorderZClips`/`BorderEnginePlace`、`class DragBorder`、`class PinBorder`、`WTM.BorderMap`、`class AllBorders`、`ExtBorderFrames` | 统一 z-order 跟随 + 遮挡裁剪 |
| 窗口操作 | `_GetTargetHwnd`、`ResolveCloseWindowTarget`、`CloseWindowAny`、`ToggleTopUnderMouse`、`AdjustTransparency`、`SnapWindow` | 光标/焦点目标、关闭例外 |
| 状态栏 | `ParseBarLayout`、`class BarInstance`、`CreateStatusBar`、`UpdateStatusBar`、`external_N` | 多栏、渐变、外部部件 |
| OSD | `class OSD`、`OSD.Show`、`OSD.ShowExternal` | 内部单实例 + 外部独立池 |
| 外部接口 | `_WM_OnCopyData`、`_ExtEnqueue`、`_ExtHandlePos`、`_ExtExecuteWindow`、`_ExtApplyProps`、`_ExtQueryDesktop`、`_ExtBorderTick` | `OSD:`/`BAR:`/`WINDOW:`/`POS:`/`QUERY:DESKTOP` |
| 重载状态 | `SaveLayoutStateForReload`、`RestoreLayoutState`、`WTM.RestoreFromReload` | `wm_layout.dat` 持久化 |
| 其它 | `class PieMenu`、`class WinSelect`、剪贴板、电源菜单、`WelcomeScreen` | 辅助模块 |

---

## 3. 核心数据模型与不变量

```ahk
; 桌面
CurrentDesktop, Desktops[d], AlwaysVisible, DesktopFocus
; 每桌面 WTM/卷轴状态
WTM.GlobalOn, WTM.DesktopOn[d], WTM.DesktopScroll[d]
WTM.DesktopOrders[d], WTM.DesktopFocusWTM[d], WTM.DesktopExcluded[d]
WTM.DesktopAdoptTop[d], WTM.ScrollDesktop[d]
; 会话内
WTM.Active, WTM.TileOrder, WTM.FocusHwnd, WTM.Excluded, WTM.AdoptTop
WTM.ScrollOn, WTM.ScrollChain, WTM.ScrollPages, WTM.ScrollView
WTM.BorderMap, WTM.BorderState
; 边框引擎
Border_Hwnds（所有边框窗口登记表）, ExtBorderFrames（外部窗口自定义边框）
; 外部接口
ExtPending（等待捕获的窗口请求）, ExtAssigned, Ext_DeferredTile
```

必须维持的约束：

1. **最小化窗口不参与收集/归拢**（`WinGetPos` 会返回假 `160×28`）；只移动不改尺寸用 `_MoveNoResize`。
2. 非当前桌面 / 屏外卷轴卡片的坐标必须停在所有显示器并集之外，或被隐藏。
3. `ScrollView` 从 1 开始；`ScrollPages` 空时视为 1；改卡片后调 `_ScrollReindex`。
4. `ScrollOwner` / `ScrollPageOf` 必须与 `ScrollPages` 一致。
5. **所有边框**（置顶/拖拽/WTM/全窗口/外部）走 `BorderEnginePlace`：
   直接位于所属窗口正上方（同 topmost/普通层），区域减去所有位于窗口上方的可见窗口矩形。
   不要恢复"每帧 `WinSetAlwaysOnTop`"或各自算 z-order。
6. `Border_Hwnds` 必须随 `BorderFrame` 创建/销毁同步（直接 `DestroyWindow` 的路径也要删除登记）。
7. 非 WTM 的窗口操作目标 = 光标下窗口（`_GetTargetHwnd`）；关闭热键走
   `ResolveCloseWindowTarget` + `[General] CloseWindowTarget`（光标不在任何窗口上不关闭任何窗口）。
8. WTM/卷轴规则：`ScrollToggle` 开启卷轴会自动开 WTM+卷轴，关闭卷轴会同时退出 WTM；
   `WTMToggle` 是全局开关并清空桌面覆盖；`WTMToggleCurrent` 只切当前桌面。
9. 外部接口的 `WINDOW:` 必须异步、不阻塞调用方；`QUERY:DESKTOP` 的 LRESULT 为桌面号。
10. Reload 恢复时若前台是新打开的窗口不抢焦点；否则恢复原焦点。

---

## 4. 关键技术

### 4.1 边框引擎与 WinEvent

- `BorderZInit()` 注册 `SetWinEventHook`：`EVENT_SYSTEM_FOREGROUND (0x0003)`、
  `EVENT_OBJECT_REORDER (0x8004)`、`EVENT_OBJECT_SHOW (0x8002)`，回调只向隐藏辅助窗口
  `PostMessage(0x8001, event, hwnd)`（跨线程安全），`_BorderZOnNotify` 在主线程刷新边框并
  派发窗口显示事件给外部接口。
- `BorderZSnapshot()` 一次遍历顶层 z-order 得到可见窗口矩形表；`BorderZClips()` 取 owner
  上方窗口矩形，裁剪到边框局部坐标；`BorderEnginePlace()` 缓存区域签名，仅在几何/遮挡变化时
  `SetWindowRgn`，并只在 z-order 不正确时用 `SetWindowPos` 插到 owner 正上方一次。
- 分层透明 GUI 首次 `Show` 必须在屏幕内，否则 DWM 可能不合成（先屏内显示再移动到目标坐标）。
- `BorderFrame` 的创建/销毁同时维护 `Border_Hwnds`；孤儿清扫（`SweepOrphanBorders` /
  `_ForceSweepBorders`）要保留所有边框表（含 `ExtBorderFrames`）。

### 4.2 外部接口

- 入口 `_WM_OnCopyData`（`WM_COPYDATA 0x4A`，wParam 为发送方窗口句柄），支持
  `OSD:`、`BAR:`、`WINDOW:`、`POS:`、`QUERY:DESKTOP`。细节见 `docs/config-reference*.md`。
- `WINDOW:` 匹配键：`pid` / `exe` / `class` / `title` / `title_re` / `hwnd`；
  带 `pid` 时立即扫描已存在窗口；无 pid 时快照已匹配窗口，只捕获请求之后新出现的窗口。
  `timeout` 到期写 WARN 并丢弃；`_ExtPumpTick` 100ms 兜底 + SHOW 事件即时捕获。
- 分数位置 `pos=x,y,w,h` 与配置 `Rules` 对齐（`1`、`1/2`、`0.5`、`50%`），相对工作区
  （`BarReserve` 扣除状态栏）；`+` 分隔渐变颜色（`,` 是键分隔符）。
- 外观参数由 `_ExtApplyProps` 处理：`top`、`wop`、`border`、`bcolor`、`bmode`、
  `bthick`、`boffset`、`boffsettop`、`bopacity`、`brounded`、`bradius`（及短别名）；
  0–100 刻度值用 `Pct2Border` / `Pct2Alpha` 换算成 px / alpha。
- 调用方可用 `STARTUPINFO/SW_HIDE` 或最小化方式创建窗口再用 `hwnd=` 投递（无闪烁）；
  目标桌面为当前桌面时 `_ExtExecuteWindow` 先 `WinShow`/`WinRestore` 再定位/平铺，后台桌面保持隐藏/最小化。
- 后台桌面 `tile=on` 在隐藏窗口前解析显示器编号并存入 `Ext_DeferredTile`，
  `SwitchDesktop` 切到该桌面且不在 WTM 时执行 `_ExtTileMonitor`。
- 外部边框在 `_ExtBorderTick` 中刷新，走统一边框引擎；窗口最小化/不可见时隐藏边框。

### 4.3 WTM / 卷轴 / 状态切换

- 进入 `OnDesktopSwitched(target, fromInactive)` 会：清理上桌面瞬态 → 恢复该桌面顺序、
  卷轴快照、浮动窗口、焦点 → `AutoTile` → 刷新边框 → 启动 `Tick` / 挂起 AllBorders。
- `Deactivate` → `_StopMode(keepState, showOSD, rebuildAll)`：退出全屏/单人/浮动、
  显示滚动隐藏窗口、归拢屏外窗口、清边框。切到非 WTM 桌面时用 `keepState=true`
  保留该桌面顺序/卷轴/焦点以便切回。
- 每个桌面状态在切走时由 `SaveOrderForDesktop` 保存；`Reload` 写入 `wm_layout.dat`
  （`GW / WM<n> / WS<n> / WF<n> / WO<n> / WX<n> / WP<n>`），启动后
  `WTM.RestoreFromReload` 静默恢复（临时把 `WTM_AnimMs := 0`）。
- 卷轴卡片模型：`ScrollChain` 是显示器编号数组，每个 `ScrollPages[k]` 是一张卡片的窗口数组；
  `ScrollView` 是第 1 个槽位显示的卡片号，始终有 `ScrollPages.Length >= 1`。
- WTM 内 `Alt+T` 悬浮：`Excluded` + `_MoveFloated` 居中/固定尺寸；进入 WTM 前已置顶的
  窗口由 `_AdoptTopmost` 接管为悬浮并在退出时通过 `AdoptTop` 恢复原置顶状态。

### 4.4 窗口放置与 DWM

- `GetWindowVisualRect` 用 `DWMWA_EXTENDED_FRAME_BOUNDS` 取可见边框；`FitWindowRect`
  把目标可见矩形换算成 `SetWindowPos` 外框（`[Tiling] FrameFit`）。
- `WinMove` 对最小化窗口会写坏恢复尺寸；只移位置用 `_MoveNoResize`。
- 平铺槽位量化到像素网格，`Rules` 字符串可直接从日志复制回配置。

---

## 5. 怎么安全地改代码

1. **先备份**：`repo/wm.ahk` 和运行副本各备份一份到 `history/backups/wm.ahk.*`。
2. **先定位再改**：用 `grep` 搜函数/类名；不要依赖旧文档行号。
3. **改完必须通过**：
   - `bash docs/tools/validate.sh wm.ahk`（纯语法，`OK` 才继续）
   - `bash docs/tools/run_testslots.sh`（槽位/方向数学断言，应显示 `全部通过`）
   - 改动外部接口/示例：`validate.sh docs/Examples/WindowExamples/*/*.ahk` + Python 语法检查
4. **部署**：`cp repo/wm.ahk "C:/Users/Administrator/Desktop/zxw/StartUp/wm.ahk"`，让用户 `Alt+R`
   重载；改完不要直接提交，先让用户测试。
5. **调试**：
   - `[Logging] Level=DEBUG`、`[Tiling] WTMDebug=on` 临时开诊断日志，用完删除临时日志。
   - 错误弹窗监控：`docs/tools/ahk-error-watcher.ahk`（配合 `ocr.ps1`）记录到 `docs/tools/errors.log`。
   - `docs/tools/check_borders.ps1` 列出 `AHKWM_BORDER` 窗口查边框泄漏。
   - `docs/tools/probe_pick.ahk` 随机布局验证方向选择。
6. **注释与提交**：英文在前、中文简短；避免叙事性注释；提交信息 `<type>: <摘要>`，
   不提交 `*.exe`、`*.bak`、运行副本、截图等产物。
7. **跨模块改动先想数据流**：桌面成员 → WTM/卷轴 → 边框 → 外部接口 → Reload 状态，
   五处状态要同步（例如外部接口添加窗口是否进入 `Desktops[d]`、是否触发平铺、是否被 WTM 接管）。
8. **版本号只在用户要求时改**：`bash docs/tools/sync_version.sh --set X.Y.Z`
   会同步 README / 配置参考的版本号，并检查两份 CHANGELOG 存在 `### vX.Y.Z` 条目。

---

## 6. 测试环境与限制

- 本机常见只有一块屏（1600×900）：跨屏、混合 DPI、多屏卷轴链需在用户多屏环境验证。
- 发布 exe 编译可用 `bash docs/tools/release.sh <版本>`（或直接用 `Ahk2Exe.exe /in wm.ahk /out dist/wm64.exe /base "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe"`，32/64 位分别编译；产物在 `dist/`，已被 gitignore）。语法检查仍优先用 `validate.sh`，编译成功只作为发布验证。
- 无 `#Warn` 下 AHK v2 未赋值变量可能只在运行时暴露；写完用最小脚本+错误监控验证。

---

## 7. 外部接口速查（最常用）

```text
OSD:文本[:时长ms][:fs=N,op=N,bg=RRGGBB,tx=RRGGBB,pos=N,rd=on,rr=N,tag=...]
BAR:N:lo/hi:文本:bg=RRGGBB,tx=RRGGBB,rd=on,rr=N,fs=N,wrap=N
WINDOW:desktop=N,pid=N|hwnd=0x...|exe=...|class=...|title=...
       [,pos=x,y,w,h][,mon=N|cursor|primary][,tile=on]
       [,top=on|off][,wop=10..100|off][,border=on|off]
       [,bcolor=RRGGBB[+RRGGBB...]][,bmode=full|top][,bthick=0..100]
       [,boffset=0..100][,boffsettop=0..100][,bopacity=0..100]
       [,brounded=on|off][,bradius=N][,timeout=ms]
POS:<same keys, usually hwnd=0x...>
QUERY:DESKTOP[:hwnd=0x...|pid=N]    ; LRESULT = 1..9, 0 = unknown
```

- `WINDOW:` / `POS:` 返回 1=已执行或已受理，0=失败/格式错误，-1=未找到 wm.ahk。
- 完整键表与例子见 `docs/config-reference-zh.md` 和 `docs/Examples/`。

---

## 8. 修改前自检

- [ ] 备份存在（repo + 运行副本）
- [ ] `validate.sh` / `run_testslots.sh` 通过
- [ ] 最小化/隐藏窗口未参与 `WinMove` 或尺寸计算
- [ ] 新边框按钮/帧已登记到 `Border_Hwnds` / 对应表，孤儿清扫保留
- [ ] 外部接口异步不阻塞、匹配键跳过调用者自身窗口
- [ ] 改桌面/卷轴/WTM 开关时同步了状态表与 Reload 持久化
- [ ] 错误监控无新增记录，临时诊断日志已删
- [ ] 中英文文档/示例同步（用户明确要求时；CHANGELOG 归入对应条目）
