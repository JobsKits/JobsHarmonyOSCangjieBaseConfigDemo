package ohos_app_cangjie_entry

import jobsmediagrid.*
import jobsmediagrid.arkui.{JobsMediaGrid, JobsMediaPreview}
import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos.base.launch
import ohos.file.photo_access_helper.{PhotoSelectOptions, PhotoViewMimeTypes, PhotoViewPicker}
import std.collection.ArrayList

private let commentFieldID = "jobs.media-grid.comment"

private func demoGridAssets(): Array<JobsGridAsset> {
    return [
        JobsGridAsset("opening-image", @rawfile("jobs_splash.jpg"), JobsGridAssetKind.ImageAsset),
        JobsGridAsset("opening-video", @rawfile("welcome_video.mp4"), JobsGridAssetKind.VideoAsset,
            poster: @rawfile("jobs_splash.jpg")),
        JobsGridAsset("animated-image", @rawfile("profile-video-preview.gif"), JobsGridAssetKind.AnimatedAsset)
    ]
}

@Component
class JobsGridLab {
    let moments: Bool
    @Prop var background: UInt32 = 0xFFFFFF
    @Prop var surface: UInt32 = 0xF3F4F7
    @Prop var foreground: UInt32 = 0x262626
    @Prop var secondary: UInt32 = 0x5D6068
    let onBack: () -> Unit

    @State var editing: Bool = true
    @State var items: Array<JobsGridAsset> = demoGridAssets()
    @State var preview: Int64 = -1
    @State var adding: Bool = false
    @State var dragging: Bool = false
    @State var selectionError: String = ""
    @State var expanded: Bool = false
    @State var menu: Bool = false
    @State var liked: Bool = false
    @State var composing: Bool = false
    @State var comment: String = ""
    @State var comments: Array<String> = []
    var visible: Bool = false

    protected override func aboutToAppear(): Unit {
        this.visible = true
    }

    protected override func aboutToDisappear(): Unit {
        this.visible = false
    }

    func pickMedia(camera: Bool): Unit {
        this.adding = false
        this.selectionError = ""
        let remaining = jobsMediaGridCapacity - this.items.size
        if (remaining <= 0) {
            return
        }
        try {
            PhotoViewPicker().select(PhotoSelectOptions(
                mimeType: PhotoViewMimeTypes.ImageVideoType,
                maxSelectNumber: Int32(if (camera) { 1 } else { remaining }),
                isPhotoTakingSupported: camera
            ), { error, result =>
                launch {
                    if (this.visible) {
                        if (let Some(selection) <- result) {
                            let assets = ArrayList<JobsGridAsset>()
                            for (uri in selection.photoUris) {
                                let value = uri.toLower()
                                let kind = if (value.contains("/video/") || value.contains("/vid_") || value.contains(".mp4") ||
                                    value.contains(".mov")) {
                                    JobsGridAssetKind.VideoAsset
                                } else if (value.contains(".gif")) {
                                    JobsGridAssetKind.AnimatedAsset
                                } else {
                                    JobsGridAssetKind.ImageAsset
                                }
                                assets.add(JobsGridAsset(uri, uri, kind))
                            }
                            this.items = jobsGridAppend(this.items, assets.toArray())
                        } else if (let Some(_) <- error) {
                            this.selectionError = "无法打开系统媒体选择器"
                        }
                    }
                }
            })
        } catch (_: Exception) {
            this.selectionError = "当前系统无法打开媒体选择器"
        }
    }

    func submit(): Unit {
        if (this.comment.isEmpty()) {
            return
        }
        let values = ArrayList<String>()
        for (value in this.comments) {
            values.add(value)
        }
        values.add(this.comment)
        this.comments = values.toArray()
        this.comment = ""
        this.composing = false
    }

