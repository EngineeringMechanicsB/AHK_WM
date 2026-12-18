#Requires AutoHotkey v2.0
#SingleInstance Force
; ==============================================================================
; 窗口示例 2 — 定位：分数坐标 / 显示器 / 自动平铺 / POS 改写
; ==============================================================================
;
; 【功能说明】
;   在示例 1 的基础上加入定位参数，依次打开三个记事本窗口：
;     A: 桌面 2，居中            pos=1/4,1/4,1/2,1/2
;     B: 桌面 3，屏幕右半边      pos=1/2,0,1/2,1
;     C: 桌面 4，不传 pos，tile=on（切到桌面 4 时自动平铺）
;   再通过 POS: 指令把已经存在的 A 窗口改成左半边，演示“改写已有窗口”。
;
; 【定位参数（与配置文件写法对齐）】
;   pos=x,y,w,h   四个分数，相对目标显示器的工作区（已扣除状态栏）
;       x=0,y=0   左上角；w=1,h=1 占满整个工作区（等价 Rules 的 X=1,Y=1）
;       1/2 = 一半；也支持小数 0.5 或百分比 50%
;       实际像素 = 工作区左上角 + 分数 × 工作区宽高
;   x= / y= / w= / h=  也可以拆开单独传，缺省值分别为 0,0,1,1
;                  （例如只传 w=1/2,h=1 就是占满高度、靠左半宽）
;   mon=N         定位/平铺参照的显示器编号（1 开始）；也支持
;                 mon=cursor（光标所在屏） / mon=primary（主屏）
;                 省略时：如果窗口已经存在，用窗口当前所在显示器；
;                 否则用主屏。多屏用户建议显式写 mon。
;   tile=on       定位后对 mon 执行“智能平铺”（与 Alt+D 相同算法，
;                 使用 [Tiling] Gap 与 Rules）。如果目标桌面不是当前桌面，
;                 会记录为该桌面的待平铺任务，切过去时立刻执行；
;                 如果目标桌面处于 WTM/卷轴模式，则由 WTM 自动布局接管，
;                 pos 和 tile 都不再单独生效。
;
; 【POS: 指令】
;   POS:<键=值,...>   修改已经存在的窗口，键与 WINDOW: 完全相同。
;     最常用的是 hwnd=0x... 指定要改的窗口；也可以带 desktop= 把窗口
;     移到另一个桌面。本例在 A 被投递到桌面 2 后，用它的句柄把它改成
;     左半边布局，证明“先开窗再改位置”也可行。
;     注意：对后台桌面（已隐藏/最小化）的窗口做 POS 定位时，接口会先恢复
;     窗口再移动；如果不想让后台窗口提前显示，建议在 WINDOW: 阶段直接传 pos。
;
; 【工作流程】
;   1. 启动 A/B/C 三个记事本进程，各自得到 PID
;   2. 三次 AHK_WM_Send("WINDOW:...") 分别投递：
;      - A 到桌面 2 居中
;      - B 到桌面 3 右半边
;      - C 到桌面 4 并请求自动平铺（后台桌面，延迟到切换时执行）
;   3. 通过 AHK_WM_HwndOfPid 找到 A 的窗口句柄，发送 POS:hwnd=... 改成左半边
;   4. 弹窗显示每次调用的返回值
;
; 【使用方法】
;   双击运行 → 关闭提示框 → 依次切到桌面 2 / 3 / 4 查看效果。
;
; 【预期结果】
;   桌面 2: 记事本 A 位于左半边（经 POS 改写后的位置）
;   桌面 3: 记事本 B 紧贴屏幕右半边，高度占满工作区
;   桌面 4: 记事本 C 与桌面上其它窗口一起被智能平铺
;
; 【常见问题】
;   - 分数写成两个数之间没有逗号，或用了中文逗号：键值分隔符必须是英文逗号
;   - pos 值里本身有逗号：请把 pos 放在指令最后，接口会把后面的值都并入 pos
;   - 找不到 A 的句柄：记事本启动较慢时把 Sleep 调大；辅助函数遍历 ahk_pid
;     窗口包括最小化的窗口
; ==============================================================================

pidA := 0, pidB := 0, pidC := 0
Run("notepad.exe", , , &pidA)
Run("notepad.exe", , , &pidB)
Run("notepad.exe", , , &pidC)

; A：桌面 2，居中（宽高都占一半）
ra := AHK_WM_Send("WINDOW:desktop=2,pid=" pidA ",timeout=5000"
                . ",pos=1/4,1/4,1/2,1/2")
; B：桌面 3，右半边（x 从 1/2 开始，宽 1/2，高占满）
rb := AHK_WM_Send("WINDOW:desktop=3,pid=" pidB ",timeout=5000"
                . ",pos=1/2,0,1/2,1")
; C：桌面 4，不给位置，只要求自动平铺（目标桌面是后台，切过去时再排）
rc := AHK_WM_Send("WINDOW:desktop=4,pid=" pidC ",timeout=5000,tile=on")

; 等 A 被捕获后，用 POS: 把 A 改成左半边（演示改写已有窗口）
Sleep(800)
hA := AHK_WM_HwndOfPid(pidA)
rp := 0
if hA
    rp := AHK_WM_Send("POS:hwnd=" Format("0x{:X}", hA)
                    . ",desktop=2,pos=0,0,1/2,1")

MsgBox("WINDOW 返回:  A=" ra "  B=" rb "  C=" rc "`n"
     . "POS 返回:   " rp "（A 句柄 " (hA ? Format("0x{:X}", hA) : "未找到") "）`n`n"
     . "1=成功/已受理，0=失败，-1=未找到 wm.ahk`n"
     . "请依次切到桌面 2 / 3 / 4 查看。", "Window Example 2", "Iconi")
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
