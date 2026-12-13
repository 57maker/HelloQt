pragma Singleton
import QtQuick

QtObject {
    id: root

    // 預設同步 M3Spacing.uiScale，仍保留獨立覆寫彈性
    property real uiScale: M3Spacing.uiScale

    function scaled(px) {
        return Math.round(px * uiScale)
    }

    // =========================================================================
    // 1. M3 Expressive 標準 10 階圓角權杖（System Shape Scale）
    // =========================================================================
    readonly property int none:                0           // 全螢幕畫布、貼邊分隔線
    readonly property int extraSmall:          scaled(4)   // 選單、Filled TextField 頂角、Tooltip
    readonly property int small:               scaled(8)   // Filter Chip、小型徽章、小型按鈕按壓態
    readonly property int medium:              scaled(12)  // 標準卡片、小型對話框、標準按鈕按壓態
    readonly property int large:               scaled(16)  // 大型卡片、標準 FAB、側邊抽屜
    readonly property int largeIncreased:      scaled(20)  // [Expressive] 強調型大型卡片、中大型容器
    readonly property int extraLarge:          scaled(28)  // Dialog、Bottom Sheet、Large FAB
    readonly property int extraLargeIncreased: scaled(32)  // [Expressive] 大型彈窗、特色面板
    readonly property int extraExtraLarge:     scaled(48)  // [Expressive] Hero 視覺容器、超大型卡片
    readonly property int full:                999         // 靜態膠囊備援（動態圓角動畫請改用 fullFor()）

    // =========================================================================
    // 2. 元件語意別名（Component Tokens）
    // =========================================================================
    readonly property int button:             full
    readonly property int buttonPressed:      medium       // Expressive 標準按鈕按壓形變圓角
    readonly property int buttonSmallPressed: small        // Expressive 小型按鈕按壓形變圓角
    readonly property int chip:               small
    readonly property int card:               medium       // M3 標準卡片預設為 medium (12dp)
    readonly property int cardLarge:          large        // 大型／強調卡片 (16dp)
    readonly property int fab:                large
    readonly property int fabLarge:           extraLarge
    readonly property int dialog:             extraLarge
    readonly property int bottomSheet:        extraLarge
    readonly property int drawer:             large
    readonly property int textField:          extraSmall
    readonly property int menu:               extraSmall

    // =========================================================================
    // 3. 非對稱圓角工具（對應 Qt 6.7+ Rectangle 四角獨立半徑屬性）
    // =========================================================================
    function cornersTop(r)    { return { topLeft: r, topRight: r, bottomLeft: 0, bottomRight: 0 } }
    function cornersBottom(r) { return { topLeft: 0, topRight: 0, bottomLeft: r, bottomRight: r } }
    function cornersStart(r)  { return { topLeft: r, topRight: 0, bottomLeft: r, bottomRight: 0 } }
    function cornersEnd(r)    { return { topLeft: 0, topRight: r, bottomLeft: 0, bottomRight: r } }

    readonly property var textFieldCorners:   cornersTop(extraSmall)
    readonly property var bottomSheetCorners: cornersTop(extraLarge)
    readonly property var drawerStartCorners: cornersEnd(large)

    // =========================================================================
    // 4. 幾何與動效輔助函式
    // =========================================================================
    // 動態膠囊圓角：供 Shape Morphing 動畫使用，避免從 999 補間造成延遲
    function fullFor(height) {
        return Math.max(0.0, height * 0.5)
    }

    // 同心圓計算工具（Optical Roundness: Inner Radius = Outer Radius - Padding）
    function concentric(outerRadius, padding) {
        return Math.max(0, outerRadius - padding)
    }
}