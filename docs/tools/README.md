# Tools Index / 工具索引

辅助脚本与测试工具。都不参与 `wm.ahk` 的运行时，只用于开发、验证和排障。

| Tool | 用途 | 依赖 / 备注 |
|---|---|---|
| `validate.sh` | 纯语法检查（`AutoHotkey64.exe /validate`），不执行脚本 | AutoHotkey v2 |
| `sync_version.sh` | 版本号唯一源同步：`--set X.Y.Z` 改 `wm.ahk` 并同步文档，`--check` 检查文档漂移与 CHANGELOG 条目 | bash + perl |
| `release.sh` | 发布链：`--set` 版本 → 检查 → 语法 → 断言 → Ahk2Exe 编译；`--commit` / `--publish` 才动 git | Ahk2Exe、AutoHotkey v2 |
| `mk_testslots.sh` | 从 `wm.ahk` 抽取纯函数，重建 `test_slots.ahk` | bash + awk |
| `run_testslots.sh` | 运行槽位/方向数学断言（不移动窗口） | AutoHotkey v2、PowerShell |
| `test_slots_body.ahk` | 断言主体（手写）；`test_slots.ahk` 是生成物，已 gitignore | — |
| `probe_pick.ahk` | 对比旧/新方向选取算法，随机布局 diff 探针 | AutoHotkey v2 |
| `check_borders.ps1` | 列出所有 `AHKWM_BORDER` 边框窗口，排查泄漏 | PowerShell |
| `migrate_config.py` | 把旧 `wm_config.ini` 合并到当前 `DefaultIni`，输出 UTF-16 | Python 3 |
| `ahk-error-watcher.ahk` | 监控 AHK 报错弹窗：截图 → OCR → 记录原文 → 自动关闭 | `ocr.ps1`、PowerShell 5.1 |
| `ocr.ps1` | Windows.Media.Ocr 封装（截图或读 PNG → 文本） | PowerShell 5.1、系统 OCR 语言包 |
| `gif.bat` | FFmpeg 两遍调色板 GIF 转换示例 | ffmpeg |
| `AI-HANDOFF.md` | **接手先读**：项目结构、代码地图（按函数/类）、核心数据模型与不变量、关键技术、修改与部署流程（不绑定版本） | — |
| `AI-NOTES.md` | 长期有效的环境与 AHK v2 踩坑（编码、ByRef、`//`、`/validate`、错误弹窗、测试限制、风格约定） | — |
| `01-算法说明.md` | 平铺槽位 / 方向 / 卷轴链与 Card / Overview / 统一边框引擎的算法说明 | — |
| `02-常见问题与排障.md` | 长期排障手册：热键、窗口/桌面、卷轴、边框、外部接口、Reload、报错的现象与根因 | — |
| `03-设计约定与扩展.md` | 设计原则、模块扩展点（配置/热键/接口/边框/每桌面状态）、已知取舍与后续扩展 | — |
| `user-scripts/` | 个人启动脚本与依赖（StartUP / Launcher / GuiPing / PrintScreen / OSD 通知） | 见子目录 README |

相关文档 / 示例：

- `docs/Examples/OSDExamples/`、`docs/Examples/BarExamples/`、`docs/Examples/WindowExamples/` — 中英双语示例（AHK 与 Python）
- `docs/config-reference.md` / `docs/config-reference-zh.md` — 配置与外部接口参考
- `docs/CHANGELOG.md` / `docs/CHANGELOG-zh.md` — 更新日志

常用命令：

```bash
bash docs/tools/validate.sh
bash docs/tools/run_testslots.sh
bash docs/tools/sync_version.sh --check
bash docs/tools/release.sh 2.16.2 --commit --publish
```
