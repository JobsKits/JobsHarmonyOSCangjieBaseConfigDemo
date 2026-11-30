package ohos_app_cangjie_entry

import jobsadvancedmessages.{JobsMessageConfig, JobsMessageItem}
import jobsadvancedmessages.arkui.JobsAdvancedMessages
import jobsdemocore.{CatalogEntry, Countdown, TextSummary, summarizeText}
import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import std.collection.ArrayList
import std.time.MonoTime

private let homeRoute = "@home"
private let searchRoute = "@search"
private let countdownRoute = "JobsCountdownDemoVC"
private let messageRoute = "MessageListDemoVC"
private let inboxRoute = "@ordinaryMessages"
private let messageDetailRoute = "@messageDetail"
private let textRoute = "JobsTextDemoVC"

private func makeDemoMessages(): Array<JobsMessageItem> {
    let items = ArrayList<JobsMessageItem>()
    for (index in 1..21) {
        items.add(JobsMessageItem("${index}")
            .byTitle("消息 ${index}")
            .bySubtitle("这是第 ${index} 条消息预览内容（演示用）"))
    }
    return items.toArray()
}
private let background: UInt32 = 0xF4F5F9
private let surface: UInt32 = 0xFFFFFF
private let primaryText: UInt32 = 0x151518
private let secondaryText: UInt32 = 0x5D6068
private let accent: UInt32 = 0x0069D9

