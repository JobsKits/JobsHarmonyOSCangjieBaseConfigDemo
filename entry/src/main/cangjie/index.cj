package ohos_app_cangjie_entry

import jobsadvancedmessages.{JobsMessageConfig, JobsMessageItem}
import jobsadvancedmessages.arkui.JobsAdvancedMessages
import jobsdemocore.{Countdown, TextSummary, summarizeText}
import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import std.collection.ArrayList
import std.time.MonoTime

private let homeRoute = "@home"
private let searchRoute = "@search"
private let settingsRoute = "@settings"
private let recentRoute = "@recent"
private let clockRoute = "@clock"
private let pinnedGroup = "@pinned"
private let countdownRoute = "JobsCountdownDemoVC"
private let messageRoute = "MessageListDemoVC"
private let inboxRoute = "@ordinaryMessages"
private let messageDetailRoute = "@messageDetail"
private let textRoute = "JobsTextDemoVC"
private let webSocketRoute = "JobsWebSocketDemoVC"
private let gridRoute = "JobsMediaGridDemo"
private let momentsRoute = "JobsMomentsGridDemo"

private func makeDemoMessages(): Array<JobsMessageItem> {
    let items = ArrayList<JobsMessageItem>()
    for (index in 1..21) {
        items.add(JobsMessageItem("${index}")
            .byTitle("消息 ${index}")
            .bySubtitle("这是第 ${index} 条消息预览内容（演示用）"))
    }
    return items.toArray()
}
private let homeThemeKey = "jobs.shell.theme"
private let homeClockKey = "jobs.shell.clock"
private let homeSplashKey = "jobs.shell.splash"
private let homeWrapKey = "jobs.shell.wrap"
private let homeCollapseKey = "jobs.shell.collapse"
private let homeResetScrollKey = "jobs.shell.resetScroll"
private let homeHistoryKey = "jobs.shell.history"
private let homeRecentKey = "jobs.shell.recent"
private let homePinnedKey = "jobs.shell.pinned"
private let searchFieldId = "jobs.shell.searchField"

// TextClock 只保留这些非整点偏移的分钟，其他小数会被截断。
private let clockOffsets: Array<Int64> = [
    -720, -660, -600, -570, -540, -480, -420, -360, -300, -240, -210, -180, -120, -60,
    0, 60, 120, 180, 210, 240, 270, 300, 330, 345, 360, 390, 420, 480, 540, 570, 600,
    630, 660, 720, 765, 780, 840
]

private func clockOffsetLabel(minutes: Int64): String {
    let sign = if (minutes < 0) { "−" } else { "+" }
    let absolute = if (minutes < 0) { -minutes } else { minutes }
    let hours = absolute / 60
    let prefix = if (hours < 10) { "0" } else { "" }
    let suffix = if (absolute % 60 == 0) { "00" } else { "${absolute % 60}" }
    return "UTC${sign}${prefix}${hours}:${suffix}"
}

private func hasValue(values: Array<String>, wanted: String): Bool {
    for (value in values) {
        if (value == wanted) {
            return true
        }
    }
    return false
}

private func withoutValue(values: Array<String>, removed: String): Array<String> {
    let result = ArrayList<String>()
    for (value in values) {
        if (value != removed) {
            result.add(value)
        }
    }
    return result.toArray()
}

private func prependValue(values: Array<String>, chosen: String, maximum: Int64): Array<String> {
    let result = ArrayList<String>()
    result.add(chosen)
    for (value in values) {
        if (result.size >= maximum) {
            break
        }
        if (chosen != value) {
            result.add(value)
        }
    }
    return result.toArray()
}

private func savedValues(key: String): Array<String> {
    let stored = AppStorage.get<String>(key) ?? ""
    return if (stored.isEmpty()) { [] } else { stored.split("\n") }
}

private func storeValues(key: String, values: Array<String>): Unit {
    var stored = ""
    for (value in values) {
        if (!stored.isEmpty()) {
            stored += "\n"
        }
        stored += value
    }
    AppStorage.set<String>(key, stored)
}

private func clampPosition(value: Float64, maximum: Float64): Float64 {
    if (value < 0.0 || maximum < 0.0) {
        return 0.0
    }
    return if (value > maximum) { maximum } else { value }
}

@Entry
@Component
class EntryView {
    @State var route: String = homeRoute
    @State var expandedGroups: Array<String> = []
    @State var menuVisible: Bool = false
    @State var drawerVisible: Bool = false
    @State var themeMode: Int64 = 0
    @State var showsClock: Bool = true
    @State var showsSplash: Bool = true
    @State var splashVisible: Bool = false
    @State var collapseOnReturn: Bool = true
    @State var resetScrollOnReturn: Bool = true
    @State var wrapRows: Bool = false
    @State var confirmClearHistory: Bool = false
    @State var history: Array<String> = []
    @State var pinned: Array<String> = []
    @State var recent: Array<String> = []
    @State var fusePressed: Bool = false
    @State var spinRunning: Bool = true
    @State var spinSeconds: Int64 = 0
    @State var spinAngle: Float32 = 0.0
    @State var contentWidth: Float64 = 0.0
    @State var contentHeight: Float64 = 0.0
    @State var clockX: Float64 = 15.0
    @State var clockY: Float64 = 62.0
    @StorageProp["colorMode"] let systemColorMode: ColorMode = ColorMode.Light
    var clockOriginX: Float64 = 0.0
    var clockOriginY: Float64 = 0.0
    var clockStart = MonoTime.now()
    var clockTracking = false
    var edgeOriginX: Float64 = -1.0
    var edgeOriginY: Float64 = 0.0
    var homeScrollY: Float64 = 0.0
    var fuseStart = MonoTime.now()
    var spinStarted = MonoTime.now()
    var spinAccumulated: Int64 = 0
    var spinActive = false
    var clockDragged = false
    let homeScroller = Scroller()
    let spinTimer = TextTimerController()
    let splashTimer = TextTimerController()
    @State var query: String = ""
    @State var textInput: String = ""
    @State var countdownRunning: Bool = false
    @State var countdownFinished: Bool = false

