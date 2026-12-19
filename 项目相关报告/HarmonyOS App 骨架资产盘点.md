# <span id="前言">HarmonyOS 仓颉 App 骨架资产盘点</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [一、入口及状态](#jobs-toc-heading-1)
- [二、Demo 移植边界](#jobs-toc-heading-2)
- [三、验证记录](#jobs-toc-heading-3)
- [九宫格与朋友圈](#media-grid-20261204)

</details>
<!-- jobs-toc:end -->

---

2026-12-12 主题配色。entry/src/main/cangjie/shell_palette.cj 集中明暗语义色，入口按 themeMode 与系统 ColorMode 选择，页面沿用 pageColor、cardColor、foreground、muted 和 separator。已逐项核对 5 组色值、原访问方法与系统模式条件。本机缺少鸿蒙仓颉工具链，HAP 构建待验。

2026-12-02 按 [Swift UIKit App 骨架资产盘点](<../../JobsBaseConfig@JobsSwiftBaseConfigDemo/项目相关报告.md/App骨架功能盘点.md>) 及 iOS 模拟器可见首页、设置与代表性页面核对。2026-12-15 目录有 19 个分组与 171 条导航路由，含 2 条已接入交互、5 条部分实现、6 条子目录、158 条待移植。 [逐路由对照](<./HarmonyOS 路由对照表.md>)

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">一、入口及状态 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 资产 | 行为、默认值和生命周期 | 实现 |
| --- | --- | --- |
| 首页 → 数据库 → [**JobsMobileDB**](../entry/src/main/cangjie/Sections/database/README.md) | 2026-12-15。默认 A，每页 50 条。账号独立持久化，切换和页码仅在当前页生效。后台执行读写，离页丢弃回调。重开、重复确认和回滚均核对数据。确认清空仅影响当前模拟账号，万条测速单独落库。 | [mobile_database_lab.cj](../entry/src/main/cangjie/mobile_database_lab.cj) · [**仓颉外部函数接口**](https://docs.cangjie-lang.cn/docs/1.0.5/tools/source_zh_cn/cmd-tools/cjpm_manual.html) · [本地库](../JobsByHarmonyPackages/JobsMobileDB/README.md) · [验证记录](./JobsMobileDB/verification.json)。依赖安装、171 个路由和双架构原生链接检查通过。缺少仓颉编译器及构建插件，整包与运行待验。 |
| 工程与安装 | 原生仓颉 Stage 入口加载 ArkUI。OHPM 的 `hooks.postInstall` 校验 CJPM 本地依赖、随包资源与生成目录的一致性 | [Ability](../entry/src/main/cangjie/main_ability.cj)、[安装钩子](../Scripts/postinstall.mjs) |
| MacOS 仓颉构建 | 右键「从终端运行项目」和命令行共用构建入口。编译 SDK、目标 API 和 Hvigor 插件随所选工具链，最低运行系统为 API 24。默认按清单探测已装工具链和仓颉组件。缺件时从已核实的 SDL 镜像归档或获授权本地归档补齐，核对 SHA-256、组件清单、插件入口、编译器和宿主架构。新归档按宿主架构缓存，已校验的旧缓存可复用。 | [构建入口](../Scripts/build.zsh)、[配置说明](../README.md) |
| 导航与首页目录 | 标志、主副标题、左侧抽屉入口及右侧功能菜单。菜单含搜索、全部展开／收缩和设置。首页为带序号、数量、状态、图标和分隔线的分组卡片。首组默认展开，分组展开状态属于当前会话。长按已登记的 Demo 可置顶，置顶和最近使用采用持久化存储。组顺序拖动待移植。 | [首页](../entry/src/main/cangjie/index.cj)、[路由模型](../entry/src/main/cangjie/catalog_model.cj) |
| 独占搜索 | 从功能菜单打开，隐藏首页目录、抽屉和浮控。空查询显示历史或占位，支持逐项删除和二次确认清空。根据现有组号显示匹配，支持检索组名、标题、说明和控制器 ID，匹配行使用强调色。取消时复用保存的首页滚动位置和展开状态。Swift 的逐关键词背景高亮待移植。 | [搜索](../entry/src/main/cangjie/index.cj)、[路由模型](../entry/src/main/cangjie/catalog_model.cj) |
| 抽屉 | 左上按钮或首页左边缘右滑进入，点击遮罩或系统返回关闭。提供最近使用、设置和关于。头像区使用项目标志。内容跟随模式切换及目录时间显示待移植。 | [抽屉](../entry/src/main/cangjie/index.cj) |
| 开屏和浮控 | 默认显示随包图片 3 秒，可跳过或在设置关闭下次开屏。蓝色时钟轻点进标题居中的世界时钟，原地长按 450 毫秒后松手直接关闭，设置中可恢复。拖动后吸附左右边缘，位置不持久化，拖回起点、取消或多指中断不会关闭。紫色长按控件和橙色旋转计时控件均在首页显示，旋转计时可暂停、继续，离开首页暂停计时。紫色按钮的进度环／音效待移植。 | [开屏与浮控](../entry/src/main/cangjie/index.cj) |
| 世界时钟 | 沿用 `@clock` 路由，系统时钟随页面挂载。首项为设备当前时间，其下是 UTC−12 到 UTC+14 的 37 个偏移，含控件支持的半小时和 45 分钟偏移。各项实时显示日期和 24 小时时分秒。按偏移标识，不绑定城市或推算夏令时，不写入最近使用。 | [世界时钟](../entry/src/main/cangjie/index.cj) |
| 设置与持久化 | 功能菜单和抽屉共用设置页，右上角留空。持久化下次开屏（开）、返回滚动位置（回顶部）、悬浮时间（开）、主题（跟随系统，点行循环白天／黑夜）、返回首页时收缩分组（开）及列表文字（尾部截断／多行显示）。刷新回顶部、抽屉模式、启动入口、销毁提示、开屏内容选择、应用语言及跑马灯待移植。系统外观通过 ArkUI `Environment` 订阅。 | [设置](../entry/src/main/cangjie/index.cj)、[Ability](../entry/src/main/cangjie/main_ability.cj) |
| 本地模块 | 私有 CJPM 包管理搜索排序、倒计时、Unicode 文本统计及进阶消息组件，随 App 源码交付 | [基础包](../JobsByHarmonyPackages/jobsdemocore/cjpm.toml)、[消息包](../JobsByHarmonyPackages/jobsadvancedmessages/cjpm.toml)、[entry 依赖](../entry/cjpm.toml) |
| 资源 | 包内带原目录、文案和图片，仓颉目录从同一 JSON 生成。界面当前使用中文，首页及抽屉使用项目标志，开屏读取随包图片。 | [目录源码](../entry/src/main/cangjie/catalog_data.cj)、[资源](../entry/src/main/resources/rawfile/) |
| WebSocket 双向通信 | 搜索「WebSocket」进入 `JobsWebSocketDemoVC`。可编辑指定服务器，默认 `ws://192.168.1.15:8765`，连接后收发纯文本。地址和消息只保留在本页，离开释放连接。使用仓颉 ArkUI 路由内装载随包 ArkWeb WebSocket 界面。 | [连接与页面](../entry/src/main/cangjie/lan_chat_page.cj) |
| 自动巡检 | 从工程根运行原生 .command 入口，默认由调用方选定在线目标。启动已安装 App，确认前台 UI 并输出步骤、截图、布局与结果。单次运行独立落盘。已用设备命令替身验证执行链和产物，实际设备待验。 | [巡检入口](../Scripts/【MacOS】🧪设备巡检.command/README.md) |

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">二、Demo 移植边界 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

- 「倒计时按钮」使用原生 `TextTimer`，默认 7 秒。支持开始、暂停、继续和重置。隐藏时暂停，退出路由时恢复初始值。
- 「普通文本和富文本的融合数据类型」已接入纯文本输入及实时字符、词和行数统计，退出时清空。富文本处理待移植。
- 「消息」下分一般站内信和进阶系统消息。一般路径保留导航，进入后展示 20 条本地范例及详情。进阶以原生大尺寸 Sheet 打开，本地组件提供列表／网格、可选 Cell 与复选标记构建器、滑动操作、可关闭的长按菜单、置顶与批量删除确认。默认列表、关闭后释放选区和样本改动。列表用 ArkUI 原生侧滑接口，网格用 API 22 触摸事件定向判断。删除确认左侧为红底白字删除，右侧取消。源码及安装钩子已核对，ArkUI 编译、触摸行为和图标读屏仍待实机或模拟器验证。[消息组件](../JobsByHarmonyPackages/jobsadvancedmessages/src/arkui/advanced_messages.cj)
- 除已接入的 WebSocket 页面外，原有五个数据库入口、其它网络示例、其余控件与平台专有能力保留目录入口。待移植叶子显示现行状态。 [仓颉 Demo 页面](../entry/src/main/cangjie/index.cj)

「首页联动」子目录的第一条保留页签说明，第二条只显示标题。两条目的地仍登记为待移植。目录生成和校验通过。 [逐路由对照](<./HarmonyOS 路由对照表.md>)

## <span id="jobs-toc-heading-3" data-jobs-toc="v2">三、验证记录 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

| 验证项 | 证据范围 |
| --- | --- |
| 2026-12-13 首页时钟 | 本地包、170 个 Demo 路由、翻译和资源检查通过。API 26 构建预检未找到仓颉 SDK 和 `@ohos/cangjie-build-support`，SDL 镜像未列出配套制品。仓颉源码编译、HAP、手势、时差和设置恢复待设备验证。 |
| 2026-12-01 WebSocket、巡检与本仓 CI | 本地安装钩子验证聊天资源。以 Node DOM 夹具执行随包脚本，和原 Dart 终端互发 UTF-8 并断开。缺少授权仓颉构建插件，HAP 和设备 UI 待验。巡检已通过 HDC 隔离夹具，覆盖成功、无效截图及多目标分流。本仓 workflow 通过 actionlint。 |
| 本地逻辑 | macOS ARM64 仓颉 1.1.3 独立编译本地包，4 项单元测试及实际目录搜索回归通过。OHPM 安装和 postInstall 通过 |
| 2026-12-02 仓颉 SDK 自动准备 | MacOS ARM64 隔离验证通过，覆盖归档解包、缓存复用、并发发布、摘要／架构／组件异常、网络短暂失败后自动恢复、HTTP 403 停止、下载和等待期间的 Ctrl+C 清理。以夹具核对预检通过后按顺序调用 OHPM 和 Hvigor。本机实测 SDL 镜像缺仓颉制品时停止构建。 |
| 2026-12-02 动态选择鸿蒙工具链 | `Scripts/build.zsh` 按清单选择本机最新完整鸿蒙工具链。保留 API 24 作为最低运行系统，编译和目标 SDK 随所选工具链。隔离工程实测自动选择 DevEco Studio 的 API 26，显式 CLT 仍可选择 API 24。仓颉组件独立选版、旧缓存复用和 OHPM／Hvigor 调度通过隔离夹具。 |
| 2026-12-02 仓颉界面 | 首页、抽屉、搜索、设置与浮控已更新到仓颉源码。目录与行级状态核对、`node Scripts/postinstall.mjs`、`git diff --check` 通过。HAP、实屏、手势、键盘、主题与偏好重启实测待验。 |
| HAP | 本机普通 CLT 和 DevEco Studio 均缺少仓颉编译器组件及 `@ohos/cangjie-build-support`，SDL 镜像未列出配套仓颉 SDK 归档。真实插件补齐、HAP 构建和设备运行待验。此前失败日志在 `build/LanguageSplitRegression/` |
| 运行 | 鸿蒙模拟器已用于同轮 ArkTS 检查。仓颉待构建 HAP 后验签名、安装及 ArkUI 实屏。 |
| GitHub Actions | 仓颉源数据检查与获授权 runner 的 HAP 作业已配置，远端待验。 [HarmonyOS Actions](../.github/workflows/native-harmonyos-build.yml) |

## <span id="media-grid-20261204">九宫格与朋友圈</span> <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

| 资产 | 入口、状态及验证 | 代码 |
| --- | --- | --- |
| 九宫格编辑与浏览 | 「基础功能与导航容器 → 九宫格」。打开含静态图、动图、开屏视频三项，默认编辑，可切换到浏览。最多九项，编辑状态在尾部补添加项。增删和顺序属于当前页，关闭即释放。「相机」通过图库选择器启用拍摄能力，图片通过双指手势或工具栏缩放。本地依赖、目录生成和资源校验通过；DevEco 缺少与当前架构匹配的仓颉 SDK 和构建插件，HAP 与设备行为待验。 | [Demo](../entry/src/main/cangjie/grid_lab.cj) · [模块](../JobsByHarmonyPackages/jobsmediagrid/cjpm.toml) |
| 朋友圈 | 「一些常见功能模块页面 → 朋友圈」。共用九宫格只读模式，视频默认静音。正文展开、点赞和评论为当次打开的示例状态，关页释放。本地依赖、目录生成和资源校验通过；DevEco 缺少与当前架构匹配的仓颉 SDK 和构建插件，HAP 与设备行为待验。 | [Demo](../entry/src/main/cangjie/grid_lab.cj) |



当前源码按首页 Section 整理。19 个原有分组的路由 ID、排序、初始值、偏好键和页面打开／退出方式沿用现有实现。具体 Demo 与跨组共享源码见[分组源码导航](<../entry/src/main/cangjie/Sections/README.md>)。

各 Section 的目录数据与打包资源一致，安装后检查验证 171 项 Demo 条目、翻译与资源。改造生成链后，以同一数据重新生成的 Cangjie 目录源码与随包目录逐字节一致。HAP 编译和设备运行待验。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
