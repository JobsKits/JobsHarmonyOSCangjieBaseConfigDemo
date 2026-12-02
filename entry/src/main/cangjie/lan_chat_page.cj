package ohos_app_cangjie_entry

import kit.ArkUI.*
import ohos.arkui.component.common.MixedMode
import ohos.arkui.component.web.Web
import ohos.arkui.state_macro_manage.*
import ohos.web.webview.WebviewController

@Component
class LanChatPage {
    let controller = WebviewController()

    protected override func aboutToDisappear(): Unit {
        try {
            this.controller.runJavaScript("window.closeJobsSocket?.()", { _, _ => })
        } catch (_: Exception) {
            // The ArkWeb surface can already be detached during app shutdown.
        }
    }

    func build() {
        Web(src: @rawfile("websocket-chat.html"), controller: this.controller)
            .fileAccess(false)
            .domStorageAccess(false)
            .onlineImageAccess(false)
            .mixedMode(MixedMode.All)
            .width(100.percent)
            .height(100.percent)
    }
}
