package ohos_app_cangjie_entry

import kit.AbilityKit.UIAbility
import kit.ArkUI.{ColorMode, Environment, WindowStage}

class MainAbility <: UIAbility {
    public init() {
        super()
        registerSelf()
    }

    public override func onWindowStageCreate(windowStage: WindowStage): Unit {
        Environment.envProp<ColorMode>("colorMode", ColorMode.Light)
        databaseFilesDir = this.context.filesDir
        windowStage.loadContent("EntryView")
    }
}
