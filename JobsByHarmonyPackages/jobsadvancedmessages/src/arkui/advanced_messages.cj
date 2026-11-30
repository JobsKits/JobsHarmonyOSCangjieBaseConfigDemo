package jobsadvancedmessages.arkui

import jobsadvancedmessages.*
import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import std.collection.ArrayList

private let cardColor: UInt32 = 0xF4F5F9
private let foreground: UInt32 = 0x151518
private let muted: UInt32 = 0x5D6068
private let danger: UInt32 = 0xB82432
private let green: UInt32 = 0x24834B

@Builder
func defaultMessageContent(item: JobsMessageItem): Unit {
    Text(item.title).fontSize(16).fontWeight(FontWeight.Medium).fontColor(foreground).maxLines(1)
    Text(item.subtitle).fontSize(13).fontColor(muted).maxLines(2)
    if (!item.time.isEmpty()) {
        Text(item.time).fontSize(12).fontColor(muted).maxLines(1)
    }
}

@Builder
func defaultSelectionIndicator(): Unit {
    Text("✓").fontSize(18).fontWeight(FontWeight.Bold).fontColor(Color.White)
}

@Component
public class JobsAdvancedMessages {
    let config: JobsMessageConfig
    @BuilderParam var listContent: (JobsMessageItem) -> Unit = defaultMessageContent
    @BuilderParam var gridContent: (JobsMessageItem) -> Unit = defaultMessageContent
    @BuilderParam var selectionIndicator: () -> Unit = defaultSelectionIndicator
    @State var selected: Array<String> = []
    @State var pinned: Array<String> = []
    @State var removed: Array<String> = []
    @State var pending: Array<String> = []
    @State var editing: Bool = false
    @State var grid: Bool = false
    @State var opened: String = ""
    @State var detailTitle: String = ""
    @State var detailBody: String = ""
    var dragItem: String = ""
    var dragX: Float64 = 0.0
    var dragY: Float64 = 0.0
    var dragFinger: Int32 = -1

    protected override func aboutToAppear(): Unit {
        this.grid = this.config.startsInGrid
    }

    func visible(): Array<JobsMessageItem> {
        return orderedMessages(this.config.items, this.pinned, this.removed)
    }

    func finishDelete(confirm: Bool): Unit {
        let proposed = this.pending
        this.pending = []
        if (confirm) {
            let deleted = ArrayList<String>()
            let accepted = if (let Some(handler) <- this.config.onDelete) { handler(proposed) } else { proposed }
            for (id in this.removed) {
                deleted.add(id)
            }
            for (id in proposed) {
                if (messageIDsContain(accepted, id) && !messageIDsContain(this.removed, id)) {
                    deleted.add(id)
                }
            }
            this.removed = deleted.toArray()
            this.selected = []
            this.opened = ""
        }
    }

    func selectItem(id: String, checked: Bool): Unit {
        if (messageIDsContain(this.selected, id) != checked) {
            this.selected = toggledMessageID(this.selected, id)
        }
    }

    func handleGridSwipe(item: JobsMessageItem, event: TouchEvent): Unit {
        if (!this.grid || this.editing || event.changedTouches.size != 1) {
            this.dragItem = ""
            return
        }
        let point = event.changedTouches[0]
        match (event.eventType) {
            case TouchType.Down =>
                this.dragItem = item.id
                this.dragFinger = point.id
                this.dragX = point.screenX
                this.dragY = point.screenY
            case TouchType.Up =>
                if (this.dragItem == item.id && this.dragFinger == point.id) {
                    let dx = point.screenX - this.dragX
                    let dy = point.screenY - this.dragY
                    if (dx < -32.0 && dy > dx && dy < -dx && this.actions(item).size > 0) {
                        this.opened = item.id
                    } else if (dx > 32.0 && dy > -dx && dy < dx && this.opened == item.id) {
                        this.opened = ""
                    }
                    this.dragItem = ""
                }
            case TouchType.Cancel => this.dragItem = ""
            case _ => ()
        }
    }

    func columns(): String {
        var result = "1fr"
        for (_ in 1..this.config.gridColumns) {
            result += " 1fr"
        }
        return result
    }

    func actions(item: JobsMessageItem): Array<JobsMessageAction> {
        if (let Some(build) <- item.actions) {
            return build(item)
        }
        return [JobsMessageAction("删除", danger, { => this.pending = [item.id] })]
    }

    @Builder
    func menu(item: JobsMessageItem): Unit {
        Menu() {
            MenuItem(startIcon: None, endIcon: None, labelInfo: None,
                content: if (messageIDsContain(this.pinned, item.id)) { "取消置顶" } else { "置顶" })
                .onClick({ _ => this.pinned = toggledMessageID(this.pinned, item.id) })
            MenuItem(startIcon: None, endIcon: None, labelInfo: None, content: "删除")
                .contentFontColor(danger)
                .onClick({ _ => this.pending = [item.id] })
        }
    }

    @Builder
    func actionStrip(item: JobsMessageItem): Unit {
        Scroll() {
            Row(space: 3) {
                ForEach(this.actions(item), itemGeneratorFunc: { action: JobsMessageAction, _: Int64 =>
                    Button(action.title)
                        .fontColor(Color.White)
                        .backgroundColor(action.color)
                        .height(44)
                        .onClick({ _ =>
                            this.opened = ""
                            action.invoke()
                        })
                })
            }
        }
        .scrollable(ScrollDirection.Horizontal)
        .constraintSize(maxWidth: if (this.grid) { 88.vp } else { 176.vp })
    }