    @State var presentsAdvanced: Bool = false
    @State var messageTitle: String = ""
    @State var messageBody: String = ""

    let messages = makeDemoMessages()
    let catalog = DemoCatalog(demoGroups)
    let backStack = ArrayList<String>()
    let countdown = Countdown()
    let timerController = TextTimerController()
    let timeOrigin = MonoTime.now()

    protected override func aboutToAppear(): Unit {
        PersistentStorage.persistProp<Int64>(homeThemeKey, 0)
        PersistentStorage.persistProp<Bool>(homeClockKey, true)
        PersistentStorage.persistProp<Bool>(homeSplashKey, true)
        PersistentStorage.persistProp<Bool>(homeWrapKey, false)
        PersistentStorage.persistProp<Bool>(homeCollapseKey, true)
        PersistentStorage.persistProp<Bool>(homeResetScrollKey, true)
        PersistentStorage.persistProp<String>(homeHistoryKey, "")
        PersistentStorage.persistProp<String>(homeRecentKey, "")
        PersistentStorage.persistProp<String>(homePinnedKey, "")
        let theme = AppStorage.get<Int64>(homeThemeKey) ?? 0
        this.themeMode = if (theme >= 0 && theme < 3) { theme } else { 0 }
        this.showsClock = AppStorage.get<Bool>(homeClockKey) ?? true
        this.showsSplash = AppStorage.get<Bool>(homeSplashKey) ?? true
        this.splashVisible = this.showsSplash
        this.wrapRows = AppStorage.get<Bool>(homeWrapKey) ?? false
        this.collapseOnReturn = AppStorage.get<Bool>(homeCollapseKey) ?? true
        this.resetScrollOnReturn = AppStorage.get<Bool>(homeResetScrollKey) ?? true
        this.history = savedValues(homeHistoryKey)
        this.recent = savedValues(homeRecentKey)
        this.pinned = savedValues(homePinnedKey)
        if (demoGroups.size > 0) {
            this.expandedGroups = [demoGroups[0].id]
        }
    }

    func savePreferences(): Unit {
        AppStorage.set<Int64>(homeThemeKey, this.themeMode)
        AppStorage.set<Bool>(homeClockKey, this.showsClock)
        AppStorage.set<Bool>(homeSplashKey, this.showsSplash)
        AppStorage.set<Bool>(homeWrapKey, this.wrapRows)
        AppStorage.set<Bool>(homeCollapseKey, this.collapseOnReturn)
        AppStorage.set<Bool>(homeResetScrollKey, this.resetScrollOnReturn)
        storeValues(homeHistoryKey, this.history)
        storeValues(homeRecentKey, this.recent)
        storeValues(homePinnedKey, this.pinned)
    }

    protected override func onPageHide(): Unit {
        if (this.route == countdownRoute) {
            this.pauseCountdown()
        }
        if (this.route == homeRoute) {
            this.pauseSpin()
        }
    }

    protected override func onPageShow(): Unit {
        if (this.route == homeRoute && this.spinRunning) {
            this.resumeSpin()
        }
    }

    protected override func onBackPress(): Bool {
        if (this.splashVisible) {
            this.splashVisible = false
            return true
        }
        if (this.confirmClearHistory) {
            this.confirmClearHistory = false
            return true
        }
        if (this.drawerVisible || this.menuVisible) {
            this.drawerVisible = false
            this.menuVisible = false
            return true
        }
        if (this.presentsAdvanced) {
            this.presentsAdvanced = false
            return true
        }
        if (this.backStack.size == 0) {
            return false
        }
        this.goBack()
        return true
    }

    func heading(): String {
        if (this.route == homeRoute) {
            return "功能实验室"
        }
        if (this.route == searchRoute) {
            return "搜索"
        }
        if (this.route == settingsRoute) { return "设置" }
        if (this.route == recentRoute) { return "最近使用" }
        if (this.route == clockRoute) { return "世界时钟" }
        if (this.route == inboxRoute) { return "一般站内信消息" }
        if (this.route == messageDetailRoute) { return this.messageTitle }
        return this.catalog.item(this.route).title
    }

    func toggleGroup(id: String): Unit {
        let expanded = ArrayList<String>()
        for (group in this.expandedGroups) {
            if (group != id) {
                expanded.add(group)
            }
        }
        if (expanded.size == this.expandedGroups.size) {
            expanded.add(id)
        }
        this.expandedGroups = expanded.toArray()
    }

    func isExpanded(id: String): Bool {
        for (group in this.expandedGroups) {
            if (group == id) {
                return true
            }
        }
        return false
    }

    func leaveRoute(): Unit {
        if (this.route == countdownRoute) {
            this.resetCountdown()
        } else if (this.route == textRoute) {
            this.textInput = ""
        }
    }

    func openRoute(id: String): Unit {
        if (this.route == homeRoute) {
            if (let Some(offset) <- this.homeScroller.currentOffset()) {
                this.homeScrollY = offset.yOffset
            }
            this.pauseSpin()
        }
        this.menuVisible = false
        this.drawerVisible = false
        this.leaveRoute()
        this.backStack.add(this.route)
        this.route = id
    }

    func goBack(): Unit {
        if (this.backStack.size == 0) {
            return
        }
        let returningFrom = this.route
        this.leaveRoute()
        this.route = this.backStack.remove(at: this.backStack.size - 1)
        if (this.route == homeRoute && returningFrom != searchRoute && returningFrom != settingsRoute &&
            returningFrom != recentRoute && returningFrom != clockRoute) {
            if (this.collapseOnReturn) {
                this.expandedGroups = []
            }
            if (this.resetScrollOnReturn) {
                this.homeScrollY = 0.0
            }
        }
        if (returningFrom == searchRoute) {
            this.query = ""
            this.confirmClearHistory = false
        }
    }

