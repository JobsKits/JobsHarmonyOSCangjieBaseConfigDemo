package ohos_app_cangjie_entry

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos.base.launch
import std.convert.*

var databaseFilesDir: String = ""

foreign func jmdb_demo_run(request: CString): CString
foreign func jmdb_demo_release(result: CString): Unit

private func callDatabaseDemo(request: String): String {
    unsafe {
        let bytes = LibC.mallocCString(request)
        try {
            let result = jmdb_demo_run(bytes)
            if (result.isNull()) {
                return ""
            }
            try {
                return result.toString()
            } finally {
                jmdb_demo_release(result)
            }
        } finally {
            LibC.free(bytes)
        }
    }
}

// 只读取原生演示固定生成的标量和模拟消息，正文与枚举均来自库内常量。
private func demoScalar(data: String, key: String): String {
    let fields = data.split("\"" + key + "\":")
    if (fields.size != 2) {
        return ""
    }
    return fields[1].split(",")[0].split("}")[0].replace("\"", "")
}

private func demoRows(data: String): String {
    let rows = data.split("\"body\":\"")
    var text = ""
    for (index in 1..rows.size) {
        let row = rows[index]
        let body = row.split("\"")[0]
        let state = demoScalar(row.split("}")[0], "state")
        if (index > 1) {
            text += "\n\n"
        }
        text += body
        if (state == "sent") {
            text += "   ·   已发送"
        } else if (state == "pending") {
            text += "   ·   待发送"
        }
    }
    return text
}

@Component
class JobsMobileDatabaseLab {
    @Prop var surface: UInt32 = 0xF3F4F7
    @Prop var foreground: UInt32 = 0x262626
    @Prop var secondary: UInt32 = 0x5D6068

    @State var account: String = "A"
    @State var page: Int64 = 0
    @State var count: Int64 = 0
    @State var version: String = "JobsMobileDB"
    @State var summary: String = ""
    @State var result: String = ""
    @State var messages: String = ""
    @State var busy: Bool = false
    @State var confirming: Bool = false
    var visible: Bool = false

    protected override func aboutToAppear(): Unit {
        this.visible = true
        this.submit("status", "离线消息与回执")
    }

    protected override func aboutToDisappear(): Unit {
        this.visible = false
    }

    func submit(operation: String, title: String): Unit {
        if (!this.visible || this.busy) {
            return
        }
        this.confirming = false
        this.busy = true
        this.result = title + "…"
        let switching = operation == "switch"
        let other = if (this.account == "A") { "B" } else { "A" }
        let target = if (switching) { other } else { this.account }
        let paging = operation == "next" || operation == "previous"
        let offset = if (operation == "next") { this.page + 1 } else { this.page - 1 }
        let pageIndex = if (paging) { offset } else { 0 }
        let action = if (switching) { "status" } else if (paging) { "page" } else { operation }
        let path = databaseFilesDir.replace("\\", "\\\\").replace("\"", "\\\"")
        let request = "{\"dir\":\"" + path + "\",\"account\":\"" + target +
            "\",\"action\":\"" + action + "\",\"page\":" + pageIndex.toString() + "}"
        spawn {
            let response = try {
                callDatabaseDemo(request)
            } catch (_: Exception) {
                ""
            }
            launch {
                if (this.visible) {
                    this.applyReply(response, title, target, action)
                    this.busy = false
                }
            }
        }
    }

    func applyReply(data: String, title: String, target: String, action: String): Unit {
        let total = Int64.tryParse(demoScalar(data, "count")) ?? -1
        let pageIndex = Int64.tryParse(demoScalar(data, "page")) ?? -1
        if (demoScalar(data, "verified") != "true" || demoScalar(data, "ok") != "true" ||
            total < 0 || pageIndex < 0) {
            this.result = "校验失败 · " + demoScalar(data, "error")
            return
        }
        this.result = "✓ " + title + " · " + demoScalar(data, "elapsedMs") + " ms"
        if (action == "bench") {
            return
        }
        this.version = "JobsMobileDB " + demoScalar(data, "version") + " · SQLite " + demoScalar(data, "engine")
        this.account = target
        this.page = pageIndex
        this.count = total
        let pages = if (total == 0) { 1 } else { (total + 49) / 50 }
        this.summary = "账号 " + target + "   ·   消息 " + total.toString() +
            "   ·   " + (pageIndex + 1).toString() + "/" + pages.toString() +
            "\n待发送 " + demoScalar(data, "pending") + "   ·   已发送 " + demoScalar(data, "sent")
        this.messages = if (total == 0) { "请先写入消息" } else { demoRows(data) }
    }

    @Builder
    func control(title: String, action: String, available: Bool) {
        Button(title).layoutWeight(1).height(48).fontSize(15)
            .enabled(!this.busy && available)
            .onClick({ _ =>
                if (action == "confirm") {
                    this.confirming = true
                } else if (action == "cancel") {
                    this.confirming = false
                } else {
                    this.submit(action, title)
                }
            })
    }

    func build() {
        Column(space: 10) {
            Column(space: 6) {
                Text(this.version).fontSize(14).fontColor(this.secondary).width(100.percent)
                Text(this.summary).fontSize(16).fontColor(this.foreground).width(100.percent)
                Text(this.result).fontSize(14).fontColor(this.secondary).width(100.percent)
            }
            .width(100.percent).padding(14).backgroundColor(this.surface).borderRadius(12)
            Row(space: 8) {
                this.control("写入 1,000 条", "seed", true)
                this.control("离线发送", "send", this.count >= 1000)
            }.width(100.percent)
            Row(space: 8) {
                this.control("重开校验", "reopen", true)
                this.control("重复确认", "ack", this.count == 1001)
            }.width(100.percent)
            Row(space: 8) {
                this.control("回滚校验", "rollback", true)
                this.control("切换账号", "switch", true)
            }.width(100.percent)
            Row(space: 8) {
                if (this.confirming) {
                    this.control("取消", "cancel", true)
                    this.control("确认清空账号 " + this.account, "reset", true)
                } else {
                    this.control("万条测速", "bench", true)
                    this.control("清空本账号", "confirm", true)
                }
            }.width(100.percent)
            Row(space: 8) {
                this.control("上一页", "previous", this.page > 0)
                this.control("下一页", "next", (this.page + 1) * 50 < this.count)
            }.width(100.percent)
            Text(this.messages).fontSize(16).fontColor(this.foreground).width(100.percent)
        }.width(100.percent)
    }
}
