package jobsmediagrid.arkui

import jobsmediagrid.JobsGridAsset
import kit.ArkUI.*
import ohos.arkui.component.swiper.Swiper
import ohos.arkui.component.video.Video
import ohos.arkui.state_macro_manage.*

@Component
public class JobsMediaPreview {
    let items: Array<JobsGridAsset>
    let initialPage: Int64
    let onClose: () -> Unit
    @State var page: Int64 = 0
    @State var muted: Bool = true
    @State var zoom: Float32 = 1.0
    var startX: Float64 = 0.0
    var startY: Float64 = 0.0
    var finger: Int32 = -1
    var pinchStart: Float64 = 0.0
    var pinchScale: Float32 = 1.0

    protected override func aboutToAppear(): Unit {
        this.page = this.initialPage
    }

    func handleSwipe(event: TouchEvent): Unit {
        if (event.touches.size == 2 && this.items.size > this.page && !this.items[this.page].isVideo()) {
            let horizontal = event.touches[0].screenX - event.touches[1].screenX
            let vertical = event.touches[0].screenY - event.touches[1].screenY
            let distance = (if (horizontal < 0.0) { -horizontal } else { horizontal }) +
                (if (vertical < 0.0) { -vertical } else { vertical })
            this.finger = -1
            if (this.pinchStart > 0.0) {
                let scale = this.pinchScale * Float32(distance / this.pinchStart)
                this.zoom = if (scale < 1.0) { 1.0 } else if (scale > 3.0) { 3.0 } else { scale }
            } else if (distance > 0.0) {
                this.pinchStart = distance
                this.pinchScale = this.zoom
            }
            return
        }
        if (this.pinchStart > 0.0) {
            this.pinchStart = 0.0
            return
        }
        if (event.changedTouches.size != 1) {
            return
        }
        let point = event.changedTouches[0]
        match (event.eventType) {
            case TouchType.Down =>
                this.finger = point.id
                this.startX = point.screenX
                this.startY = point.screenY
            case TouchType.Up =>
                if (this.finger == point.id) {
                    let dx = point.screenX - this.startX
                    let dy = point.screenY - this.startY
                    let horizontalDistance = if (dx < 0.0) { -dx } else { dx }
                    let verticalDistance = if (dy < 0.0) { -dy } else { dy }
                    if (verticalDistance > 72.0 && verticalDistance > horizontalDistance * 1.4) {
                        this.onClose()
                    }
                    this.finger = -1
                }
            case TouchType.Cancel => this.finger = -1
            case _ => ()
        }
    }

    @Builder
    func mediaPage(asset: JobsGridAsset, index: Int64): Unit {
        Stack() {
            if (asset.isVideo() && index == this.page) {
                Video(src: asset.source, previewUri: asset.poster)
                    .autoPlay(true)
                    .controls(true)
                    .muted(this.muted)
                    .objectFit(ImageFit.Contain)
                    .width(100.percent)
                    .height(100.percent)
            } else if (!asset.isVideo()) {
                Image(asset.source)
                    .objectFit(ImageFit.Contain)
                    .width(100.percent)
                    .height(100.percent)
                    .scale(x: if (index == this.page) { this.zoom } else { 1.0 },
                        y: if (index == this.page) { this.zoom } else { 1.0 })
            } else if (let Some(poster) <- asset.poster) {
                Image(poster).objectFit(ImageFit.Contain).width(100.percent).height(100.percent)
            }
        }
        .width(100.percent)
        .height(100.percent)
        .backgroundColor(Color.Black)
        .clip(true)
    }

    func build() {
        Column() {
            Row() {
                Button("关闭")
                    .backgroundColor(Color.Black)
                    .fontColor(Color.White)
                    .height(44)
                    .onClick({ _ => this.onClose() })
                Row() {}.layoutWeight(1)
                if (this.items.size > this.page && this.items[this.page].isVideo()) {
                    Button(if (this.muted) { "开启声音" } else { "关闭声音" })
                        .backgroundColor(Color.Black)
                        .fontColor(Color.White)
                        .height(44)
                        .onClick({ _ => this.muted = !this.muted })
                } else {
                    Button(if (this.zoom > 1.0) { "还原" } else { "放大" })
                        .backgroundColor(Color.Black)
                        .fontColor(Color.White)
                        .height(44)
                        .onClick({ _ => this.zoom = if (this.zoom > 1.0) { 1.0 } else { 2.0 } })
                }
            }
            .width(100.percent)
            .padding(left: 12, right: 12)
            Swiper() {
                ForEach(this.items, itemGeneratorFunc: { asset: JobsGridAsset, index: Int64 =>
                    this.mediaPage(asset, index)
                }, keyGeneratorFunc: { asset: JobsGridAsset, _: Int64 => asset.id })
            }
            .width(100.percent)
            .layoutWeight(1)
            .index(UInt32(this.initialPage))
            .loop(false)
            .indicator(false)
            .onChange({ index: Int32 =>
                this.page = Int64(index)
                this.zoom = 1.0
            })
            .onTouch({ event => this.handleSwipe(event) })
            Row(space: 7) {
                ForEach(this.items, itemGeneratorFunc: { _: JobsGridAsset, index: Int64 =>
                    Text(if (index == this.page) { "●" } else { "○" }).fontSize(13).fontColor(Color.White)
                }, keyGeneratorFunc: { asset: JobsGridAsset, _: Int64 => asset.id })
            }
            .height(44)
        }
        .width(100.percent)
        .height(100.percent)
        .backgroundColor(Color.Black)
    }
}
