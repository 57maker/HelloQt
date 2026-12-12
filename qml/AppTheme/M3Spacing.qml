pragma Singleton
import QtQuick

QtObject {
    id: root

    // =========================================================================
    // 1. M3 基礎 4dp / 8dp 階梯（System Spacing Scale）
    // =========================================================================
    readonly property int none: 0
    readonly property int xs:   4
    readonly property int sm:   8
    readonly property int md:   12
    readonly property int lg:   16
    readonly property int xl:   24
    readonly property int xxl:  32

    // =========================================================================
    // 2. 元件與版面語意別名（Semantic Tokens）
    // =========================================================================
    readonly property int screenMargin: lg   // 主畫面與螢幕邊界的留白 (16)
    readonly property int paneGap:      lg   // 左右主面板之間的間距 (16)
    readonly property int cardPadding:  lg   // 卡片內部標準留白 (16)
}
