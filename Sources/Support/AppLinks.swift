import Foundation

/// 应用里所有对外的地址，集中一处，方便核对。
enum AppLinks {
    static let xProfile = "https://x.com/Qgg1688"
    static let site = "https://qinjiasu.github.io/ShotCraft/"
    static let privacy = "https://qinjiasu.github.io/ShotCraft/privacy-policy.html"
    static let support = "https://qinjiasu.github.io/ShotCraft/support.html"
    static let mail = "gegesuiyuan@gmail.com"

    /// App Store 上的数字 ID（App Store Connect 建档后填入）。
    static let appStoreID = "6849853395"

    static var mailto: URL? {
        URL(string: "mailto:\(mail)?subject=ShotCraft%20Feedback")
    }

    static var xURL: URL? { URL(string: xProfile) }
    static var siteURL: URL? { URL(string: site) }
    static var privacyURL: URL? { URL(string: privacy) }
    static var supportURL: URL? { URL(string: support) }
    static var ratingURL: URL? {
        URL(string: "https://apps.apple.com/app/id\(appStoreID)?action=write-review")
    }
    static var storeURL: URL? {
        URL(string: "https://apps.apple.com/app/id\(appStoreID)")
    }
}

/// 推荐给朋友的固定文案：讲清 App 能做什么，附作者的 𝕏。
/// 分享永远是自愿的：不分享也照旧能用全部功能。
enum Invite {
    static var message: String {
        if L10n.isChinese {
            return """
            ShotCraft 截图工坊：样机套壳、长图拼接、隐私马赛克与防盗水印、九宫格切片，四合一纯本地离线处理。$0.99 一次买断，无订阅无内购套路。
            作者 𝕏 @Qgg1688：https://x.com/Qgg1688
            """
        }
        return """
        ShotCraft — a 4-in-1 screenshot studio: device mockups, long-image stitching, privacy mosaic + anti-theft watermark, and grid slicing. 100% on-device and offline. $0.99 one-time on iOS, no subscription.
        By @Qgg1688 on X: https://x.com/Qgg1688
        """
    }
}
