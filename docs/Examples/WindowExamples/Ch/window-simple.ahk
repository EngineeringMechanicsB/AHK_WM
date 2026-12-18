#Requires AutoHotkey v2.0
#SingleInstance Force
; ==============================================================================
; 窗口示例 1 — 最基础：把新窗口投递到指定桌面
; ==============================================================================
;
; 【功能说明】
;   本示例演示 AHK_WM 外部接口的最基础用法：
;     1. 启动一个普通程序（记事本），得到它的 PID
;     2. 发送一条 WINDOW: 指令，把这个新窗口送到虚拟桌面 2
;     3. 如果当前就在桌面 2 会立刻看到它；如果当前在其他桌面，
;        窗口会被隐藏，切到桌面 2 时自动显示
;
;   本示例只用到 2 个键：desktop 和 pid。其它键（位置、置顶、边框、
;   透明度等）在后续示例中逐步加入，建议按顺序阅读：
;     window-position.ahk  分数定位 / 显示器 / 自动平铺
;     window-style.ahk     置顶 / 窗口透明度 / 自定义边框（颜色/渐变/圆角/粗细）
;     window-query.ahk     查询窗口所在桌面
;
; 【使用前提】
;   1. AHK_WM (wm.ahk) 正在运行（任务栏/托盘能看到它）
;   2. 本脚本用 AutoHotkey v2 运行
;   3. 接口通过隐藏窗口 "wm.ahk ahk_class AutoHotkey" 接收 WM_COPYDATA，
;      因此脚本里必须先 DetectHiddenWindows(true)（辅助函数已处理）
;
; 【协议格式】
;   WINDOW:<键=值,键=值,...>
;
;   本示例使用：
;     desktop=N    目标虚拟桌面编号 1-9。省略表示当前桌面。
;                  目标桌面不是当前桌面时，窗口会被立即隐藏（最小化/隐藏），
;                  切到该桌面时恢复显示。
;     pid=N        新窗口所属进程的 PID。WINDOW 是异步接口：发出指令后
;                  wm.ahk 会监听窗口显示事件，等这个进程的窗口出现再捕获；
;                  不会阻塞调用脚本，也不会因为窗口出现得慢而卡死。
;     timeout=ms   等待窗口出现的超时时间，默认 3000ms，最大 60000ms。
;                  超时后 wm.ahk 在日志写 WARN 并丢弃这条请求。
;
;   其它常用匹配键（本例不用，后续示例演示）：
;     hwnd=0x...   已经存在的窗口句柄，直接指定（与 pid 二选一）
;     title=...    标题包含的文本（可用 title_re= 正则）
;     exe=... / class=...  进程名 / 窗口类名
;     pos=x,y,w,h  分数坐标（见示例 2）
;     top= / wop= / border= / b* 等外观参数（见示例 3）
;
;   返回：1 = 已执行或已进入等待捕获队列；0 = 失败；-1 = 未找到 wm.ahk
;
; 【工作流程】
;   1. Run("notepad.exe",,, &pid) 启动记事本，拿到 PID
;   2. AHK_WM_Send("WINDOW:desktop=2,pid=...") 发出指令
;      - 若记事本窗口已经出现：按 pid 立即匹配并处理
;      - 若还没出现：进入待捕获队列，窗口显示时（WinEvent）立刻捕获；
;        同时每 100ms 兜底扫描一次，直到 timeout
;   3. wm.ahk 把窗口加入桌面 2 的成员表；当前桌面不是 2 时隐藏它
;   4. 弹窗提示返回结果，脚本退出；记事本窗口保留
;
; 【使用方法】
;   双击运行本脚本 → 弹出结果窗口 → 切到桌面 2 查看记事本。
;   关闭记事本即可清理（或使用 wm.ahk 的关闭热键）。
;
; 【常见问题】
;   - 弹窗显示 -1：wm.ahk 没有运行，或脚本退出前还没启动
;   - 弹窗显示 0：参数格式错误（检查键值之间用英文逗号、不要多空格）
;   - 返回 1 但桌面 2 没看到窗口：确认记事本真的启动了；查看
;     %USERPROFILE%\.config\AHK_WM\wm.log 是否有 "Ext window" 记录
; ==============================================================================

pid := 0
Run("notepad.exe", , , &pid)                 ; 启动一个真实的普通窗口
res := AHK_WM_Send("WINDOW:desktop=2,pid=" pid ",timeout=5000")
MsgBox("已发送 WINDOW 指令`n"
     . "目标: 桌面 2    进程 PID: " pid "`n"
     . "返回值: " res "`n`n"
     . "1  = 已执行或已进入等待捕获队列`n"
     . "0  = 参数/执行失败`n"
     . "-1 = 未找到正在运行的 wm.ahk`n`n"
     . "请切换到桌面 2 查看记事本窗口。", "Window Example 1", "Iconi")
ExitApp

; ------------------------------------------------------------------------------
; AHK_WM_Send(payload) —— 通用辅助函数，可直接复制到你的脚本中使用
; ------------------------------------------------------------------------------
; 【作用】
;   向正在运行的 wm.ahk 发送一条 WM_COPYDATA 消息，并返回接口的 LRESULT。
;
; 【参数】
;   payload — 发送给 wm.ahk 的 UTF-16 文本，如 "WINDOW:desktop=2,pid=1234"
;             完整命令格式见各示例头部说明，或 docs/config-reference-zh.md
;             的「外部接口（WM_COPYDATA）」一节。
;
; 【返回值】
;   WINDOW: / POS:       1 = 已执行或已进入等待捕获队列；0 = 失败/格式错误；-1 = 未找到 wm.ahk
;   QUERY:DESKTOP        桌面编号 1-9（0 = 未知）
;
; 【实现细节】
;   1. DetectHiddenWindows(true) 后按 "wm.ahk ahk_class AutoHotkey" 找到隐藏主窗口
;      （这是脚本主窗口，不是状态栏等可见 GUI）。
;   2. WM_COPYDATA 需要一个 COPYDATASTRUCT：
;        offset 0                 dwData（固定 0）
;        offset A_PtrSize         cbData（UTF-16 字节数，含结尾 0）
;        offset A_PtrSize * 2     lpData（字符串缓冲指针）
;   3. wParam 传本脚本窗口句柄 A_ScriptHwnd：接口在匹配新窗口时会跳过调用者
;      自己的窗口，避免把自己的脚本窗口当成目标。
;   4. 用 SendMessageTimeoutW（超时 3000ms）避免对方卡住时拖死调用脚本；
;      SMTO_ABORTIFHUNG = 0x2，第 7 个参数取回 LRESULT。
;   5. 注意：WINDOW 是异步接口，它不会等待窗口创建完成；它只返回“已受理”。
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

; 查询某个窗口所在的虚拟桌面：返回 1-9，0 = 未知
AHK_WM_QueryDesktop(hwnd) {
    return AHK_WM_Send("QUERY:DESKTOP:hwnd=" Format("0x{:X}", hwnd))
}

; 按进程 PID 找到它的顶层窗口（用于 POS: 改写刚打开的窗口）
AHK_WM_HwndOfPid(pid) {
    for h in WinGetList("ahk_pid " pid) {
        try {
            if (WinGetTitle(h) != "")
                return h
        }
    }
    return 0
}