    func currentMillis(): Int64 {
        return (MonoTime.now() - this.timeOrigin).toMilliseconds()
    }

    func startCountdown(): Unit {
        let now = this.currentMillis()
        if (this.countdown.remainingSeconds(now) == 0) {
            this.resetCountdown()
        }
        this.countdown.start(now)
        this.countdownRunning = this.countdown.isRunning(now)
        this.timerController.start()
    }

    func pauseCountdown(): Unit {
        if (this.countdownRunning) {
            let now = this.currentMillis()
            this.countdown.pause(now)
            this.countdownFinished = this.countdown.remainingSeconds(now) == 0
            this.countdownRunning = false
            this.timerController.pause()
        }
    }

    func resetCountdown(): Unit {
        this.countdown.reset()
        this.countdownRunning = false
        this.countdownFinished = false
        this.timerController.pause()
        this.timerController.reset()
    }

    func countdownTick(): Unit {
        if (!this.countdownRunning) {
            return
        }
        if (!this.countdown.isRunning(this.currentMillis())) {
            this.countdownRunning = false
            this.countdownFinished = true
            this.timerController.pause()
        }
    }

    func isDark(): Bool {
        return this.themeMode == 2 || (this.themeMode == 0 && this.systemColorMode == ColorMode.Dark)
    }

    func palette(): ShellPalette {
        return if (this.isDark()) { darkPalette } else { lightPalette }
    }

    func pageColor(): UInt32 {
        return this.palette().page
    }

    func cardColor(): UInt32 {
        return this.palette().card
    }

    func foreground(): UInt32 {
        return this.palette().text
    }

    func muted(): UInt32 {
        return this.palette().muted
    }

    func separator(): UInt32 {
        return this.palette().separator
    }

    func themeName(): String {
        return ["跟随系统", "白天", "黑夜"][this.themeMode]
    }

    func toggleExpandedGroups(): Unit {
        if (this.expandedGroups.size > 0) {
            this.expandedGroups = []
        } else {
            let ids = ArrayList<String>()
            for (group in demoGroups) {
                ids.add(group.id)
            }
            if (this.pinned.size > 0) {
                ids.add(pinnedGroup)
            }
            this.expandedGroups = ids.toArray()
        }
        this.menuVisible = false
    }

    func showSearch(): Unit {
        this.query = ""
        this.menuVisible = false
        this.openRoute(searchRoute)
    }

    func submitSearch(): Unit {
        let term = this.query.trimAscii()
        if (!term.isEmpty()) {
            this.history = prependValue(this.history, term, 20)
            this.savePreferences()
        }
    }

    func removeSearch(term: String): Unit {
        this.history = withoutValue(this.history, term)
        this.savePreferences()
    }

    func togglePinned(id: String): Unit {
        this.pinned = if (hasValue(this.pinned, id)) {
            withoutValue(this.pinned, id)
        } else {
            prependValue(this.pinned, id, 168)
        }
        this.savePreferences()
    }

    func enterDemo(id: String): Unit {
        if (this.catalog.contains(id)) {
            if (this.route == searchRoute) {
                this.submitSearch()
            }
            this.recent = prependValue(this.recent, id, 20)
            this.savePreferences()
        }
        this.openRoute(id)
    }

    func showNotice(message: String): Unit {
        getUIContext().getPromptAction().showToast(ShowToastOptions(message: message, duration: 1600))
    }

    func resumeSpin(): Unit {
        if (this.spinActive) {
            return
        }
        this.spinActive = true
        this.spinStarted = MonoTime.now()
        this.spinTimer.start()
    }

    func pauseSpin(): Unit {
        if (this.spinActive) {
            this.spinAccumulated += (MonoTime.now() - this.spinStarted).toMilliseconds()
            this.spinActive = false
            this.spinTimer.pause()
        }
    }

    func toggleSpin(): Unit {
        if (this.spinRunning) {
            this.pauseSpin()
            this.spinRunning = false
            this.showNotice("已暂停旋转与计时")
        } else {
            this.spinRunning = true
            this.resumeSpin()
            this.showNotice("继续旋转与计时")
        }
    }

    func updateSpin(): Unit {
        if (this.spinActive) {
            let elapsed = this.spinAccumulated + (MonoTime.now() - this.spinStarted).toMilliseconds()
            this.spinSeconds = elapsed / 1000
            this.spinAngle = Float32(elapsed % 1200) * 0.3
        }
    }

    func handleFuseTouch(event: TouchEvent): Unit {
        match (event.eventType) {
            case TouchType.Down =>
                this.fuseStart = MonoTime.now()
                this.fusePressed = true
            case TouchType.Up =>
                this.fusePressed = false
                this.showNotice(if ((MonoTime.now() - this.fuseStart).toMilliseconds() >= 800) {
                    "已完成长按"
                } else {
                    "长按按钮可完成操作"
                })
            case TouchType.Cancel => this.fusePressed = false
            case _ => ()
        }
    }

    func handleHomeSwipe(event: TouchEvent): Unit {
        if (this.route != homeRoute || event.changedTouches.size != 1 || this.menuVisible || this.drawerVisible || this.splashVisible) {
            return
        }
        let point = event.changedTouches[0]
        match (event.eventType) {
            case TouchType.Down =>
                this.edgeOriginX = point.screenX
                this.edgeOriginY = point.screenY
            case TouchType.Up =>
                let deltaX = point.screenX - this.edgeOriginX
                let deltaY = point.screenY - this.edgeOriginY
                if (this.edgeOriginX >= 0.0 && this.edgeOriginX <= 28.0 && deltaX >= 60.0 && deltaY > -deltaX / 2.0 && deltaY < deltaX / 2.0) {
                    this.drawerVisible = true
                }
                this.edgeOriginX = -1.0
            case TouchType.Cancel => this.edgeOriginX = -1.0
            case _ => ()
        }
    }