    @Builder
    func messageContent(item: JobsMessageItem): Unit {
        Column(space: 4) {
            if (messageIDsContain(this.pinned, item.id)) {
                Text("已置顶").fontSize(11).fontColor(muted)
            }
            if (this.grid) {
                this.gridContent(item)
            } else {
                this.listContent(item)
            }
        }
        .alignItems(HorizontalAlign.Start)
        .width(100.percent)
        .padding(12)
    }

    @Builder
    func selectionBox(item: JobsMessageItem): Unit {
        Checkbox(name: item.id, indicatorBuilder: this.selectionIndicator)
            .select(messageIDsContain(this.selected, item.id))
            .selectedColor(green)
            .width(44)
            .height(44)
            .onChange({ checked => this.selectItem(item.id, checked) })
    }

    @Builder
    func row(item: JobsMessageItem): Unit {
        Row(space: 4) {
            if (this.editing) {
                this.selectionBox(item)
            }
            Column() {
                if (this.config.allowsContextMenu && !this.editing) {
                    Column() {
                        this.messageContent(item)
                    }
                    .bindContextMenu(builder: { => this.menu(item) }, responseType: ResponseType.LongPress)
                } else {
                    this.messageContent(item)
                }
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .onTouch({ event => this.handleGridSwipe(item, event) })
            .onClick({ _ =>
                if (this.editing) {
                    this.selected = toggledMessageID(this.selected, item.id)
                } else if (!this.opened.isEmpty()) {
                    this.opened = ""
                } else if (let Some(action) <- item.onTap) {
                    action()
                } else {
                    this.detailTitle = item.title
                    this.detailBody = item.subtitle
                }
            })
            if (this.grid && this.opened == item.id && !this.editing) {
                this.actionStrip(item)
            }
        }
        .width(100.percent)
        .constraintSize(minHeight: if (this.grid) { 98.vp } else { 74.vp })
        .backgroundColor(cardColor)
        .borderRadius(10)
    }

    @Builder
    func confirmPanel(): Unit {
        Column(space: 16) {
            Text("确认删除选中的记录？").fontWeight(FontWeight.Medium).fontSize(16)
            Row(space: 10) {
                Button("删除").fontColor(Color.White).backgroundColor(danger).height(46).layoutWeight(1)
                    .onClick({ _ => this.finishDelete(true) })
                Button("取消").fontColor(foreground).backgroundColor(cardColor).height(46).layoutWeight(1)
                    .onClick({ _ => this.finishDelete(false) })
            }
            .width(100.percent)
        }
        .width(86.percent)
        .padding(18)
        .borderRadius(16)
        .backgroundColor(Color.White)
    }

    func build(): Unit {
        Stack() {
            Column(space: 8) {
                Row(space: 6) {
                    Button(if (this.editing) { "✓" } else { "✎" }).width(44).height(44)
                        .id("jobs.message.edit")
                        .onClick({ _ =>
                            this.editing = !this.editing
                            this.selected = []
                            this.opened = ""
                        })
                    Text("进阶系统消息页面").fontSize(17).fontWeight(FontWeight.Bold).layoutWeight(1)
                    Button(if (this.grid) { "☰" } else { "▦" }).width(44).height(44)
                        .id("jobs.message.layout")
                        .onClick({ _ => this.grid = !this.grid })
                    Button("🗑︎").width(44).height(44).fontColor(danger).backgroundColor(cardColor)
                        .id("jobs.message.delete")
                        .enabled(this.editing && this.selected.size > 0)
                        .onClick({ _ => this.pending = this.selected })
                }
                .width(100.percent)
                if (this.visible().size == 0) {
                    Text("暂无数据").fontColor(muted).layoutWeight(1)
                } else if (this.grid) {
                    Grid() {
                        ForEach(this.visible(), itemGeneratorFunc: { item: JobsMessageItem, _: Int64 =>
                            GridItem() { this.row(item) }
                        }, keyGeneratorFunc: { item: JobsMessageItem, _: Int64 => item.id })
                    }
                    .columnsTemplate(this.columns())
                    .rowsGap(8)
                    .columnsGap(8)
                    .layoutWeight(1)
                } else {
                    List(space: 8) {
                        ForEach(this.visible(), itemGeneratorFunc: { item: JobsMessageItem, _: Int64 =>
                            if (this.editing || this.actions(item).size == 0) {
                                ListItem() { this.row(item) }
                            } else {
                                ListItem() { this.row(item) }
                                    .swipeAction(end: { => this.actionStrip(item) })
                            }
                        }, keyGeneratorFunc: { item: JobsMessageItem, _: Int64 => item.id })
                    }
                    .layoutWeight(1)
                }
            }
            .width(100.percent)
            .height(100.percent)
            .padding(12)
            if (this.pending.size > 0) {
                Row() {}.width(100.percent).height(100.percent).backgroundColor(0x80000000)
                    .onClick({ _ => this.finishDelete(false) })
                this.confirmPanel()
            } else if (!this.detailTitle.isEmpty()) {
                Row() {}.width(100.percent).height(100.percent).backgroundColor(0x80000000)
                    .onClick({ _ => this.detailTitle = "" })
                Column(space: 12) {
                    Text(this.detailTitle).fontSize(18).fontWeight(FontWeight.Bold)
                    Text(this.detailBody).fontSize(15)
                    Button("关闭").onClick({ _ => this.detailTitle = "" })
                }
                .width(84.percent)
                .padding(16)
                .borderRadius(14)
                .backgroundColor(Color.White)
            }
        }
        .width(100.percent)
        .height(100.percent)
    }
}
