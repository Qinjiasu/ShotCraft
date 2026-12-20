# ShotCraft · App Store Connect 建档速查（2026-12-20）

| 项 | 值 |
|---|---|
| App | ShotCraft（zh-Hans 展示名 `ShotCraft - 截图工坊`，en-US `ShotCraft: Screenshot Studio`） |
| Bundle ID | `com.qgg.shotcraft`（资源 `ZVBCMW237W`） |
| SKU | `com-qgg-shotcraft` |
| ASC App ID | `6849853395` |
| App Info ID | `9a0ef1cc-f99d-4b7d-909e-f6b27b247e11`（版本 `1.0.0` = `faa34fd9-e140-4281-8982-c6acc85685e9`） |
| 内购 | `com.qgg.shotcraft.pro.lifetime`（IAP ID `6849853820`，NON_CONSUMABLE，familySharable，`$0.99`，175 地区，zh-Hans + en-US 本地化） |
| 描述文件 | `ShotCraft AppStore`（`IOS_APP_STORE`，ID `4G47HYQ7HZ`，UUID `551a6a23-4dd3-4e87-9855-4f855d6b2b35`）→ `downloads/profiles/shotcraft.mobileprovision` |
| 构建 | **`1.0.0 (441)`**（`VALID`，build id `84eea6d7-252a-40e8-8326-1817fd15dab8`，Delivery UUID 同，`usesNonExemptEncryption=false`，Actions run `50633886343`，日志 `work/asc-shotcraft/build-50633886343.log`）。此前 run `50633232811` 编译错、run `50633404526` 缺图标被 409 拒，均已修复 |
| 价格 / 地区 | App 免费（$0.00，175/175 地区可用）；Pro 为 `$0.99` 非消耗型内购 |
| 分类 / 分级 / 权利 | PHOTO_AND_VIDEO（主）+ PRODUCTIVITY（次）；4+；`DOES_NOT_USE_THIRD_PARTY_CONTENT` |
| App Privacy | Data Not Collected（已 Publish） |
| App Compliance | Security Assessment：No → Active；AI Generated or Synthetic Content：No → Active（2026-12-20） |
| 元数据 | zh-Hans 名称/副标题/关键词 50/推广 78/描述 906 字符；en-US 关键词 93/推广 149/描述 2342 字符 |
| Pages | https://qinjiasu.github.io/ShotCraft/（index / privacy-policy / support / icon.png / .nojekyll） |

## 送审前还差
1. 用户真机实测 TestFlight `1.0.0 (441)` 并交回 2–3 张截图。
2. 上传 6.7" 截图（zh-Hans + en-US），补 IAP 审核截图（付费墙），把 build 441 与内购 `6849853820` 一并挂进 1.0.0 送审单提交。
3. 注意：免费版 / Pro 边界写在描述里；审核备注已写明本地离线、无网络、内购恢复购买与相册权限用途。