    func handleClockDrag(event: TouchEvent): Unit {
        if (event.changedTouches.size != 1 || event.touches.size > 1 || event.eventType == TouchType.Cancel) {
            this.clockTracking = false
            this.clockDragged = true
            return
        }
        let finger = event.changedTouches[0]
        match (event.eventType) {
            case TouchType.Down =>
                this.clockStart = MonoTime.now()
                this.clockTracking = true
                this.clockOriginX = finger.screenX - this.clockX
                this.clockOriginY = finger.screenY - this.clockY
                this.clockDragged = false
            case TouchType.Move | TouchType.Up =>
                if (!this.clockTracking) { return }
                let x = finger.screenX - this.clockOriginX
                let y = finger.screenY - this.clockOriginY
                let deltaX = x - this.clockX
                let deltaY = y - this.clockY
                if (this.clockDragged || deltaX * deltaX + deltaY * deltaY > 36.0) {
                    this.clockDragged = true
                    this.clockX = clampPosition(x, this.contentWidth - 112.0)
                    this.clockY = clampPosition(y, this.contentHeight - 64.0)
                }
                if (event.eventType == TouchType.Up) {
                    this.clockTracking = false
                    if (this.clockDragged) {
                        let right = clampPosition(this.contentWidth - 112.0, this.contentWidth)
                        this.clockX = if (this.clockX < right / 2.0) { 0.0 } else { right }
                    } else if ((MonoTime.now() - this.clockStart).toMilliseconds() >= 450) {
                        this.showsClock = false
                        AppStorage.set<Bool>(homeClockKey, false)
                    }
                }
            case _ => ()
        }
    }

    @Builder
    func toolbarControl(label: String, symbol: String, action: () -> Unit) {
        Button(symbol)
            .fontSize(24)
            .fontColor(this.foreground())
            .width(52)
            .height(44)
            .backgroundColor(this.pageColor())
            .border(width: 1.vp, color: this.separator())
            .id(label)
            .onClick({ _ => action() })
    }

    @Builder
    func navigationBar() {
        if (this.route == searchRoute) {
            Row(space: 10) {
                TextInput(text: this.query, placeholder: "搜索 Demo")
                    .height(44)
                    .layoutWeight(1)
                    .fontColor(this.foreground())
                    .backgroundColor(this.cardColor())
                    .id(searchFieldId)
                    .defaultFocus(true)
                    .onAppear({ =>
                        let _ = FocusControl.requestFocus(searchFieldId)
                    })
                    .onChange({ value: String => this.query = value })
                    .onSubmit({ _ => this.submitSearch() })
                if (!this.query.isEmpty()) {
                    Button("清除")
                        .height(44)
                        .fontColor(accent)
                        .backgroundColor(this.pageColor())
                        .onClick({ _ => this.query = "" })
                }
                Button("取消")
                    .height(44)
                    .fontColor(accent)
                    .backgroundColor(this.pageColor())
                    .onClick({ _ => this.goBack() })
            }
            .width(100.percent)
            .padding(top: 4, right: 10, bottom: 4, left: 12)
        } else {
            Row(space: 8) {
                if (this.route == homeRoute) {
                    this.toolbarControl("打开侧滑菜单", "☷", { => this.drawerVisible = true })
                    Column(space: 1) {
                        Row(space: 4) {
                            Image(@rawfile("jobs_logo.png")).width(20).height(20).borderRadius(4)
                            Text("功能实验室").fontSize(17).fontWeight(FontWeight.Bold).fontColor(this.foreground())
                        }
                        Text("JobsHarmonyOSCangjieBaseConfigDemo")
                            .fontSize(10)
                            .fontColor(this.muted())
                            .maxLines(1)
                    }
                    .layoutWeight(1)
                    this.toolbarControl("打开功能菜单", "⊙", { => this.menuVisible = !this.menuVisible })
                } else {
                    Button("‹ 返回")
                        .width(72)
                        .height(44)
                        .fontSize(15)
                        .fontColor(this.foreground())
                        .backgroundColor(this.pageColor())
                        .onClick({ _ => this.goBack() })
                    Text(this.heading())
                        .layoutWeight(1)
                        .textAlign(TextAlign.Center)
                        .fontSize(17)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(this.foreground())
                        .maxLines(2)
                    Row() {}.width(72)
                }
            }
            .width(100.percent)
            .height(52)
            .padding(left: 12, right: 12)
            .backgroundColor(this.pageColor())
        }
    }

    @Builder
    func commandRow(symbol: String, title: String, action: () -> Unit) {
        Row(space: 10) {
            Text(symbol).width(24).fontSize(19).fontColor(accent)
            Text(title).fontSize(16).fontColor(this.foreground()).layoutWeight(1)
            Text("›").fontSize(21).fontColor(this.muted())
        }
        .width(100.percent)
        .height(48)
        .padding(left: 15, right: 15)
        .onClick({ _ => action() })
    }

    @Builder
    func functionMenu() {
        Stack(alignContent: Alignment.TopEnd) {
            Column() {}
                .width(100.percent)
                .height(100.percent)
                .onClick({ _ => this.menuVisible = false })
            Column() {
                this.commandRow("⌕", "搜索", { => this.showSearch() })
                this.commandRow("↕", if (this.expandedGroups.size > 0) { "全部收缩" } else { "全部展开" },
                    { => this.toggleExpandedGroups() })
                this.commandRow("⚙", "设置", { => this.openRoute(settingsRoute) })
            }
            .width(150)
            .margin(top: 52, right: 15)
            .backgroundColor(this.pageColor())
            .border(width: 1.vp, color: this.separator())
            .borderRadius(12)
            .shadow(radius: 10.0, color: 0x29000000, offsetY: 4.0)
        }
        .width(100.percent)
        .height(100.percent)
    }

