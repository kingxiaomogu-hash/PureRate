# PureRate · 极简纯白实时汇率换算

一款专为 macOS 设计的纯白极简风格实时国际汇率换算桌面软件（原生 SwiftUI 构建，体积仅约 3.4 MB）。

## ✨ 功能特性

- **纯白极简设计**：强制浅色纯白主题，圆角瓷白卡片、等宽数字排版，搭配专属定制 macOS 陶瓷磨砂质感图标。
- **实时国际汇率（多源自动容灾）**：
  - 自动接入 `open.er-api.com`、`jsDelivr Global FX CDN`、`api.frankfurter.dev (ECB)` 三大免 Key 国际数据源。
  - 启动自动拉取、每分钟定时更新，支持 `⌘R` 手动刷新与本地缓存秒开。
- **高效换算体验**：
  - 支持 34+ 国际主流币种，支持按币种代码 / 中文 / 英文即时搜索。
  - 支持四则运算输入（如 `100+25*4`、`300÷2`）、一键快捷金额、互换币种（`⇧⌘S`）、一键复制结果（`⇧⌘C`）。
  - 内置近 14 日汇率走势图与多币种同步换算看板。

## 📦 下载安装

从 [Releases](../../releases) 或 `dist/` 目录下载 `PureRate-1.0.0.dmg`（或 `币种换算.dmg`），双击打开并将 `PureRate.app` 拖入 `Applications` 文件夹即可使用。

> 适用系统：macOS 14.0+ (Apple Silicon)

## 🛠 本地构建

```bash
# 运行单元测试
swiftc -parse-as-library \
  Sources/Models/Currency.swift \
  Sources/Models/ExchangeModels.swift \
  Sources/Services/RateCalculator.swift \
  Sources/Services/ExchangeRateService.swift \
  Tests/PureRateTests.swift \
  -o /tmp/purerate_tests && /tmp/purerate_tests

# 编译 PureRate.app 并打包 DMG
./Scripts/build_dmg.sh
```
