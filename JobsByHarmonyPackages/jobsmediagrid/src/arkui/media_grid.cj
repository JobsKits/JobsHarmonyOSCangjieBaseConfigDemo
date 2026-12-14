package jobsmediagrid.arkui

import jobsmediagrid.*
import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos.vibrator.{VibrateAttribute, VibrateEffect, VibrateTime, startVibration}
import std.time.MonoTime

private let cellHeight: Int64 = 88
private let cellSpacing: Int64 = 6

@Component
public class JobsMediaGrid {
    @Prop var items: Array<JobsGridAsset> = []
    @Prop var editable: Bool = false
    @Prop var foreground: UInt32 = 0x262626
    @Prop var surface: UInt32 = 0xF3F4F7
    @Prop var border: UInt32 = 0x5D6068
    let onAdd: () -> Unit
    let onOpen: (Int64) -> Unit
    let onChange: (Array<JobsGridAsset>) -> Unit
    let onDrag: (Bool) -> Unit

    @State var active: Int64 = -1
    @State var target: Int64 = -1
    @State var willDelete: Bool = false
    @State var wiggleFrame: Int64 = 0
    var contact: Int64 = -1
    var finger: Int32 = -1
    var touchStart: MonoTime = MonoTime.now()
    var startX: Float64 = 0.0
    var startY: Float64 = 0.0
    var cellStride: Float64 = 94.0
    let pressTimer = TextTimerController()

    func count(): Int64 {
        if (this.items.size >= jobsMediaGridCapacity) {
            return jobsMediaGridCapacity
        }
        return this.items.size + if (this.editable) { 1 } else { 0 }
    }

    func clearPress(): Unit {
        this.pressTimer.pause()
        this.pressTimer.reset()
        this.contact = -1
    }

    func activate(index: Int64): Unit {
        if (this.contact != index) {
            return
        }
        try {
            startVibration(VibrateEffect.VibrateTimeType(VibrateTime("time", 35)), VibrateAttribute("touch"),
                { _, _ => })
        } catch (_: Exception) {
            // Gesture behavior remains available on devices without a vibrator.
        }
        if (this.editable) {
            this.active = index
            this.target = index
            this.onDrag(true)
        } else {
            this.clearPress()
            this.onOpen(index)
        }
    }

    func handleTileTouch(index: Int64, event: TouchEvent): Unit {
        if (event.changedTouches.size != 1) {
            return
        }
        let point = event.changedTouches[0]
        match (event.eventType) {
            case TouchType.Down =>
                this.clearPress()
                this.contact = index
                this.finger = point.id
                this.startX = point.screenX
                this.startY = point.screenY
                this.touchStart = MonoTime.now()
                this.pressTimer.start()
            case TouchType.Move =>
                if (this.contact == index && this.finger == point.id) {
                    let dx = point.screenX - this.startX
                    let dy = point.screenY - this.startY
                    if (this.active >= 0) {
                        let column = index % 3 + Int64(dx / this.cellStride + if (dx < 0.0) { -0.5 } else { 0.5 })
                        let row = index / 3 + Int64(dy / 94.0 + if (dy < 0.0) { -0.5 } else { 0.5 })
                        let movedTo = row * 3 + column
                        this.target = if (column >= 0 && column < 3 && row >= 0 && movedTo < this.items.size) {
                            movedTo
                        } else {
                            this.active
                        }
                        this.willDelete = dy > Float64((this.count() + 2) / 3 - index / 3) * 94.0 - 20.0
                    } else if (dx < -12.0 || dx > 12.0 || dy < -12.0 || dy > 12.0) {
                        this.clearPress()
                    }
                }
            case TouchType.Up =>
                if (this.contact == index && this.finger == point.id) {
                    let active = this.active
                    let target = this.target
                    let willDelete = this.willDelete
                    this.resetDrag()
                    if (active >= 0 && willDelete) {
                        this.onChange(jobsGridRemove(this.items, active))
                    } else if (active >= 0) {
                        this.onChange(jobsGridMove(this.items, active, target))
                    } else if (!this.editable && (MonoTime.now() - this.touchStart).toMilliseconds() < 500) {
                        this.onOpen(index)
                    }
                }
            case TouchType.Cancel => this.resetDrag()
            case _ => ()
        }
    }