    @Builder
    func navigation() {
        Row() {
            Button("‹ 返回")
                .height(44)
                .fontColor(this.foreground)
                .backgroundColor(this.background)
                .onClick({ _ => this.onBack() })
            Text(if (this.moments) { "朋友圈" } else { "九宫格" })
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
                .fontSize(17)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.foreground)
            Row() {}.width(76)
        }
        .width(100.percent)
        .height(52)
        .padding(left: 12, right: 12)
    }

    @Builder
    func grid() {
        JobsMediaGrid(items: this.items, editable: !this.moments && this.editing,
            foreground: this.foreground, surface: this.surface, border: this.secondary,
            onAdd: { => this.adding = true },
            onOpen: { index => this.preview = index },
            onChange: { items => this.items = items },
            onDrag: { active => this.dragging = active }
        )
    }

    @Builder
    func moment() {
        Row(space: 12) {
            Text("林")
                .width(46)
                .height(46)
                .textAlign(TextAlign.Center)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)
                .borderRadius(9)
                .backgroundColor(0x246D90)
            Column(space: 10) {
                Text("林遥")
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.foreground)
                    .onClick({ _ => this.menu = false })
                Text() {
                    Span(if (this.expanded) {
                        "把旧照片重新整理了几页，看到以前写下的日期。那天遇到的朋友拍了一段短片，回来以后还一起听了好几次。 "
                    } else {
                        "把旧照片重新整理了几页，看到以前写下的日期…"
                    })
                    .fontColor(this.foreground)
                    Span(if (this.expanded) { "收起" } else { "显示" })
                        .fontColor(0x267FDD)
                        .onClick({ _ =>
                            this.expanded = !this.expanded
                            this.menu = false
                        })
                }
                .fontSize(16)
                this.grid()
                Row(space: 8) {
                    Text("10:09")
                        .fontColor(this.secondary)
                        .fontSize(13)
                        .layoutWeight(1)
                        .onClick({ _ => this.menu = false })
                    if (this.menu) {
                        Row() {
                            Button(if (this.liked) { "♥ 取消 1" } else { "♡ 点赞" })
                                .fontSize(13)
                                .fontColor(Color.White)
                                .backgroundColor(0x50535A)
                                .onClick({ _ =>
                                    this.liked = !this.liked
                                    this.menu = false
                                })
                            Button("▢ 评论")
                                .fontSize(13)
                                .fontColor(Color.White)
                                .backgroundColor(0x50535A)
                                .onClick({ _ =>
                                    this.menu = false
                                    this.composing = true
                                })
                        }
                        .height(36)
                        .borderRadius(6)
                        .backgroundColor(0x50535A)
                    }
                    Button("•••")
                        .fontColor(this.foreground)
                        .backgroundColor(this.background)
                        .height(36)
                        .onClick({ _ => this.menu = !this.menu })
                }
                .width(100.percent)
                ForEach(this.comments, itemGeneratorFunc: { value: String, _: Int64 =>
                    Text("我：${value}").fontSize(14).fontColor(this.foreground)
                }, keyGeneratorFunc: { _: String, index: Int64 => "${index}" })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
        }
        .width(100.percent)
        .alignItems(VerticalAlign.Top)
    }

    @Builder
    func sourceMenu() {
        Column(space: 8) {
            Button("相机")
                .width(100.percent)
                .height(44)
                .fontColor(this.foreground)
                .backgroundColor(this.surface)
                .onClick({ _ => this.pickMedia(true) })
            Button("相册")
                .width(100.percent)
                .height(44)
                .fontColor(this.foreground)
                .backgroundColor(this.surface)
                .onClick({ _ => this.pickMedia(false) })
            Button("取消")
                .width(100.percent)
                .height(44)
                .fontColor(this.foreground)
                .backgroundColor(this.surface)
                .onClick({ _ => this.adding = false })
        }
        .padding(12)
        .width(100.percent)
        .backgroundColor(this.background)
    }

    func build() {
        Stack(alignContent: Alignment.Bottom) {
            Column() {
                this.navigation()
                Scroll() {
                    Column(space: 14) {
                        if (this.moments) {
                            this.moment()
                        } else {
                            Button(if (this.editing) { "完成编辑" } else { "编辑" })
                                .height(44)
                                .fontColor(this.foreground)
                                .backgroundColor(this.surface)
                                .onClick({ _ => this.editing = !this.editing })
                            this.grid()
                            if (!this.selectionError.isEmpty()) {
                                Text(this.selectionError).fontSize(13).fontColor(this.secondary)
                            }
                        }
                    }
                    .width(100.percent)
                    .alignItems(HorizontalAlign.Start)
                    .padding(14)
                }
                .width(100.percent)
                .layoutWeight(1)
                .enableScrollInteraction(!this.dragging)
                .onTouch({ event =>
                    if (event.eventType == TouchType.Move) {
                        this.menu = false
                    }
                })
                if (this.composing) {
                    Row(space: 8) {
                        TextInput(text: this.comment, placeholder: "写评论")
                            .layoutWeight(1)
                            .height(44)
                            .id(commentFieldID)
                            .defaultFocus(true)
                            .onAppear({ =>
                                let _ = FocusControl.requestFocus(commentFieldID)
                            })
                            .onChange({ value: String => this.comment = value })
                            .onSubmit({ _ => this.submit() })
                        Button("发送")
                            .height(44)
                            .onClick({ _ => this.submit() })
                    }
                    .width(100.percent)
                    .padding(8)
                }
            }
            .width(100.percent)
            .height(100.percent)
            if (this.adding) {
                Row() {}
                    .width(100.percent)
                    .height(100.percent)
                    .backgroundColor(0x55000000)
                    .onClick({ _ => this.adding = false })
                this.sourceMenu()
            }
            if (this.preview >= 0) {
                JobsMediaPreview(items: this.items, initialPage: this.preview, onClose: { => this.preview = -1 })
            }
        }
        .width(100.percent)
        .height(100.percent)
        .backgroundColor(this.background)
    }
}