    @Builder
    func drawer() {
        Stack(alignContent: Alignment.Start) {
            Column() {}
                .width(100.percent)
                .height(100.percent)
                .backgroundColor(0x66000000)
                .onClick({ _ => this.drawerVisible = false })
            Column() {
                Column(space: 7) {
                    Image(@rawfile("jobs_logo.png")).width(60).height(60).borderRadius(12)
                    Text("JobsHarmonyOSCangjieBaseConfigDemo")
                        .fontSize(15)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(this.foreground())
                    Text("功能实验室").fontSize(13).fontColor(this.muted())
                }
                .width(100.percent)
                .alignItems(HorizontalAlign.Start)
                .padding(20)
                Divider().color(this.separator())
                this.commandRow("◷", "最近使用", { => this.openRoute(recentRoute) })
                this.commandRow("⚙", "设置", { => this.openRoute(settingsRoute) })
                this.commandRow("ⓘ", "关于", { =>
                    this.drawerVisible = false
                    this.showNotice("JobsHarmonyOSCangjieBaseConfigDemo")
                })
            }
            .width(72.percent)
            .height(100.percent)
            .backgroundColor(this.pageColor())
        }
        .width(100.percent)
        .height(100.percent)
    }

    @Builder
    func floatingControls() {
        if (this.showsClock) {
            Column(space: 1) {
                Text("当前时间").fontSize(14).fontColor(Color.White)
                TextClock().format("HH:mm:ss").fontSize(18).fontWeight(FontWeight.Bold).fontColor(Color.White)
            }
            .width(112)
            .height(64)
            .justifyContent(FlexAlign.Center)
            .borderRadius(10)
            .backgroundColor(0x1565C0)
            .position(x: this.clockX.vp, y: this.clockY.vp)
            .id("当前时间")
            .onTouch({ event => this.handleClockDrag(event) })
            .onClick({ _ =>
                if (this.showsClock && !this.clockDragged) {
                    this.openRoute(clockRoute)
                }
            })
        }
        Stack(alignContent: Alignment.BottomStart) {
            Button(if (this.fusePressed) { "…" } else { "按" }, ButtonOptions(shape: ButtonType.Circle))
                .width(48).height(48)
                .margin(left: 15, bottom: 20)
                .backgroundColor(0xBD20D5)
                .fontColor(Color.White)
                .id("长按按钮")
                .onTouch({ event => this.handleFuseTouch(event) })
        }
        .width(63)
        .height(68)
        .position(x: 0.vp, y: clampPosition(this.contentHeight - 68.0, this.contentHeight).vp)
        Stack() {
            TextTimer(isCountDown: false, controller: this.spinTimer)
                .format("ss.SS")
                .width(1)
                .height(1)
                .opacity(0)
                .onTimer({ _, _ => this.updateSpin() })
                .onAppear({ =>
                    if (this.spinRunning) {
                        this.resumeSpin()
                        this.spinTimer.start()
                    }
                })
            Button(this.spinSeconds.toString(), ButtonOptions(shape: ButtonType.Circle))
                .width(48)
                .height(48)
                .backgroundColor(0xF38218)
                .fontColor(Color.White)
                .fontSize(24)
                .rotate(z: 1.0, angle: this.spinAngle)
                .id("旋转计时")
                .onClick({ _ => this.toggleSpin() })
        }
        .width(48)
        .height(48)
        .position(x: clampPosition(this.contentWidth - 63.0, this.contentWidth).vp,
            y: clampPosition(this.contentHeight - 68.0, this.contentHeight).vp)
    }

    @Builder
    func worldClockRow(minutes: Int64) {
        Column(space: 4) {
            Text(clockOffsetLabel(minutes)).fontSize(15).fontColor(this.muted())
            // TextClock 的时差以西区为正，展示的 UTC 东区偏移须反号。
            TextClock(timeZoneOffset: -Float32(minutes) / 60.0).format("yyyy-MM-dd HH:mm:ss")
                .fontSize(20).fontColor(this.foreground())
        }
        .width(100.percent).padding(14).backgroundColor(this.cardColor()).borderRadius(12)
    }

    @Builder
    func worldClockPage() {
        Column(space: 4) {
            Text("当前时间").fontSize(16).fontColor(this.muted())
            TextClock().format("yyyy-MM-dd HH:mm:ss").fontSize(22).fontWeight(FontWeight.Bold).fontColor(this.foreground())
        }
        .width(100.percent).padding(14).backgroundColor(this.cardColor()).borderRadius(12)
        ForEach(clockOffsets, itemGeneratorFunc: { minutes: Int64, _: Int64 =>
            this.worldClockRow(minutes)
        }, keyGeneratorFunc: { minutes: Int64, _: Int64 => clockOffsetLabel(minutes) })
    }

    @Builder
    func settingsRow(title: String, value: String, disclosure: Bool, action: () -> Unit) {
        Row(space: 5) {
            Text(title + "：" + value)
                .fontSize(16)
                .fontColor(this.foreground())
                .layoutWeight(1)
            if (disclosure) {
                Text("›").fontSize(22).fontColor(this.muted())
            }
        }
        .width(100.percent)
        .constraintSize(minHeight: 49.vp)
        .padding(left: 18, right: 18)
        .onClick({ _ => action() })
    }

