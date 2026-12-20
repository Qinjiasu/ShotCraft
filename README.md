# ShotCraft

**截图工坊 · 样机套壳 · 长图拼接 · 隐私标注 · 切片工坊**：`$0.99` 终身买断的本地离线截图工作室 iOS App（免费下载，$0.99 非消耗型内购解锁 Pro）。

| | |
|---|---|
| Bundle ID | `com.qgg.shotcraft` |
| SKU | `com-qgg-shotcraft` |
| 显示名称 | ShotCraft（zh-Hans 商店名 `ShotCraft - 截图工坊`） |
| 最低系统 | iOS 17.0（仅 iPhone 竖屏） |
| Swift | 5.0（Xcode 26 / `macos-15` runner，`SWIFT_STRICT_CONCURRENCY: minimal`） |
| 工程生成 | XcodeGen（`project.yml`） |
| Team ID | `A24PNS4YTS` |
| ASC App ID | `6849853395` |
| 内购 | `com.qgg.shotcraft.pro.lifetime`（ASC IAP ID `6849853820`，非消耗型 `$0.99` 终身买断，175 地区，家人共享） |
| 描述文件 | `ShotCraft AppStore`（`IOS_APP_STORE`，ID `4G47HYQ7HZ`，UUID `551a6a23-4dd3-4e87-9855-4f855d6b2b35`） |
| 支持邮箱 | gegesuiyuan@gmail.com |
| 常驻入口 | `https://x.com/Qgg1688` |
| 官网（Pages） | <https://qinjiasu.github.io/ShotCraft/> |

## 功能

- **📱 样机套壳（`MockupView`）**：`PhotosPicker` 单图选择 + 3 张内置代码绘制示例图（音乐 / 天气 / 订单，750×1624，打开首屏即可预览）；iPhone 16 Pro 钛金属框（含灵动岛）、Mac 极简窗口框、纯圆角卡片；6 渐变 + 6 纯色共 12 种背景、内边距（16–140）、圆角（0–80）、阴影强度（0–100%）滑杆；2400px 长边高清渲染，保存到相册（PHPhotoLibrary add-only，成功提示）或系统分享。
- **🧩 长图拼接（`StitchView`）**：`PhotosPicker` 多选；缩略图删除、上下/左右调序；竖向 / 横向拼接；间距（0–40）、底色（6 种）、圆角（0–48）调节；最长边 16000px、总面积 24MP 上限保护；高清导出至相册或分享。免费版最多 3 张，Pro 不限。
- **🪄 隐私标注（`AnnotateView`）**：在画布上手指拖拽绘制——马赛克（`CIFilter.pixellate` 真实像素化，`CIPixellate`）、纯黑 / 白遮盖条、高亮红框、荧光笔（平滑二次曲线）；撤销、二次确认清空；一键全图斜向 -30° 防盗水印（默认 `@Qgg1688`，文字 ≤ 40 字、透明度 5–60%、密度 1–5 档）；导出 / 分享。
- **✂️ 切片工坊（`SliceView`）**：`3×3` 九宫格 / `2×2` 四宫格 / `1×3` 横向三连 / `3×1` 竖向长切；虚线参考线实时预览与尺寸读量；一键切分；单张保存 / 分享；Pro 一键批量存入相册。
- **⚙️ 设置与付费墙（`SettingsSheet` / `ProPaywallView`）**：StoreKit 2 购买 / 恢复购买；出厂六件套（白天 / 夜晚 / 跟随系统、中英文实时切换、@Qgg1688 入口、反馈邮箱 `gegesuiyuan@gmail.com`、纯自愿推荐分享含 720×960 推荐图、去评分 `requestReview` + App Store 评分页）。
- **免费 vs Pro**：免费可用 iPhone / 圆角卡片样机 + 6 纯色背景、最多 3 张拼接、标注工具与默认水印、全部切片方式逐张保存；Pro（`$0.99` 终身）解锁 6 款渐变背景、Mac 样机、无限张拼接、水印自定义（文字 / 透明度 / 密度）与批量导出。
- **隐私**：零网络请求、零第三方 SDK、零账号；图片只在内存中处理；`PrivacyInfo.xcprivacy` 声明 UserDefaults（CA92.1）、不收集、不追踪；仅相册两项权限（`NSPhotoLibraryUsageDescription` / `NSPhotoLibraryAddUsageDescription`）；`ITSAppUsesNonExemptEncryption=false`。

## 构建

```bash
brew install xcodegen
cd ShotCraft
xcodegen generate
open ShotCraft.xcodeproj        # Signing & Capabilities 里选 Team A24PNS4YTS
```

静态自检（不需要 Xcode）：

```bash
python3 ../_checks/swiftcheck.py $(find Sources -name "*.swift")   # tree-sitter 语法：0 错误
python3 scripts/symbol_check.py                                    # 符号 / 本地化键交叉检查
python3 scripts/make_icon.py                                       # 重新生成 1024 图标
```

云端签名编译走 `Qinjiasu/ValuesCalc` 的 Actions（`scripts/release_all.sh` 已加入 `ShotCraft`：`com.qgg.shotcraft` / `ShotCraft AppStore` / `profiles/ShotCraft_AppStore.mobileprovision`，并固定构建号 `441`）。把 `scripts/APPS.txt` 改成 `ShotCraft` 推送即可，跑完复位为 `ValuesCalc`。

## 目录

| 路径 | 内容 |
|---|---|
| `Sources/ShotCraftApp.swift` | `@main`、环境注入（Appearance / StoreManager / ToastCenter） |
| `Sources/Support/` | `Theme`、`Appearance`、`L10n`、`ColorHex`、`Haptics`、`AppLinks`、`ImageUtil`、`SampleArt` |
| `Sources/Services/` | `StoreManager`（StoreKit 2）、`PhotoSaver`（PHPhotoLibrary） |
| `Sources/Models/` | `MockupModels`、`StitchModels`、`AnnotateModels`、`SliceModels`、`SharePosterRenderer`（各含渲染器） |
| `Sources/Views/` | `ContentView`、`MockupView`、`StitchView`、`AnnotateView`、`SliceView`、`SettingsSheet`、`ProPaywallView`、`Components` |
| `Resources/` | `Info.plist`、`PrivacyInfo.xcprivacy`、`Assets.xcassets`（AppIcon / AccentColor）、`en.lproj` / `zh-Hans.lproj` |
| `docs/` | GitHub Pages 三页（`index.html` / `privacy-policy.html` / `support.html`）+ `icon.png` + `.nojekyll` |
| `scripts/` | `make_icon.py`、`symbol_check.py` |
