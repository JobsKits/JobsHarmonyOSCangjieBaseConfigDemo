# <span id="前言">HarmonyOS 仓颉 App 骨架资产盘点</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

[toc]

---

2026-11-29 根据 [Swift UIKit App 骨架资产盘点](<../../JobsBaseConfig@JobsSwiftBaseConfigDemo/项目相关报告.md/App骨架功能盘点.md>) 核对。仓颉源码保留 18 个分组与 168 条导航路由，含 1 条已接入交互、2 条部分实现、6 条子目录、159 条待移植。 [逐路由对照](<./HarmonyOS 路由对照表.md>)

## 一、入口及状态 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 资产 | 行为、默认值和生命周期 | 实现 |
| --- | --- | --- |
| 工程与安装 | 原生仓颉 Stage 入口加载 ArkUI。OHPM 的 `hooks.postInstall` 校验 CJPM 本地依赖、随包资源与生成目录的一致性 | [Ability](../entry/src/main/cangjie/main_ability.cj)、[安装钩子](../Tools/postinstall.mjs) |
| 首页与返回 | 首组默认展开，可独立展开多个分组。搜索支持标题、说明和 Swift 控制器 ID。页面返回保留分组展开状态 | [首页](../entry/src/main/cangjie/index.cj)、[路由模型](../entry/src/main/cangjie/catalog_model.cj) |
| 会话状态 | 分组展开、搜索和页面状态在运行期保存。开屏、抽屉、主题、语言切换、置顶和最近项目持久化待移植 | [页面状态](../entry/src/main/cangjie/index.cj) |
| 本地模块 | 私有 CJPM 包管理搜索排序、倒计时、Unicode 文本统计及进阶消息组件，随 App 源码交付 | [基础包](../JobsByHarmonyPackages/jobsdemocore/cjpm.toml)、[消息包](../JobsByHarmonyPackages/jobsadvancedmessages/cjpm.toml)、[entry 依赖](../entry/cjpm.toml) |
| 资源 | 包内带原目录、文案和图片，仓颉目录从同一 JSON 生成。界面当前使用中文，图片资源保留供开屏移植 | [目录源码](../entry/src/main/cangjie/catalog_data.cj)、[资源](../entry/src/main/resources/rawfile/) |

## 二、Demo 移植边界 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 「倒计时按钮」使用原生 `TextTimer`，默认 7 秒。支持开始、暂停、继续和重置。隐藏时暂停，退出路由时恢复初始值。
- 「普通文本和富文本的融合数据类型」已接入纯文本输入及实时字符、词和行数统计，退出时清空。富文本处理待移植。
- 「消息」下分一般站内信和进阶系统消息。一般路径保留导航，进入后展示 20 条本地范例及详情。进阶以原生大尺寸 Sheet 打开，本地组件提供列表／网格、可选 Cell 与复选标记构建器、滑动操作、可关闭的长按菜单、置顶与批量删除确认。默认列表、关闭后释放选区和样本改动。列表用 ArkUI 原生侧滑接口，网格用 API 22 触摸事件定向判断。删除确认左侧为红底白字删除，右侧取消。源码及安装钩子已核对，ArkUI 编译、触摸行为和图标读屏仍待实机或模拟器验证。[消息组件](../JobsByHarmonyPackages/jobsadvancedmessages/src/arkui/advanced_messages.cj)
- 数据库、网络、其余控件与平台专有能力保留目录入口。待移植叶子显示现行状态。 [仓颉 Demo 页面](../entry/src/main/cangjie/index.cj)

「首页联动」子目录的第一条保留页签说明，第二条只显示标题。两条目的地仍登记为待移植。目录生成和校验通过。 [逐路由对照](<./HarmonyOS 路由对照表.md>)

## 三、验证记录 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 验证项 | 证据范围 |
| --- | --- |
| 本地逻辑 | macOS ARM64 仓颉 1.1.3 独立编译本地包，4 项单元测试及实际目录搜索回归通过。OHPM 安装和 postInstall 通过 |
| HAP | DevEco 命令行工具 6.1.1.280 缺少 `@ohos/cangjie-build-support`，Hvigor 在注册仓颉任务前失败。需要获授权的仓颉插件与完整目标 SDK。本机日志在 `build/LanguageSplitRegression/` |
| 运行 | HDC 无已连接设备，签名、安装和 ArkUI 界面待验 |
| GitHub Actions | 仓颉源数据检查与获授权 runner 的 HAP 作业已配置，远端待验。 [HarmonyOS Actions](../../.github/workflows/harmony-native-demo-build.yml) |

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