    @Builder
    func settingsContent() {
        Column(space: 1) {
            this.settingsRow("下次开屏", if (this.showsSplash) { "开" } else { "关" }, true, { =>
                this.showsSplash = !this.showsSplash
                this.savePreferences()
            })
            Divider().color(this.separator())
            this.settingsRow("返回", if (this.resetScrollOnReturn) { "回顶部" } else { "保留位置" }, true, { =>
                this.resetScrollOnReturn = !this.resetScrollOnReturn
                this.savePreferences()
            })
            Divider().color(this.separator())
            this.settingsRow("悬浮时间", if (this.showsClock) { "开" } else { "关" }, true, { =>
                this.showsClock = !this.showsClock
                this.savePreferences()
            })
            Divider().color(this.separator())
            this.settingsRow("主题切换", this.themeName(), false, { =>
                this.themeMode = (this.themeMode + 1) % 3
                this.savePreferences()
            })
            Divider().color(this.separator())
            Row() {
                Text("返回首页时收缩分组").fontSize(16).fontColor(this.foreground()).layoutWeight(1)
                Toggle(ToggleType.Switch, isOn: this.collapseOnReturn)
                    .selectedColor(0x26BC56)
                    .onChange({ value =>
                        this.collapseOnReturn = value
                        this.savePreferences()
                    })
            }
            .width(100.percent).constraintSize(minHeight: 49.vp).padding(left: 18, right: 18)
        }
        .width(100.percent)
        .backgroundColor(this.pageColor())
        .borderRadius(23)
        .clip(true)
        Column() {
            this.settingsRow("列表主/副标题", if (this.wrapRows) { "多行显示" } else { "尾部截断" }, true, { =>
                this.wrapRows = !this.wrapRows
                this.savePreferences()
            })
        }
        .width(100.percent)
        .backgroundColor(this.pageColor())
        .borderRadius(23)
    }

    @Builder
    func splash() {
        Stack(alignContent: Alignment.TopEnd) {
            Image(@rawfile("jobs_splash.jpg"))
                .objectFit(ImageFit.Cover)
                .width(100.percent)
                .height(100.percent)
            TextTimer(isCountDown: true, count: 3000, controller: this.splashTimer)
                .format("ss")
                .width(1)
                .height(1)
                .opacity(0)
                .onTimer({ _, elapsed =>
                    if (elapsed >= 3000) {
                        this.splashVisible = false
                    }
                })
                .onAppear({ => this.splashTimer.start() })
            Button("跳过")
                .height(44)
                .backgroundColor(0x66000000)
                .fontColor(Color.White)
                .margin(top: 12, right: 15)
                .onClick({ _ => this.splashVisible = false })
        }
        .width(100.percent)
        .height(100.percent)
    }

