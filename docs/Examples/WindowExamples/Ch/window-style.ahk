#Requires AutoHotkey v2.0
#SingleInstance Force
; ==============================================================================
; 窗口示例 3 — 外观：置顶 / 窗口透明度 / 自定义边框 / POS 改写
; ==============================================================================
;
; 【功能说明】
;   三个记事本窗口都开在当前桌面，分别展示外观参数的不同组合：
;     A: 置顶 + 窗口不透明度 85% + 纯色圆角整框
;     B: 普通层级 + 不透明度 70% + 三色渐变圆角整框
;     C: 置顶 + 顶条式边框（bmode=top，只有顶部一条粗线）
;   等待 2.5 秒后，用 POS: 改写它们：
;     A: 换成双色渐变、更粗的圆角边框，并取消置顶
;     B: 关闭边框、取消窗口透明度
;
; 【外观参数总表（WINDOW: 与 POS: 通用，全部可选）】
;   top=on|off                 置顶（AlwaysOnTop）。on=窗口永远在最前；
;                              off=恢复普通层级。不影响 AlwaysVisible/PinBorder。
;   wop=10..100 | wop=off      窗口不透明度百分比（100=完全不透明，越小越透明）；
;                              wop=off 取消透明度恢复不透明。
;   border=on|off              是否绘制外部自定义边框；省略时只要给了任意 b*
;                              参数也会自动开启。
;   bcolor=RRGGBB[+RRGGBB...]  边框颜色；单个颜色=纯色，用 + 连接多个颜色=渐变。
;                              例：FF5555+FFAA00+66CCFF。也可以用 # 前缀。
;   bmode=full|top             整框（四边一圈）/ 顶条（只画顶部一条）。
;   bthick=0..100              粗细：与 [Border] Thickness 相同的 0-100 刻度，
;                              内部换算为 0-20px（例：40 ≈ 8px）。
;   boffset=0..100             间距：边框相对窗口向外扩多少，同 [Border] Offset
;                              刻度（例：15 ≈ 3px）。正值=与窗口之间有留白。
;   boffsettop=0..100          顶边额外外扩，同 [Border] OffsetTop 刻度。
;   bopacity=0..100            边框自身不透明度百分比。
;   brounded=on|off            圆角开关（同 RoundedCorners）。
;   bradius=N                  圆角半径 px（同 Radius）；brounded=off 时无效。
;
;   短别名（等价）：
;     bc=bcolor  bm=bmode  bt=bthick  bo=boffset  bot=boffsettop
;     bop=bopacity  br=brounded  brad=bradius
;
;   省略的参数回退到 wm_config.ini 的 [Border] / [Theme] 当前值；
;   默认边框颜色取 BorderDrag（主题里的聚焦色）。
;   外部边框走统一边框引擎：紧跟窗口正上方、被上方窗口矩形裁剪，
;   不写入 AlwaysVisible/PinBorder，也不影响 Alt+T 的置顶状态。
;
; 【为什么用 POS 改写】
;   界面（颜色/粗细/圆角）可能在运行中变化；POS: 对已存在的窗口重新计算
;   新参数并重建边框，不影响窗口的位置和内容。本例用它演示“动态改外观”。
;
; 【使用方法】
;   双击运行（确保当前桌面可见）→ 看三个窗口的边框和透明度 →
;   2.5 秒后弹窗汇报结果，同时 A/B 的外观发生变化。
;   关闭三个记事本即可结束。
; ==============================================================================

pidA := 0, pidB := 0, pidC := 0
Run("notepad.exe", , , &pidA)
Run("notepad.exe", , , &pidB)
Run("notepad.exe", , , &pidC)

; ---- A：置顶 + 85% 不透明 + 纯色圆角整框（左半边）----
ra := AHK_WM_Send("WINDOW:pid=" pidA ",timeout=5000"
    . ",top=on,wop=85,border=on,bcolor=FF5555,bmode=full"
    . ",bthick=30,boffset=10,boffsettop=5,bradius=12,brounded=on,bopacity=90"
    . ",pos=0,1/4,1/2,1/2")

; ---- B：三色渐变圆角整框 + 70% 不透明（右半边）----
rb := AHK_WM_Send("WINDOW:pid=" pidB ",timeout=5000"
    . ",top=off,wop=70,border=on,bcolor=FF5555+FFAA00+66CCFF,bmode=full"
    . ",bthick=40,boffset=15,bradius=18,brounded=on,bopacity=75"
    . ",pos=1/2,1/4,1/2,1/2")

; ---- C：置顶 + 顶条边框（上方居中一条）----
rc := AHK_WM_Send("WINDOW:pid=" pidC ",timeout=5000"
    . ",top=on,wop=100,border=on,bcolor=00FF99,bmode=top,bthick=60,bopacity=100"
    . ",pos=1/4,0,1/2,1/8")

Sleep(2500)
; 用 POS: 改写已存在窗口
hA := AHK_WM_HwndOfPid(pidA)
hB := AHK_WM_HwndOfPid(pidB)
p1 := 0, p2 := 0
if hA
    p1 := AHK_WM_Send("POS:hwnd=" Format("0x{:X}", hA)
        . ",bcolor=00FF88+0099FF,bthick=50,bradius=24,bopacity=100,top=off")
if hB
    p2 := AHK_WM_Send("POS:hwnd=" Format("0x{:X}", hB) ",border=off,wop=off")

MsgBox("WINDOW 返回: A=" ra "  B=" rb "  C=" rc "`n"
     . "POS 返回:   改 A=" p1 "   关 B=" p2,
     "Window Example 3", "Iconi")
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
