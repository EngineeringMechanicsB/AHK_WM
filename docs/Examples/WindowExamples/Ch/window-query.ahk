#Requires AutoHotkey v2.0
#SingleInstance Force
; ==============================================================================
; 窗口示例 4 — 组合：查询桌面 + 在当前/下一桌面打开并设置样式
; ==============================================================================
;
; 【功能说明】
;   把前面示例的能力串起来，做一个最贴近真实使用的流程：
;     1. 创建一个小面板窗口，用 QUERY:DESKTOP 查询它所在的虚拟桌面（n）
;     2. 在桌面 n 打开窗口 A：居中、置顶、85% 不透明、双色渐变圆角边框
;     3. 在桌面 n+1 打开窗口 B：右半边、纯色边框（若 n 已是 9 则跳过）
;
;   这个“先查桌面，再在固定桌面开窗口”的模式，正是 ap 等工具需要的：
;   脚本可能运行在任意桌面，但新建的监控窗口应该固定在某一个桌面。
;
; 【查询接口】
;   QUERY:DESKTOP[:参数]     返回窗口所在桌面号 1-9（0=未知）
;     不带参数：使用发送 WM_COPYDATA 的窗口（wParam）
;     hwnd=0x... ：查询指定窗口（最常用、最可靠）
;     pid=N      ：查询该进程第一个可见且有标题的顶层窗口
;   查询是同步的：SendMessage 的返回值就是桌面号，不会进入排队。
;   常显（AlwaysVisible）窗口返回当前桌面；普通窗口返回所属桌面；
;   未记录但当前可见且未最小化的窗口按当前桌面处理。
;
; 【组合用到的其它参数】
;   WINDOW:desktop=N,pid=...,title=...  异步捕获新窗口并投递
;   pos=1/4,1/4,1/2,1/2                  居中
;   pos=1/2,0,1/2,1                      右半边
;   top=on / wop=85                       置顶 / 窗口不透明度 85%
;   border=on,bcolor=FF5555+FFAA00,...    外部边框（+ 连接多色渐变）
;   bmode, bthick, boffset, bradius, bopacity, brounded  边框细节
;
; 【工作流程】
;   1. 创建面板 Gui 并显示，得到它的 HWND
;   2. AHK_WM_QueryDesktop(panel.Hwnd) 发送 QUERY:DESKTOP:hwnd=0x...
;      → 返回当前桌面号 cur
;   3. 启动两个记事本 A/B，分别用 WINDOW 投递到 cur 和 cur+1
;      - 桌面 cur 是当前桌面：A 立即出现在屏幕中央
;      - 桌面 cur+1 是后台桌面：B 被隐藏，切过去时按右半边显示
;   4. 弹窗汇报查询到的桌面号与两次 WINDOW 返回值
;
; 【使用方法】
;   双击运行（面板会停留几秒）→ 关闭提示框 → 切到后一个桌面看 B。
;   关闭三个窗口（面板会自动关闭；两个记事本手动关闭）。
;
; 【常见问题】
;   - 查询返回 0：wm.ahk 未运行，或传入的 hwnd 不是顶层窗口
;   - 在 Python/PowerShell 中查询终端所在桌面：先拿 GetForegroundWindow
;     的句柄再发 QUERY:DESKTOP:hwnd=0x...（见 py-simple.py）
; ==============================================================================

; 小面板窗口：用来演示查询“自己所在桌面”
panel := Gui("+AlwaysOnTop -Resize", "QueryPanel")
panel.BackColor := "202830"
panel.SetFont("s12 cFFFFFF", "Segoe UI")
panel.AddText("x20 y20 w340 h70 Center", "QUERY:DESKTOP 面板")
panel.Show("w380 h110")

cur := AHK_WM_QueryDesktop(panel.Hwnd)
if (cur < 1) {
    MsgBox("查询桌面失败（返回 " cur "）`n请确认 wm.ahk 正在运行。",
         "Window Example 4", "Iconx")
    ExitApp
}
next := cur + 1

pidA := 0, pidB := 0
Run("notepad.exe", , , &pidA)
Run("notepad.exe", , , &pidB)

ra := AHK_WM_Send("WINDOW:desktop=" cur ",pid=" pidA ",timeout=5000"
    . ",top=on,wop=85,border=on,bcolor=FF5555+FFAA00,bmode=full"
    . ",bthick=35,boffset=12,bradius=16,bopacity=85,pos=1/4,1/4,1/2,1/2")

rb := 0
if (next <= 9)
    rb := AHK_WM_Send("WINDOW:desktop=" next ",pid=" pidB ",timeout=5000"
        . ",border=on,bcolor=00CCFF,bmode=full,bthick=25,boffset=8"
        . ",bradius=10,bopacity=90,pos=1/2,0,1/2,1")

MsgBox("查询到的当前桌面: " cur "`n"
     . "A -> 桌面 " cur " 居中（渐变圆角边框）ret=" ra "`n"
     . "B -> 桌面 " next " 右半边（纯色边框）    ret=" rb "`n`n"
     . "1=成功/已受理，0=失败，-1=未找到 wm.ahk",
     "Window Example 4", "Iconi")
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