    @Builder
    func itemRow(id: String, title: String, subtitle: String) {
        Row(space: 12) {
            Text(this.catalog.icon(id))
                .width(25)
                .textAlign(TextAlign.Center)
                .fontSize(20)
                .fontColor(accent)
            Column(space: 3) {
                Text(title)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(if (this.route == searchRoute && this.catalog.matches(title, this.query)) { accent } else { this.foreground() })
                    .maxLines(if (this.wrapRows) { 3 } else { 1 })
                    .textOverflow(TextOverflow.Ellipsis)
                if (!subtitle.isEmpty() && subtitle != title && subtitle != id) {
                    Text(subtitle)
                        .fontSize(12)
                        .fontColor(if (this.route == searchRoute && this.catalog.matches(subtitle, this.query)) { accent } else { this.muted() })
                        .maxLines(if (this.wrapRows) { 3 } else { 1 })
                        .textOverflow(TextOverflow.Ellipsis)
                }
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Text("›").fontSize(23).fontColor(this.muted())
        }
        .width(100.percent)
        .constraintSize(minHeight: 54.vp)
        .padding(top: 7, right: 18, bottom: 7, left: 16)
        .onClick({ _ => this.enterDemo(id) })
        .bindContextMenu(builder: { => this.catalogItemMenu(id) }, responseType: ResponseType.LongPress)
    }

    @Builder
    func catalogItemMenu(id: String) {
        Menu() {
            MenuItem(startIcon: None, endIcon: None, labelInfo: None,
                content: if (hasValue(this.pinned, id)) { "取消置顶" } else { "置顶" })
                .onClick({ _ => this.togglePinned(id) })
        }
    }

    @Builder
    func groupCard(number: Int64, id: String, title: String, entries: Array<DemoItem>, expanded: Bool, selectable: Bool) {
        Column() {
            Row(space: 9) {
                Text(number.toString())
                    .width(22)
                    .height(22)
                    .textAlign(TextAlign.Center)
                    .fontSize(13)
                    .fontColor(accent)
                    .border(width: 1.vp, color: accent)
                    .borderRadius(11)
                Column(space: 3) {
                    Text("${title}（${entries.size}）")
                        .fontSize(17)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(this.foreground())
                    Text("${entries.size} Demo · " + (if (expanded) { "已展开" } else { "点击展开" }))
                        .fontSize(13)
                        .fontColor(this.muted())
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                Text(if (expanded) { "⌄" } else { "›" }).fontSize(22).fontColor(this.muted())
            }
            .width(100.percent)
            .constraintSize(minHeight: 63.vp)
            .padding(top: 10, right: 18, bottom: 10, left: 16)
            .onClick({ _ =>
                if (selectable) {
                    this.toggleGroup(id)
                }
            })
            if (expanded) {
                ForEach(entries, itemGeneratorFunc: { item: DemoItem, _: Int64 =>
                    this.itemRow(item.id, item.title, item.subtitle)
                    Divider().color(this.separator()).margin(left: 55, right: 10)
                }, keyGeneratorFunc: { item: DemoItem, _: Int64 => item.id })
            }
        }
        .width(100.percent)
        .padding(bottom: if (expanded) { 8.vp } else { 0.vp })
        .backgroundColor(this.cardColor())
        .borderRadius(14)
        .clip(true)
    }

    func pinnedEntries(): Array<DemoItem> {
        let list = ArrayList<DemoItem>()
        for (id in this.pinned) {
            list.add(this.catalog.item(id))
        }
        return list.toArray()
    }

    @Builder
    func homeContent() {
        if (this.pinned.size > 0) {
            this.groupCard(1, pinnedGroup, "置顶 Demo", this.pinnedEntries(), this.isExpanded(pinnedGroup), true)
        }
        ForEach(demoGroups, itemGeneratorFunc: { group: DemoGroup, index: Int64 =>
            this.groupCard(index + (if (this.pinned.size > 0) { 2 } else { 1 }),
                group.id, group.title, group.entries, this.isExpanded(group.id), true)
        }, keyGeneratorFunc: { group: DemoGroup, _: Int64 => group.id })
    }

    @Builder
    func searchContent(groups: Array<DemoSearchGroup>) {
        if (this.query.trimAscii().isEmpty()) {
            if (this.history.size == 0) {
                this.emptyState("暂无搜索历史")
            } else {
                Row() {
                    Text("搜索历史").fontSize(17).fontWeight(FontWeight.Bold).fontColor(this.foreground()).layoutWeight(1)
                    Button("清空")
                        .height(44)
                        .fontColor(accent)
                        .backgroundColor(this.pageColor())
                        .onClick({ _ => this.confirmClearHistory = true })
                }
                .width(100.percent)
                ForEach(this.history, itemGeneratorFunc: { term: String, _: Int64 =>
                    Row(space: 10) {
                        Text("◷").fontSize(18).fontColor(this.muted())
                        Text(term).fontSize(16).fontColor(this.foreground()).layoutWeight(1)
                            .onClick({ _ => this.query = term })
                        Button("删除").height(44).fontColor(0xA92432).backgroundColor(this.cardColor())
                            .onClick({ _ => this.removeSearch(term) })
                    }
                    .width(100.percent)
                    .padding(left: 15, right: 7)
                    .backgroundColor(this.cardColor())
                    .borderRadius(10)
                }, keyGeneratorFunc: { term: String, _: Int64 => term })
            }
        } else if (groups.size == 0) {
            this.emptyState("没有匹配的 Demo")
        } else {
            ForEach(groups, itemGeneratorFunc: { result: DemoSearchGroup, _: Int64 =>
                this.groupCard(result.number, result.group.id, result.group.title, result.entries, true, false)
            }, keyGeneratorFunc: { result: DemoSearchGroup, _: Int64 => result.group.id })
        }
    }

    @Builder
    func emptyState(title: String) {
        Column(space: 10) {
            Text("⌕").fontSize(34).fontColor(this.muted())
            Text(title).fontSize(15).fontColor(this.muted())
        }
        .width(100.percent)
        .padding(top: 64, bottom: 24)
    }

    @Builder
    func recentContent() {
        if (this.recent.size == 0) {
            this.emptyState("暂无最近使用")
        } else {
            Column() {
                ForEach(this.recent, itemGeneratorFunc: { id: String, _: Int64 =>
                    this.itemRow(id, this.catalog.item(id).title, this.catalog.item(id).subtitle)
                    Divider().color(this.separator()).margin(left: 55, right: 10)
                }, keyGeneratorFunc: { id: String, _: Int64 => id })
            }
            .backgroundColor(this.cardColor())
            .borderRadius(14)
            .clip(true)
        }
    }

    @Builder
    func clearHistoryDialog() {
        Stack(alignContent: Alignment.Center) {
            Column() {}
                .width(100.percent)
                .height(100.percent)
                .backgroundColor(0x66000000)
                .onClick({ _ => this.confirmClearHistory = false })
            Column(space: 12) {
                Text("清空搜索历史？")
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.foreground())
                Row(space: 8) {
                    Button("清空").layoutWeight(1).height(44).backgroundColor(0xB82432).fontColor(Color.White)
                        .onClick({ _ =>
                            this.history = []
                            this.confirmClearHistory = false
                            this.savePreferences()
                        })
                    Button("取消").layoutWeight(1).height(44).backgroundColor(this.cardColor()).fontColor(this.foreground())
                        .onClick({ _ => this.confirmClearHistory = false })
                }
                .width(100.percent)
            }
            .width(78.percent)
            .padding(18)
            .backgroundColor(this.pageColor())
            .borderRadius(16)
        }
        .width(100.percent)
        .height(100.percent)
    }

    @Builder
    func countdownContent() {
        Column(space: 14) {
            TextTimer(isCountDown: true, count: 7000, controller: this.timerController)
                .format("ss")
                .fontSize(42)
                .fontWeight(FontWeight.Bold)
                .fontColor(accent)
                .onTimer({ _: Int64, _: Int64 => this.countdownTick() })
            Text(if (this.countdownFinished) { "倒计时结束" } else { "7 秒验证码倒计时" })
                .fontSize(14)
                .fontColor(this.muted())
            Row(space: 10) {
                if (this.countdownRunning) {
                    Button("暂停").onClick({ _ => this.pauseCountdown() })
                } else {
                    Button("开始倒计时").onClick({ _ => this.startCountdown() })
                }
                Button("重置").onClick({ _ => this.resetCountdown() })
            }
        }
        .width(100.percent)
        .padding(16)
        .backgroundColor(this.cardColor())
        .borderRadius(12)
    }

    @Builder
    func textContent(summary: TextSummary) {
        Column(space: 10) {
            Text("纯文本统计").fontSize(18).fontWeight(FontWeight.Medium).fontColor(this.foreground())
            TextArea(text: this.textInput, placeholder: "输入或粘贴多行文本")
                .width(100.percent)
                .height(110)
                .fontColor(this.foreground())
                .backgroundColor(this.cardColor())
                .onChange({ value: String => this.textInput = value })
            Text("字符 ${summary.characterCount} · 词 ${summary.wordCount} · 行 ${summary.lineCount}")
                .fontSize(14)
                .fontColor(this.muted())
            Button("清空").onClick({ _ => this.textInput = "" })
        }
        .alignItems(HorizontalAlign.Start)
        .width(100.percent)
        .padding(16)
        .backgroundColor(this.cardColor())
        .borderRadius(12)
    }

    @Builder
    func advancedSheet(): Unit {
        JobsAdvancedMessages(config: JobsMessageConfig().byItems(this.messages))
    }

    @Builder
    func messageMenu(): Unit {
        Column() {
            this.commandRow("✉", "一般站内信消息", { => this.openRoute(inboxRoute) })
        }
        .width(100.percent)
        .backgroundColor(this.cardColor())
        .borderRadius(12)
        Row(space: 10) {
            Text("进阶系统消息页面").fontSize(16).fontWeight(FontWeight.Medium).fontColor(this.foreground()).layoutWeight(1)
            Text("›").fontSize(24).fontColor(accent)
        }
            .width(100.percent)
            .padding(14)
            .backgroundColor(this.cardColor())
            .borderRadius(12)
            .onClick({ _ => this.presentsAdvanced = true })
            .bindSheet(this.presentsAdvanced, this.advancedSheet,
                options: SheetOptions(height: SheetSize.Large, showClose: true,
                    onDisappear: { => this.presentsAdvanced = false }))
    }

    @Builder
    func inbox(): Unit {
        ForEach(this.messages, itemGeneratorFunc: { item: JobsMessageItem, _: Int64 =>
            Column(space: 4) {
                Text(item.title).fontSize(17).fontWeight(FontWeight.Medium).fontColor(this.foreground())
                Text(item.subtitle).fontSize(13).fontColor(this.muted())
            }
            .alignItems(HorizontalAlign.Start)
            .width(100.percent)
            .padding(10)
            .backgroundColor(this.cardColor())
            .borderRadius(10)
            .onClick({ _ =>
                this.messageTitle = item.title
                this.messageBody = item.subtitle
                this.openRoute(messageDetailRoute)
            })
        }, keyGeneratorFunc: { item: JobsMessageItem, _: Int64 => item.id })
    }

    @Builder
    func detailContent(item: DemoItem) {
        if (!item.subtitle.isEmpty()) {
            Text(item.subtitle)
                .fontSize(13)
                .fontColor(this.muted())
                .width(100.percent)
                .padding(14)
                .backgroundColor(this.cardColor())
                .borderRadius(12)
        }
        if (item.id == "JobsMobileDBDemo") {
            JobsMobileDatabaseLab(foreground: this.foreground(), secondary: this.muted(), surface: this.cardColor())
        } else if (item.id == countdownRoute) {
            this.countdownContent()
        } else if (item.id == textRoute) {
            this.textContent(summarizeText(this.textInput))
        } else if (item.children.size > 0) {
            ForEach(item.children, itemGeneratorFunc: { child: DemoItem, _: Int64 =>
                this.itemRow(child.id, child.title, child.subtitle)
            }, keyGeneratorFunc: { child: DemoItem, _: Int64 => child.id })
        } else {
            Text("此 Demo 的仓颉交互待移植")
                .fontSize(14)
                .fontColor(this.muted())
                .width(100.percent)
                .padding(14)
        }
    }

    @Builder
    func routeContent() {
        if (this.route == homeRoute) {
            this.homeContent()
        } else if (this.route == searchRoute) {
            this.searchContent(this.catalog.search(this.query))
        } else if (this.route == settingsRoute) {
            this.settingsContent()
        } else if (this.route == recentRoute) {
            this.recentContent()
        } else if (this.route == clockRoute) {
            this.worldClockPage()
        } else if (this.route == messageRoute) {
            this.messageMenu()
        } else if (this.route == inboxRoute) {
            this.inbox()
        } else if (this.route == messageDetailRoute) {
            Text(this.messageBody).fontSize(16).fontColor(this.foreground()).padding(14)
        } else {
            this.detailContent(this.catalog.item(this.route))
        }
    }

    func build() {
        Stack(alignContent: Alignment.TopStart) {
            if (this.route == gridRoute || this.route == momentsRoute) {
                JobsGridLab(moments: this.route == momentsRoute, background: this.pageColor(),
                    surface: this.cardColor(), foreground: this.foreground(), secondary: this.muted(),
                    onBack: { => this.goBack() })
            } else {
                this.laboratoryPage()
            }
            if (this.route == homeRoute) {
                this.floatingControls()
                if (this.menuVisible) {
                    this.functionMenu()
                }
                if (this.drawerVisible) {
                    this.drawer()
                }
            }
            if (this.route == searchRoute && this.confirmClearHistory) {
                this.clearHistoryDialog()
            }
            if (this.splashVisible) {
                this.splash()
            }
        }
        .width(100.percent)
        .height(100.percent)
        .onAreaChange({ _, area =>
            this.contentWidth = area.width.value
            this.contentHeight = area.height.value
            if (this.contentWidth >= 112.0 && this.contentHeight >= 64.0) {
                this.clockX = clampPosition(this.clockX, this.contentWidth - 112.0)
                this.clockY = clampPosition(this.clockY, this.contentHeight - 64.0)
            }
        })
    }

    @Builder
    func laboratoryPage() {
        Column() {
            this.navigationBar()
            if (this.route == webSocketRoute) {
                Column() {
                    LanChatPage()
                }
                .width(100.percent)
                .layoutWeight(1)
            } else if (this.route == homeRoute) {
                Scroll(this.homeScroller) {
                    Column(space: 15) {
                        this.homeContent()
                    }
                    .width(100.percent)
                    .padding(top: 9, right: 25, bottom: 88, left: 25)
                }
                .width(100.percent)
                .layoutWeight(1)
                .onAppear({ => this.homeScroller.scrollTo(xOffset: 0.vp, yOffset: this.homeScrollY.vp) })
            } else {
                Scroll() {
                    Column(space: if (this.route == inboxRoute) { 6.vp } else { 15.vp }) {
                        this.routeContent()
                    }
                    .width(100.percent)
                    .alignItems(HorizontalAlign.Start)
                    .padding(15)
                }
                .width(100.percent)
                .layoutWeight(1)
            }
        }
        .width(100.percent)
        .height(100.percent)
        .backgroundColor(if (this.route == settingsRoute) { this.cardColor() } else { this.pageColor() })
        .onTouch({ event => this.handleHomeSwipe(event) })
    }
}
