# <span id="前言">原生 HarmonyOS 仓颉 Demo</span>

[![HarmonyOS · Cangjie](https://img.shields.io/badge/HarmonyOS-Cangjie-2267b2)](./entry)
[![HarmonyOS 最低兼容 SDK](https://img.shields.io/badge/dynamic/json?url=https://raw.githubusercontent.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/main/build-profile.json5&query=%24.app.products%5B0%5D.compatibleSdkVersion&label=min%20SDK&color=0f766e)](./build-profile.json5)
[![设备类型](https://img.shields.io/badge/dynamic/json?url=https://raw.githubusercontent.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/main/entry/src/main/module.json5&query=%24.module.deviceTypes%5B*%5D&label=devices&color=0369a1)](./entry/src/main/module.json5)
[![仓颉编译器](https://img.shields.io/badge/dynamic/toml?url=https://raw.githubusercontent.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/main/entry/cjpm.toml&query=%24.package.cjc-version&label=cjc&color=6554b9)](./entry/cjpm.toml)
[![CI · main](https://img.shields.io/github/actions/workflow/status/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/native-harmonyos-build.yml?branch=main&label=CI&logo=githubactions&logoColor=white)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/actions/workflows/native-harmonyos-build.yml?query=branch%3Amain)<br>
[![GitHub Stars](https://img.shields.io/github/stars/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?style=flat&logo=github&logoColor=white&color=a66c00)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo)
[![GitHub Forks](https://img.shields.io/github/forks/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?style=flat&color=2563a9)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/forks)
[![未关闭的 Issue](https://img.shields.io/github/issues/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?color=c05621)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/issues)
[![开放的 PR](https://img.shields.io/github/issues-pr/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?label=PRs&color=6554b9)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/pulls)
[![最近提交](https://img.shields.io/github/last-commit/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?color=b43671)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/commits/main/)
[![GitHub 按代码字节统计的主要语言占比](https://img.shields.io/github/languages/top/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?color=0f766e)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo)
[![GitHub 统计的代码大小](https://img.shields.io/github/languages/code-size/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo?color=0369a1)](https://github.com/JobsKits/JobsHarmonyOSCangjieBaseConfigDemo/tree/main)

![Jobs出品，必属精品](https://picsum.photos/1500/400)

[toc]

---

原生 [**HarmonyOS**](https://developer.huawei.com/consumer/cn/harmonyos/) 功能实验室，使用 [**仓颉**](https://developer.huawei.com/consumer/cn/cangjie)、ArkUI 和 Stage 应用模型。应用包名为 `com.jobs.harmonyos.cangjie`。工程自带源码、资源和本地 CJPM 包，可单独复制。功能目录承接 <u>[**Swift**](https://www.swift.org/)</u> UIKit 资产盘点。

首页 Demo 按 Section 整理，每组的实际入口、路由及源文件见[Demo 分组导航](<entry/src/main/cangjie/Sections/README.md>)。

从首页 → 数据库 → [**JobsMobileDB**](./entry/src/main/cangjie/Sections/database/README.md) 进入离线消息演示。[本地库](./JobsByHarmonyPackages/JobsMobileDB/README.md)提供读写和回执接口。先写入 1,000 条，再离线发送一条。重新打开应用核对待发送为 1，点击「重复确认」后应为已发送 1、待发送 0。本地依赖安装和两种架构的原生链接检查通过。缺少仓颉编译器和构建插件，宿主编译和运行待验。[验证记录](./项目相关报告/JobsMobileDB/verification.json)

## 一、构建和运行 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在支持仓颉并已配置获授权插件的 [**DevEco Studio**](https://developer.huawei.com/consumer/cn/deveco-studio/) 中打开此目录，选择 `entry` 模块。编译和目标 SDK 由当前 DevEco 工具链决定。最低运行系统仍为 HarmonyOS 6.1.1（API 24），CJPM 声明的最低仓颉编译器为 1.1.0。目标 ABI 包括 `arm64-v8a` 和 `x86_64`。 [华为仓颉体验版说明](https://developer.huawei.com/consumer/cn/forum/topic/0201221222503885537?fid=0104164651529951067)

```bash
zsh Scripts/build.zsh
```

MacOS 的「从终端运行项目」使用同一构建入口。脚本按 SDK 清单的 API 和版本选择本机已安装的最新完整工具链，亦可用 `JOBS_HARMONY_CLT_HOME` 指定 DevEco Studio 或 CLT。仓颉组件按自身清单独立选版，检查当前架构的编译器、CJPM 和构建插件。可用 `DEVECO_CANGJIE_PATH` 指定 SDK、用 `CANGJIE_BUILD_SUPPORT_PATH` 指定插件。自动发现兼容 `~/.cangjie-sdk` 的版本目录和 `~/Library/Caches/JobsSoftwareEnvironments/HarmonyOS/Cangjie/` 下的旧缓存，新归档按宿主架构缓存。

缺少 `@ohos/cangjie-build-support` 时，提供与选定工具链和宿主架构配套的仓颉 SDK ZIP。在线来源用 `CANGJIE_SDK_ARCHIVE_URL` 指定 SDL 镜像中的归档地址。本地来源用 `CANGJIE_SDK_ARCHIVE` 指定获授权的 SDK ZIP，或包含对应 SDK ZIP 的 DevEco 仓颉插件包。两种方式均通过 `CANGJIE_SDK_SHA256` 提供从可信渠道核实的原始归档摘要。摘要、宿主架构和 SDK 内容通过预检后，脚本安装到用户缓存，同一次调用继续构建。 [**SDL** 镜像目录](https://libsdl.org/harmonyos-devtools/)

未提供归档时，脚本查询 SDL 镜像目录并报告缺少的制品或校验信息。当前镜像只列出常规命令行工具，仓颉 SDK 和插件仍需要配套的获授权归档。设备调试由 DevEco Studio 配置与目标设备相匹配的签名。 [华为仓颉插件获取与配套版本说明](https://developer.huawei.com/consumer/cn/forum/topic/0201221222503885537?fid=0104164651529951067)

`ohpm install` 执行 `hooks.postInstall`，验证本地 CJPM 包、目录、文案资源和仓颉目录数据的一致性。修改 [分组目录](./entry/src/main/cangjie/Sections/README.md) 中的 `catalog.json` 后，运行 `node Scripts/postinstall.mjs --write-catalog` 同步随包目录资源和仓颉目录数据。日常构建只读取和校验。

## 二、本地模块及回归 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

| 目录 | 用途 |
| --- | --- |
| [Stage 入口](./entry/src/main/cangjie/main_ability.cj) | 初始化 UIAbility 并加载原生仓颉页面 |
| [仓颉 UI](./entry/src/main/cangjie/index.cj) | 功能实验室、目录、搜索、功能详情 |
| [本地 jobsdemocore 包](./JobsByHarmonyPackages/jobsdemocore/cjpm.toml) | CJPM 相对路径依赖，管理搜索、倒计时及文本统计 |
| [本地 jobsadvancedmessages 包](./JobsByHarmonyPackages/jobsadvancedmessages/cjpm.toml) | 消息数据链式配置及 ArkUI 列表／网格组件 |
| [构建入口](./Scripts/build.zsh) | 安装后钩子、仓颉构建插件和 Hvigor |
| [工程脚本](./Scripts/README.md) | 项目级 Skills 与开发工具 |

可在本地包目录执行 `cjpm test` 验证语言逻辑。本仓 [**GitHub Actions**](https://docs.github.com/actions) 自动检查源数据。选择 `main` 手动启动并勾选 `cangjie_hap` 时，在具有授权 SDK 的 MacOS ARM64 runner 构建 HAP。 [本仓 Workflow](./.github/workflows/native-harmonyos-build.yml)

交互、持久化、平台差异和验证状态见 [App 骨架资产盘点](<./项目相关报告/HarmonyOS App 骨架资产盘点.md>)及 [Demo 逐路由对照](<./项目相关报告/HarmonyOS 路由对照表.md>)。

## 三、<span id="websocket-chat">WebSocket 局域网联调</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在 Mac 打开 [WebSocket 终端工具](https://github.com/JobsKits/JobsOCBaseConfigDemo/tree/main/tools/%E3%80%90MacOS%E3%80%91websocket_chat.command)，找到本轮显示的 `ws://IPv4:端口`。在 App 中搜索「WebSocket」，打开「WebSocket 双向通信」。地址初始为 `ws://192.168.1.15:8765`，实际地址不同时直接修改。点击「连接」后即可与电脑终端双向发送文本，点击「断开」结束本轮。

仓颉页面内的聊天界面使用随包 ArkWeb 资源。通过鸿蒙真机或模拟器联调时，填写目标设备可访问的 Mac 地址。 [聊天资源](./entry/src/main/resources/rawfile/websocket-chat.html) [App 实现](./entry/src/main/cangjie/lan_chat_page.cj)

## 四、<span id="automated-inspection">自动巡检</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在支持仓颉的 DevEco Studio 启动模拟器，或连接已开启设备调试的真机。用已授权仓颉工具链构建并安装目标签名的调试 HAP，随后确认 `hdc list targets` 能列出设备。

在工程根运行下面的命令。只有一个在线目标时可直接选择，多个目标通过 `--device` 指定。运行时确认后启动本工程 App，检查可见界面并保存步骤、截图与结果 JSON。 [巡检脚本与参数](./Scripts/【MacOS】🧪设备巡检.command/README.md)

```bash
./Scripts/【MacOS】🧪设备巡检.command/【MacOS】🧪设备巡检.command
```

## 九宫格与朋友圈 <a href="#前言">🔼</a> <a href="#🔚">🔽</a>

「基础功能与导航容器 → 九宫格」默认进入编辑模式，点「完成编辑」切换为浏览。「一些常见功能模块页面 → 朋友圈」用同一组件展示静态图、动图和开屏原始视频。示例状态保留在当前页。 「相机」通过系统图库选择器打开拍摄入口，图片可双指缩放，也可通过预览工具栏放大。 [Cangjie Demo](./entry/src/main/cangjie/grid_lab.cj) · [独立模块](./JobsByHarmonyPackages/jobsmediagrid/cjpm.toml)

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
