# **HarmonyOS**@[**仓颉**](https://developer.huawei.com/consumer/cn/cangjie)<font color=red>靶场项目</font>蓝皮书📘

[![HarmonyOS · Cangjie](https://img.shields.io/badge/HarmonyOS-Cangjie-2267b2)](./entry) [![HarmonyOS 最低兼容 SDK](https://img.shields.io/badge/dynamic/json?url=https://raw.githubusercontent.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/main/build-profile.json5&query=%24.app.products%5B0%5D.compatibleSdkVersion&label=min%20SDK&color=0f766e)](./build-profile.json5) [![设备类型](https://img.shields.io/badge/dynamic/json?url=https://raw.githubusercontent.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/main/entry/src/main/module.json5&query=%24.module.deviceTypes%5B*%5D&label=devices&color=0369a1)](./entry/src/main/module.json5) [![仓颉编译器](https://img.shields.io/badge/dynamic/toml?url=https://raw.githubusercontent.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/main/entry/cjpm.toml&query=%24.package.cjc-version&label=cjc&color=6554b9)](./entry/cjpm.toml) [![CI · main](https://img.shields.io/github/actions/workflow/status/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/native-harmonyos-build.yml?branch=main&label=CI&logo=githubactions&logoColor=white)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/actions/workflows/native-harmonyos-build.yml?query=branch%3Amain) [![GitHub Stars](https://img.shields.io/github/stars/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?style=flat&logo=github&logoColor=white&color=a66c00)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo) [![GitHub Forks](https://img.shields.io/github/forks/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?style=flat&color=2563a9)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/forks) [![未关闭的 Issue](https://img.shields.io/github/issues/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?color=c05621)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/issues) [![开放的 PR](https://img.shields.io/github/issues-pr/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?label=PRs&color=6554b9)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/pulls) [![最近提交](https://img.shields.io/github/last-commit/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?color=b43671)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/commits/main/) [![GitHub 按代码字节统计的主要语言占比](https://img.shields.io/github/languages/top/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?color=0f766e)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo) [![GitHub 统计的代码大小](https://img.shields.io/github/languages/code-size/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?color=0369a1)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/tree/main)

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、构建和运行](#build)
- [二、模块依赖与页面分发](#architecture)
  - [2.1、从应用入口到本地组件](#modules)
  - [2.2、目录与页面分发](#routing)
- [三、功能实验室](#guide)
  - [3.1、首页、搜索与设置](#home)
  - [3.2、按功能找示例](#examples)
  - [3.3、九宫格与朋友圈](#media-grid)
  - [3.4、数据库与离线消息](#database)
- [四、WebSocket 局域网联调](#websocket-chat)
- [五、自动巡检与工程脚本](#automated-inspection)
  - [build.zsh](#jobs-toc-heading-13)
  - [postinstall.mjs](#jobs-toc-heading-14)
  - [【MacOS】🧪设备巡检.command](#jobs-toc-heading-15)
  - [ScriptsByAI.command](#jobs-toc-heading-16)
- [六、持续集成 GitHub Actions](#github-actions)
- [七、依赖与项目统计](#scale)
  - [7.1、工具链与直接依赖](#dependencies)
  - [7.2、代码规模](#code-size)
- [八、独立仓库与父仓引用](#repository)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

**JobsHarmonyOSCangjieBaseConfigDemo** 是 Jobs 维护的鸿蒙仓颉示例工程。可以对照原生页面、CJPM 包和本地库，分别练习界面状态、跨语言调用和设备调试。

这套原生 [**HarmonyOS**](https://developer.huawei.com/consumer/cn/harmonyos/) 功能实验室使用 [**仓颉**](https://developer.huawei.com/consumer/cn/cangjie)、ArkUI 和 Stage 应用模型。工程自带源码、资源和本地 CJPM 包，可单独复制。

无需安装仓颉 SDK 也可以先用 `node Scripts/postinstall.mjs` 校验目录和本地依赖。要在设备上体验倒计时、消息或九宫格，先完成[构建和签名](#build)。

首页 Demo 按 Section 整理，每组的实际入口、路由及源文件见[Demo 分组导航](<./entry/src/main/cangjie/Sections/README.md>)。

## 一、<span id="build">构建和运行</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- **应用入口**　在支持仓颉并已配置获授权插件的 [**DevEco Studio**](https://developer.huawei.com/consumer/cn/deveco-studio/) 中打开此目录，选择 `entry` 模块，应用包名为 `com.jobs.harmonyos.cangjie`。
- **工具链**　编译和目标 SDK 由当前 DevEco 工具链决定。CJPM 要求仓颉编译器 1.1.0 或以上。 [华为仓颉体验版说明](https://developer.huawei.com/consumer/cn/forum/topic/0201221222503885537?fid=0104164651529951067)
- **运行条件**　最低为 HarmonyOS 6.1.1（API 24），目标 ABI 包括 `arm64-v8a` 和 `x86_64`。

```bash
zsh Scripts/build.zsh
```

MacOS 的「从终端运行项目」使用同一[构建入口](./Scripts/build.zsh)。脚本按 SDK 清单的 API 和版本选择本机已安装的最新完整工具链，亦可用 `JOBS_HARMONY_CLT_HOME` 指定 DevEco Studio 或 CLT。仓颉组件按自身清单独立选版，检查当前架构的编译器、CJPM 和构建插件。可用 `DEVECO_CANGJIE_PATH` 指定 SDK、用 `CANGJIE_BUILD_SUPPORT_PATH` 指定插件。自动发现兼容 `~/.cangjie-sdk` 的版本目录和 `~/Library/Caches/JobsSoftwareEnvironments/HarmonyOS/Cangjie/` 下的旧缓存，新归档按宿主架构缓存。

缺少 `@ohos/cangjie-build-support` 时，提供与选定工具链和宿主架构配套的仓颉 SDK ZIP。在线来源用 `CANGJIE_SDK_ARCHIVE_URL` 指定 SDL 镜像中的归档地址。本地来源用 `CANGJIE_SDK_ARCHIVE` 指定获授权的 SDK ZIP，或包含对应 SDK ZIP 的 DevEco 仓颉插件包。两种方式均通过 `CANGJIE_SDK_SHA256` 提供从可信渠道核实的原始归档摘要。摘要、宿主架构和 SDK 内容通过预检后，脚本安装到用户缓存，同一次调用继续构建。 [**SDL** 镜像目录](https://libsdl.org/harmonyos-devtools/)

未提供归档时，脚本查询 SDL 镜像目录并报告缺少的制品或校验信息。若镜像只列出常规命令行工具，需另备配套的获授权仓颉 SDK 和插件归档。设备调试由 DevEco Studio 配置与目标设备相匹配的签名。 [华为仓颉插件获取与配套版本说明](https://developer.huawei.com/consumer/cn/forum/topic/0201221222503885537?fid=0104164651529951067)

`ohpm install` 执行 `hooks.postInstall`，验证本地 CJPM 包、目录、文案资源和仓颉目录数据的一致性。修改 [分组目录](./entry/src/main/cangjie/Sections/README.md) 中的 `catalog.json` 后，运行 `node Scripts/postinstall.mjs --write-catalog` 同步随包目录资源和仓颉目录数据。日常构建只读取和校验。

默认产品由[工程配置](./build-profile.json5)指定。构建未签名包时，输出在 `entry/build/default/outputs/default/entry-default-unsigned.hap`。要确认应用是否真正启动，请安装针对目标设备签名的调试包，再做[设备巡检](#automated-inspection)。

只验证基础逻辑时，在配好 CJPM 的环境进入 [jobsdemocore](./JobsByHarmonyPackages/jobsdemocore/) 运行 `cjpm test`，用例见 [demo_core_test.cj](./JobsByHarmonyPackages/jobsdemocore/src/demo_core_test.cj)。

## 二、<span id="architecture">模块依赖与页面分发</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 2.1、<span id="modules">从应用入口到本地组件</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[MainAbility](./entry/src/main/cangjie/main_ability.cj) 在窗口创建时登记系统配色和文件目录，随后加载 [EntryView](./entry/src/main/cangjie/index.cj)。宿主通过 [CJPM 清单](./entry/cjpm.toml)引用[基础逻辑](./JobsByHarmonyPackages/jobsdemocore/cjpm.toml)、[进阶消息](./JobsByHarmonyPackages/jobsadvancedmessages/cjpm.toml)和[媒体九宫格](./JobsByHarmonyPackages/jobsmediagrid/cjpm.toml)三个仓颉包，通过 [OHPM 清单](./entry/oh-package.json5)引入原生数据库模块。

```mermaid
flowchart TD
    A["main_ability.cj"] --> B["index.cj · EntryView"]
    B --> C["jobsdemocore · 文本与计时"]
    B --> D["jobsadvancedmessages · 消息"]
    B --> E["grid_lab.cj"] --> F["jobsmediagrid"]
    B --> G["mobile_database_lab.cj"] --> H[("libjmdb_demo.so / SQLite")]
    B --> I["lan_chat_page.cj"] --> J["ArkWeb · websocket-chat.html"] --> K["局域网 WebSocket 服务"]
```

### 2.2、<span id="routing">目录与页面分发</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[分组顺序](./entry/src/main/cangjie/Sections/order.json)与各组的 `catalog.json` 一起决定目录。调整顺序或入口后，按[构建说明](#build)同步两份生成文件。运行时 [DemoCatalog](./entry/src/main/cangjie/catalog_model.cj) 使用 [catalog_data.cj](./entry/src/main/cangjie/catalog_data.cj) 中的分组，按 ID 查询和搜索。

```mermaid
flowchart TD
    A["order.json + 分组 catalog.json"] --> B["postinstall.mjs · 显式生成"]
    B --> C["rawfile/catalog.json · 打包校验"]
    B --> D["catalog_data.cj"] --> E["catalog_model.cj · 查询和搜索"]
    E --> F["index.cj · 按路由 ID 选择页面"]
    F --> G["有子项 · 继续选择"]
    F --> H["已接入 · 示例页面"]
    F --> I["待移植 · 状态说明"]
```

## 三、<span id="guide">功能实验室</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

### 3.1、<span id="home">首页、搜索与设置</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

首次进入可跳过图片开屏，默认展开首组。右上菜单提供搜索、全部展开或收缩和设置。按标题、分组或控制器 ID 搜索，取消时恢复首页位置。长按条目管理置顶，从左上抽屉进入最近使用。主题默认跟随系统，点按设置行可切换白天或黑夜。

开屏默认 3 秒，`PersistentStorage` 保存主题、置顶、历史、最近使用和返回首页的收缩及滚动偏好。蓝色浮控打开世界时钟，长按原地松手可关闭，设置中可以恢复。悬浮位置只保留在当前会话。界面当前使用中文，应用内切换语言仍待移植。

### 3.2、<span id="examples">按功能找示例</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 入口 | 可以尝试的操作 | 实现范围 |
| --- | --- | --- |
| [倒计时按钮](./entry/src/main/cangjie/Sections/timers/README.md) | 开始 7 秒倒计时，暂停后继续或复位 | [index.cj](./entry/src/main/cangjie/index.cj) 使用原生 `TextTimer`，隐藏时暂停，退出路由重置 |
| [WebSocket 双向通信](./entry/src/main/cangjie/Sections/networking/README.md) | 连接局域网终端，收发文本 | [ArkWeb 宿主页](./entry/src/main/cangjie/lan_chat_page.cj)加载随包网页，具体步骤见[联调](#websocket-chat) |
| [普通文本和富文本的融合数据类型](./entry/src/main/cangjie/Sections/text/README.md) | 输入多行文字，观察实时字符、词与行数 | [文本统计](./JobsByHarmonyPackages/jobsdemocore/src/text_tools.cj)处理纯文本，退出清空，富文本待移植 |
| [消息](./entry/src/main/cangjie/Sections/feature-pages/README.md) | 进入普通站内信查看详情，或在进阶面板切换列表和网格、置顶、勾选和删除 | [进阶消息组件](./JobsByHarmonyPackages/jobsadvancedmessages/src/arkui/advanced_messages.cj)使用本地数据，关闭面板后释放选择和改动 |

部分平台专属示例仅保留导航入口。

### 3.3、<span id="media-grid">九宫格与朋友圈</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

「基础功能与导航容器 → 九宫格」默认进入编辑模式，点「完成编辑」切换为浏览。「一些常见功能模块页面 → 朋友圈」用同一组件展示静态图、动图和开屏原始视频。示例状态保留在当前页。 「相机」通过系统图库选择器打开拍摄入口，图片可双指缩放，也可通过预览工具栏放大。 [Cangjie Demo](./entry/src/main/cangjie/grid_lab.cj) · [独立模块](./JobsByHarmonyPackages/jobsmediagrid/cjpm.toml)

### 3.4、<span id="database">数据库与离线消息</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

原目录中的 Core Data、FMDB、Realm、WCDB 和 ObjectBox 仍待移植。[mobile_database_lab.cj](./entry/src/main/cangjie/mobile_database_lab.cj) 通过 `jmdb_demo_run` 调用原生库，再由 `jmdb_demo_release` 释放结果。两种架构的链接检查与设备运行分开记录。

从首页 → 数据库 → [**JobsMobileDB**](./entry/src/main/cangjie/Sections/database/README.md) 进入离线消息演示。[本地库](./JobsByHarmonyPackages/JobsMobileDB/README.md)提供读写和回执接口。先写入 1,000 条，再离线发送一条。重新打开应用核对待发送为 1，点击「重复确认」后应为已发送 1、待发送 0。本地依赖安装和两种架构的原生链接检查通过。缺少仓颉编译器和构建插件，宿主编译和运行待验。[验证记录](./项目相关报告/JobsMobileDB/verification.json)

默认账号为 A，每页 50 条。切换到 B 可以检查账号隔离，确认清空只影响当前模拟账号。测速单独落库。演示使用 `JobsMobileDB 0.1.0-dev` 和 `SQLite 3.53.0`，请用样例数据。

## 四、<span id="websocket-chat">WebSocket 局域网联调</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 Mac 打开 [WebSocket 终端工具](https://github.com/JobsKits/JobsOCBaseConfigDemo/blob/main/Scripts/tools/【MacOS】websocket_chat.command/README.md)，找到本轮显示的 `ws://IPv4:端口`。在 App 中搜索「WebSocket」，打开「WebSocket 双向通信」。地址初始为 `ws://192.168.1.15:8765`，实际地址不同时直接修改。点击「连接」后即可与电脑终端双向发送文本，点击「断开」结束本轮。

仓颉页面内的聊天界面使用随包 ArkWeb 资源。通过鸿蒙真机或模拟器联调时，填写目标设备可访问的 Mac 地址。 [聊天资源](./entry/src/main/resources/rawfile/websocket-chat.html) [App 实现](./entry/src/main/cangjie/lan_chat_page.cj)

用一条短消息验证两个方向。先看终端能否收到手机发出的文本，再从终端回复，并在页面查看接收记录。连接失败时先核对端口、局域网可达性和系统权限。地址和聊天记录仅在本页有效，离开后释放连接。

## 五、<span id="automated-inspection">自动巡检与工程脚本</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[工程脚本](./Scripts/README.md)提供设备巡检和开发工具的使用说明。

### <span id="jobs-toc-heading-13" data-jobs-toc="v2">[build.zsh](./Scripts/build.zsh)</span><!-- jobs-toc:heading-end -->

> **目的**　用本机工具链构建调试 HAP。

- 按[构建说明](#build)选择工具链，核实仓颉 SDK、插件和宿主架构，通过 OHPM 安装本地包。
- 安装后检查通过后，Hvigor 为默认产品的 `entry` 模块执行 `assembleHap`。

### <span id="jobs-toc-heading-14" data-jobs-toc="v2">[postinstall.mjs](./Scripts/postinstall.mjs)</span><!-- jobs-toc:heading-end -->

> **目的**　核对本地依赖、目录、文案和随包资源。

- OHPM 自动调用此检查。也可独立运行，校验分组顺序、仓颉目录数据及原生函数绑定。
- 只有显式传入 `--write-catalog` 才会改写目录资源和仓颉生成文件。

### <span id="jobs-toc-heading-15" data-jobs-toc="v2">[【MacOS】🧪设备巡检.command](./Scripts/【MacOS】🧪设备巡检.command/【MacOS】🧪设备巡检.command)</span><!-- jobs-toc:heading-end -->

> **目的**　确认已安装的应用能启动并绘制界面。

- 在支持仓颉的 DevEco Studio 启动模拟器，或连接已开启设备调试的真机。用已授权仓颉工具链构建并安装目标签名的调试 HAP，随后确认 `hdc list targets` 能列出设备。
- 在工程根运行下面的命令。只有一个在线目标时自动选择，多个目标通过 `--device` 指定。
- 运行时确认后启动本工程 App，检查可见界面并保存步骤、截图与结果 JSON。 [巡检脚本与参数](./Scripts/【MacOS】🧪设备巡检.command/README.md)
- 默认把截图、界面树、启动输出和 `result.json` 放到独立的系统临时目录。可用 `--output-dir` 指定已有父目录，应用数据会保留。各 Demo 的交互和网络请求需单独验证。

```bash
./Scripts/【MacOS】🧪设备巡检.command/【MacOS】🧪设备巡检.command
```

### <span id="jobs-toc-heading-16" data-jobs-toc="v2">[ScriptsByAI.command](./Scripts/ScriptsByAI.command/ScriptsByAI.command)</span><!-- jobs-toc:heading-end -->

> **目的**　为当前工程同步开发规则。构建应用可以跳过这一步。

- 查看[安装清单](./Scripts/ScriptsByAI.command/README.md)，回车继续，`Ctrl+C` 取消。自动化运行可传 `--yes`。
- 检查 Node.js 22.20 及以上、npx、Skills CLI 和 Git，再通过 npm 与 GitHub 联网取包。
- 结果写入本工程的 `.agents/skills/` 和 `skills-lock.json`，失败时按终端提示查看临时日志。

## 六、<span id="github-actions">持续集成 [**GitHub Actions**](https://docs.github.com/actions)</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[工作流定义](./.github/workflows/native-harmonyos-build.yml) · [运行记录与制品](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/actions/workflows/native-harmonyos-build.yml)

向 `main` 推送、提交目标为 `main` 的拉取请求或在 Actions 页手动运行时触发。同一引用上有新运行时取消未完成的旧运行。 **默认只检查源文件和构建输入。**

要生成 HAP，在运行页选择 `main` 并勾选 `cangjie_hap`。源文件检查通过后，工作流才会请求带有 `self-hosted`、`macOS`、`ARM64` 和 `harmonyos-cangjie` 标签且已配好授权 SDK 的执行机。

| 阶段 | 做什么 |
| --- | --- |
| `cangjie-source` | Ubuntu 24.04 和 Node.js 22 执行 `node Scripts/postinstall.mjs`，核对本地包、目录、资源和生成代码 |
| `cangjie-hap` | 使用 Temurin JDK 17，执行 `zsh Scripts/build.zsh`，安装依赖并生成未签名 HAP |
| 检查安装包 | 校验 ZIP、包名 `com.jobs.harmonyos.cangjie`、ARM64 入口动态库的 ELF 头，逐字节比对目录和聊天网页 |
| 下载 | `jobs-native-harmonyos-cangjie-unsigned-hap` 提供安装包，`jobs-native-harmonyos-cangjie-logs` 提供构建日志和包内容清单 |

制品保留 7 天。构建任务失败时也会尝试上传已有日志。自动检查不包含设备签名、安装或交互。若只看到源文件检查成功，请先确认 HAP 任务是否被跳过。设备检查见[自动巡检](#automated-inspection)。

## 七、<span id="scale">依赖与项目统计</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

截至 2026-12-19，[随包目录](./entry/src/main/resources/rawfile/catalog.json)含 19 组、171 个路由 ID（146 个一级入口、25 个二级入口），包括 6 个子目录。倒计时和 WebSocket 已接入。文本、消息、九宫格、朋友圈和离线消息提供部分功能，其余 158 项待移植。

### 7.1、<span id="dependencies">工具链与直接依赖</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

[工程模型](./hvigor/hvigor-config.json5)声明 6.1.1，[entry 锁文件](./entry/oh-package-lock.json5)已入库。按 2026-12-19 的[OHPM 清单](./entry/oh-package.json5)和 [CJPM 清单](./entry/cjpm.toml)，应用直接引用一个本地 HAR 与三个本地仓颉包，均随源码交付。JobsMobileDB 为 `0.1.0-dev`，其余本地包为 `1.0.0`。调用关系见[模块依赖图](#modules)。

原生数据库随附[许可文件](./JobsByHarmonyPackages/JobsMobileDB/LICENSE)与[第三方声明](./JobsByHarmonyPackages/JobsMobileDB/ThirdPartyNotices.txt)。本仓交付客户端和演示数据，未包含可部署后端。

### 7.2、<span id="code-size">代码规模</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

> 应用和组件包含仓颉源码、ArkTS、原生桥接、类型声明及随包网页。

| 分类 | 文件数 | 行数 | 行数占比 |
| --- | ---: | ---: | ---: |
| 业务和组件 | 22 | 3557 | 72.39% |
| 独立测试 | 1 | 61 | 1.24% |
| 配置与脚本 | 25 | 1296 | 26.37% |

```mermaid
pie showData
    title 代码行数分布
    "业务和组件" : 3557
    "独立测试" : 61
    "配置与脚本" : 1296
```

## 八、<span id="repository">独立仓库与父仓引用</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

可以独立克隆本仓，也可以从 [JobsBaseConfig](https://github.com/JobsKits/JobsBaseConfig) 检出父仓锁定的版本。[父仓登记](https://github.com/JobsKits/JobsBaseConfig/blob/main/.gitmodules)使用 `path` 指定本地目录，`url` 指定实际仓库。父仓记录的提交决定默认检出版本，`branch` 指明跟踪分支。

```ini
[submodule "JobsBaseConfig@JobsHarmonyOSCangjieBaseConfigDemo"]
	path = JobsBaseConfig@JobsHarmonyOSCangjieBaseConfigDemo
	url = https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo
	branch = main
```

| 父仓 | 按登记解析的子仓 |
| --- | --- |
| [GitHub · JobsKits](https://github.com/JobsKits/JobsBaseConfig) | [JobsHarmonyOSCangjieBaseConfigDemo](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo) |
| [Gitee · JobsGo](https://gitee.com/JobsGo/JobsBaseConfig) | 同一 [GitHub 地址](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo)。另配的 [Gitee 子仓](https://gitee.com/JobsGo/jobs-harmony-oscangjie-base-config-demo) 使用不同仓名 |

从父仓取得固定版本时，需要能访问指定地址，且对应提交仍可获取。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
