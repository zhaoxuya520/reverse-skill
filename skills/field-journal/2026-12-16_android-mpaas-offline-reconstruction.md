# 2026-12-16 政务类 mPaaS APK 离线 1:1 交互复刻

## 场景分类

APK 逆向 / 资源还原 / 离线交互复刻

## 目标概述

基于用户提供的政务类 Android APK，还原核心页面视觉与交互，并将登录、申报和业务数据改为纯本地模拟。

## 完整执行链路

1. 对目标 APK 做哈希、`aapt dump badging` 与 ZIP 条目清单检查，确认是 mPaaS/Tesseract 动态容器。
2. 使用本机已存在的 apktool 3.0.3 解包，检查 Manifest、布局、字符串、首页 PageCache JSON 与模板资源。
3. 用 ADB 安装并启动原包；原生保护组件在模拟器中发生 `SIGSEGV`，确认无法依赖实机运行取得全部页面证据。
4. 从 `res/layout`、`res/mipmap-*` 和首页 `PageCache` 配置恢复登录、首页、五险一金、消息条、分类图标与底部导航。
5. 将原包素材和首页配置中列出的公开图片下载到本地，搭建无网络权限的原生 WebView 壳。
6. 用 HTML/CSS/JS 建立 hash 路由 SPA，实现引导、登录、五个主 Tab、搜索、服务详情、收藏和模拟申报。
7. 使用本机 JDK 17 + Gradle 8.7 + AGP 8.5.2 构建 APK，并修复中文路径、Gradle 离线缓存缺件与 Windows PowerShell 5 UTF-8 无 BOM 脚本问题。
8. 安装到模拟器，通过 ADB 点击、截图与 WebView 控制台日志验证完整流程。

## 踩坑记录

| 问题 | 原因 | 解决方案 |
|---|---|---|
| 原包启动后快速退出 | 原生保护组件在模拟器空指针崩溃，`rip=0` | 不修改保护逻辑，转入静态资源还原与独立复刻 |
| 页面首屏停在启动图 | 核心模块的 `navigate()` 调用了另一闭包中的 `render()` | 通过 `window.ZLB_RENDER` 注入统一重绘入口 |
| 首页搜索栏错位 | `<button>` 内嵌套 `<button>` 被浏览器自动修正 DOM | 外层改为 `div[role=button]`，内部搜索文案改为非按钮元素 |
| Windows PowerShell 5 脚本中文默认路径乱码 | 无 BOM 的 UTF-8 脚本被按 ANSI 解析 | 脚本保持 ASCII，用 Unicode 码点构造中文路径与文件名 |
| Gradle 不支持默认 JBR 25 | Gradle 8.7 不识别 class major 69 | 改用本机便携 JDK 17 |
| 中文项目路径被 AGP 拒绝 | Android Gradle Plugin 的 Windows 路径检查 | 在项目 Gradle 属性中开启非 ASCII 路径检查豁免 |

## 工具链发现

- 本机存在可复用的 JDK 17、Gradle 8.7、Android SDK 35 与 apktool 3.0.3；共享 tool-index 可能落后于实际安装状态，执行前应核对真实路径。
- 模拟器自带 `adb.exe`，适合在桌面抓图失败时直接做只读截屏与交互验证。
- `aapt.exe` / `apksigner.bat` 的旧式 Windows 包装对中文路径兼容性差，验证时可先复制到 ASCII 临时路径。
- WebView 壳加本地 SPA 适合快速复刻动态容器类 APK 的可见壳层与交互，不应伪装成对真实后端的还原。

## 关键代码/命令

```powershell
# 解包
java -jar apktool_3.0.3.jar d -f target.apk -o reference/apktool

# 构建（JDK 17）
$env:JAVA_HOME = "<jdk17>"
gradle.bat assembleDebug --no-daemon

# 安装并收集 WebView 错误
adb install -r dist/app.apk
adb logcat -d | Select-String "JS_ERROR|JS_REJECTION|ZLB_WEB"
```

## 对本包的改进建议

- 共享 tool-index 增加对“真实路径存在但未入 PATH”的提示与已知便携 JDK 检测。
- Windows 脚本统一采用 ASCII 源码或用 `pwsh` 启动，避免 PowerShell 5 的 UTF-8 无 BOM 解码问题。
- APK 重建场景可在报告中默认提示中文路径复制到 ASCII 临时目录后再调用 aapt/apksigner。

## 可复用的模式/脚本片段

- WebView 静态壳：`MainActivity` 提供状态栏、返回键、触觉桥接，资源置于 `assets/www`。
- hash 路由与数据层拆分：`data/core + pages + user flows + runtime`，避免单文件不可维护。
- 动态容器还原顺序：首页 PageCache JSON → 模块名/字段 → 本地素材 → 组件化页面。

## 进化动作

- [x] 新增本 pitfalls 记录
- [x] 更新 `_index.md`
- [ ] 更新 tool-index
- [ ] 更新 bootstrap-manifest
- [x] 已生成项目报告与 Mermaid 图

## 环境信息

- OS: Windows 10 x64
- Java: Corretto 17.0.16
- Gradle: 8.7
- Android Gradle Plugin: 8.5.2
- Android SDK: Platform 35 / Build-Tools 35.0.0
- 验证设备: Android 14 x86_64 模拟器，540×960，密度 240

## 脱敏说明

本记录未保留真实账号、密码、令牌、Cookie、手机号、产品名或私有内网地址；最终演示账号均为本地虚构数据。
