# <span id="前言">原生 HarmonyOS 仓颉 Demo</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

[toc]

---

原生 [**HarmonyOS**](https://developer.huawei.com/consumer/cn/harmonyos/) 功能实验室，使用 [**仓颉**](https://developer.huawei.com/consumer/cn/cangjie)、ArkUI 和 Stage 应用模型。应用包名为 `com.jobs.harmonyos.cangjie`。工程自带源码、资源和本地 CJPM 包，可单独复制。功能目录承接 <u>[**Swift**](https://www.swift.org/)</u> UIKit 资产盘点。

## 一、构建和运行 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在支持仓颉并已配置获授权插件的 [**DevEco Studio**](https://developer.huawei.com/consumer/cn/deveco-studio/) 中打开此目录，选择 `entry` 模块。工程声明 HarmonyOS 6.1.1（API 24）、仓颉 1.1.0 和 JDK 17。目标 ABI 包括 `arm64-v8a` 和 `x86_64`。 [华为仓颉体验版说明](https://developer.huawei.com/consumer/cn/forum/topic/0201221222503885537?fid=0104164651529951067)

```bash
export JOBS_HARMONY_CLT_HOME=/path/to/command-line-tools
export DEVECO_CANGJIE_PATH=/path/to/deveco-cangjie-sdk
zsh Tools/build.zsh
```

命令行需要完整 DevEco SDK 和 `@ohos/cangjie-build-support`。安装位置与默认目录不同时，可用 `CANGJIE_BUILD_SUPPORT_PATH` 指定插件目录。设备调试由 DevEco Studio 配置与目标设备相匹配的签名。

`ohpm install` 执行 `hooks.postInstall`，验证本地 CJPM 包、目录、文案资源和仓颉目录数据的一致性。更新随包目录后运行 `node Tools/postinstall.mjs --write-catalog`，重新生成对应 `.cj` 文件。日常构建只读取并校验它。

## 二、本地模块及回归 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 目录 | 用途 |
| --- | --- |
| [Stage 入口](./entry/src/main/cangjie/main_ability.cj) | 初始化 UIAbility 并加载原生仓颉页面 |
| [仓颉 UI](./entry/src/main/cangjie/index.cj) | 功能实验室、目录、搜索、功能详情 |
| [本地 jobsdemocore 包](./JobsByHarmonyPackages/jobsdemocore/cjpm.toml) | CJPM 相对路径依赖，管理搜索、倒计时及文本统计 |
| [本地 jobsadvancedmessages 包](./JobsByHarmonyPackages/jobsadvancedmessages/cjpm.toml) | 消息数据链式配置及 ArkUI 列表／网格组件 |
| [构建入口](./Tools/build.zsh) | 安装后钩子、仓颉构建插件和 Hvigor |

可在本地包目录执行 `cjpm test` 验证语言逻辑。父仓 [**GitHub Actions**](https://docs.github.com/actions) 自动检查仓颉源数据，HAP 构建由配有授权工具链的 MacOS ARM64 runner 在 `main` 上手动触发。当前环境已通过本地包测试和安装钩子，HAP 仍缺少仓颉插件，设备运行待验。 [Workflow](../.github/workflows/harmony-native-demo-build.yml)

交互、持久化、平台差异和验证状态见 [App 骨架资产盘点](<./项目相关报告/HarmonyOS App 骨架资产盘点.md>)及 [Demo 逐路由对照](<./项目相关报告/HarmonyOS 路由对照表.md>)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