    func resetDrag(): Unit {
        this.clearPress()
        if (this.active >= 0) {
            this.onDrag(false)
        }
        this.active = -1
        this.target = -1
        this.willDelete = false
    }

    func runPressTimer(elapsed: Int64): Unit {
        if (this.contact < 0 || elapsed < 500) {
            return
        }
        if (this.active < 0) {
            this.activate(this.contact)
        } else {
            this.wiggleFrame = elapsed / 125
        }
    }

    func tileAngle(index: Int64): Float32 {
        if (this.active < 0) {
            return 0.0
        }
        return if ((this.wiggleFrame + index * 3) % 4 < 2) { 1.8 } else { -1.8 }
    }

    @Builder
    func media(asset: JobsGridAsset): Unit {
        if (asset.isVideo()) {
            if (let Some(poster) <- asset.poster) {
                Image(poster).width(100.percent).height(100.percent).objectFit(ImageFit.Cover)
            }
            Text("▶")
                .fontSize(21)
                .fontColor(Color.White)
                .backgroundColor(0x99000000)
                .textAlign(TextAlign.Center)
                .width(34)
                .height(34)
                .borderRadius(17)
        } else {
            Image(asset.source).width(100.percent).height(100.percent).objectFit(ImageFit.Cover)
        }
    }

    @Builder
    func tile(index: Int64): Unit {
        if (index < this.items.size) {
            Stack(alignContent: Alignment.Center) {
                this.media(this.items[index])
            }
            .width(100.percent)
            .height(cellHeight)
            .layoutWeight(1)
            .backgroundColor(this.surface)
            .borderRadius(8)
            .border(width: if (this.target == index) { 2.vp } else { 0.vp }, color: 0x3F7CF1)
            .rotate(z: 1.0, angle: this.tileAngle(index))
            .clip(true)
            .onTouch({ event => this.handleTileTouch(index, event) })
            .onAreaChange({ _, area => this.cellStride = area.width.value + Float64(cellSpacing) })
        } else if (index < this.count()) {
            Button("＋")
                .fontSize(27)
                .fontColor(this.foreground)
                .backgroundColor(this.surface)
                .border(width: 1.vp, color: this.border)
                .borderRadius(8)
                .height(cellHeight)
                .width(100.percent)
                .layoutWeight(1)
                .onClick({ _ => this.onAdd() })
        } else {
            Row() {}.height(cellHeight).layoutWeight(1)
        }
    }

    @Builder
    func gridRow(offset: Int64) {
        Row(space: cellSpacing) {
            this.tile(offset)
            this.tile(offset + 1)
            this.tile(offset + 2)
        }
        .width(100.percent)
    }

    protected override func aboutToDisappear(): Unit {
        this.resetDrag()
    }

    func build() {
        Column(space: cellSpacing) {
            if (this.count() > 0) {
                this.gridRow(0)
            }
            if (this.count() > 3) {
                this.gridRow(3)
            }
            if (this.count() > 6) {
                this.gridRow(6)
            }
            TextTimer(isCountDown: false, controller: this.pressTimer)
                .width(1)
                .height(1)
                .opacity(0)
                .onTimer({ _, elapsed => this.runPressTimer(elapsed) })
            if (this.active >= 0) {
                Text("🗑  拖动到此处进行删除")
                    .fontWeight(FontWeight.Medium)
                    .fontColor(Color.White)
                    .textAlign(TextAlign.Center)
                    .height(44)
                    .width(100.percent)
                    .borderRadius(8)
                    .backgroundColor(if (this.willDelete) { 0xAD1E30 } else { 0xC63042 })
            }
        }
        .width(100.percent)
    }
}