@Entry
@Component
class EntryView {
    @State var route: String = homeRoute
    @State var expandedGroups: Array<String> = []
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
        if (demoGroups.size > 0) {
            this.expandedGroups = [demoGroups[0].id]
        }
    }

    protected override func onPageHide(): Unit {
        if (this.route == countdownRoute) {
            this.pauseCountdown()
        }
    }

    protected override func onBackPress(): Bool {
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
        this.leaveRoute()
        this.backStack.add(this.route)
        this.route = id
    }

    func goBack(): Unit {
        if (this.backStack.size == 0) {
            return
        }
        this.leaveRoute()
        this.route = this.backStack.remove(at: this.backStack.size - 1)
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

    @Builder
    func itemRow(id: String, title: String, subtitle: String) {
        Row(space: 10) {
            Column(space: 3) {
                Text(title).fontSize(16).fontWeight(FontWeight.Medium).fontColor(primaryText)
                if (!subtitle.isEmpty() && subtitle != title) {
                    Text(subtitle).fontSize(12).fontColor(secondaryText)
                }
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Text("›").fontSize(24).fontColor(accent)
        }
        .width(100.percent)
        .padding(14)
        .backgroundColor(surface)
        .borderRadius(12)
        .onClick({ _ => this.openRoute(id) })
    }

    @Builder
    func homeContent() {
        ForEach(demoGroups, itemGeneratorFunc: { group: DemoGroup, _: Int64 =>
            Column(space: 6) {
                Button(if (this.isExpanded(group.id)) { "▾  ${group.title}" } else { "▸  ${group.title}" })
                    .width(100.percent)
                    .height(48)
                    .fontSize(16)
                    .fontColor(accent)
                    .backgroundColor(surface)
                    .borderRadius(12)
                    .onClick({ _ => this.toggleGroup(group.id) })
                if (this.isExpanded(group.id)) {
                    ForEach(group.entries, itemGeneratorFunc: { item: DemoItem, _: Int64 =>
                        this.itemRow(item.id, item.title, item.subtitle)
                    }, keyGeneratorFunc: { item: DemoItem, _: Int64 => item.id })
                }
            }
            .width(100.percent)
        }, keyGeneratorFunc: { group: DemoGroup, _: Int64 => group.id })
    }

    @Builder
    func searchContent(items: Array<CatalogEntry>) {
        if (this.query.trimAscii().isEmpty()) {
            Text("按标题、说明或控制器 ID 搜索").fontColor(secondaryText).padding(12)
        } else if (items.size == 0) {
            Text("没有匹配的 Demo").fontColor(secondaryText).padding(12)
        } else {
            ForEach(items, itemGeneratorFunc: { item: CatalogEntry, _: Int64 =>
                this.itemRow(item.id, item.title, item.subtitle)
            }, keyGeneratorFunc: { item: CatalogEntry, _: Int64 => item.id })
        }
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
                .fontColor(secondaryText)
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
        .backgroundColor(surface)
        .borderRadius(12)
    }

    @Builder
    func textContent(summary: TextSummary) {
        Column(space: 10) {
            Text("纯文本统计").fontSize(18).fontWeight(FontWeight.Medium).fontColor(primaryText)
            TextArea(text: this.textInput, placeholder: "输入或粘贴多行文本")
                .width(100.percent)
                .height(110)
                .fontColor(primaryText)
                .backgroundColor(background)
                .onChange({ value: String => this.textInput = value })
            Text("字符 ${summary.characterCount} · 词 ${summary.wordCount} · 行 ${summary.lineCount}")
                .fontSize(14)
                .fontColor(secondaryText)
            Button("清空").onClick({ _ => this.textInput = "" })
        }
        .alignItems(HorizontalAlign.Start)
        .width(100.percent)
        .padding(16)
        .backgroundColor(surface)
        .borderRadius(12)
    }

    @Builder
    func advancedSheet(): Unit {
        JobsAdvancedMessages(config: JobsMessageConfig().byItems(this.messages))
    }

    @Builder
    func messageMenu(): Unit {
        this.itemRow(inboxRoute, "一般站内信消息", "")
        Row(space: 10) {
            Text("进阶系统消息页面").fontSize(16).fontWeight(FontWeight.Medium).fontColor(primaryText).layoutWeight(1)
            Text("›").fontSize(24).fontColor(accent)
        }
            .width(100.percent)
            .padding(14)
            .backgroundColor(surface)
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
                Text(item.title).fontSize(17).fontWeight(FontWeight.Medium).fontColor(primaryText)
                Text(item.subtitle).fontSize(13).fontColor(secondaryText)
            }
            .alignItems(HorizontalAlign.Start)
            .width(100.percent)
            .padding(10)
            .backgroundColor(surface)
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
                .fontColor(secondaryText)
                .width(100.percent)
                .padding(14)
                .backgroundColor(surface)
                .borderRadius(12)
        }
        if (item.id == countdownRoute) {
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
                .fontColor(secondaryText)
                .width(100.percent)
                .padding(14)
        }
    }

    func build() {
        Column(space: if (this.route == inboxRoute) { 6.vp } else { 12.vp }) {
            Row(space: 12) {
                if (this.route != homeRoute) {
                    Button("返回").height(44).onClick({ _ => this.goBack() })
                }
                Text(this.heading())
                    .fontSize(22)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(primaryText)
                    .layoutWeight(1)
                if (this.route == homeRoute) {
                    Button("搜索").height(44).onClick({ _ => this.openRoute(searchRoute) })
                }
            }
            .width(100.percent)
            if (this.route == searchRoute) {
                TextInput(text: this.query, placeholder: "搜索 Demo")
                    .width(100.percent)
                    .height(44)
                    .backgroundColor(surface)
                    .fontColor(primaryText)
                    .onChange({ value: String => this.query = value })
            }
            Scroll() {
                Column(space: 8) {
                    if (this.route == homeRoute) {
                        this.homeContent()
                    } else if (this.route == searchRoute) {
                        this.searchContent(this.catalog.search(this.query))
                    } else if (this.route == messageRoute) {
                        this.messageMenu()
                    } else if (this.route == inboxRoute) {
                        this.inbox()
                    } else if (this.route == messageDetailRoute) {
                        Text(this.messageBody).fontSize(16).fontColor(primaryText).padding(14)
                    } else {
                        this.detailContent(this.catalog.item(this.route))
                    }
                }
                .width(100.percent)
                .alignItems(HorizontalAlign.Start)
            }
            .width(100.percent)
            .layoutWeight(1)
            .align(Alignment.TopStart)
        }
        .width(100.percent)
        .height(100.percent)
        .padding(14)
        .backgroundColor(background)
    }
}
