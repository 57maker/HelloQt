pragma Singleton
import QtQuick

QtObject {
    id: root

    // =========================================================================
    // 1. M3 標準 7 階圓角權杖（System Shape Scale）
    // =========================================================================
    readonly property int none:       0     // 全螢幕畫布、貼邊分隔線
    readonly property int extraSmall: 4     // 選單項目、輸入框頂部圓角、Tooltip
    readonly property int small:      8     // Filter Chip、小型徽章
    readonly property int medium:     12    // 標準卡片、小型對話框
    readonly property int large:      16    // 大型卡片、標準 FAB、側邊抽屜
    readonly property int extraLarge: 28    // 對話框 Dialog、底部面板 Bottom Sheet
    readonly property int full:       999   // 膠囊按鈕、開關 Switch、搜尋列、導覽選中膠囊

    // =========================================================================
    // 2. 元件語意別名（Component Tokens，方便全專案統一調整風格）
    // =========================================================================
    readonly property int button:    full
    readonly property int chip:      small
    readonly property int card:      large
    readonly property int dialog:    extraLarge
    readonly property int textField: extraSmall

    // =========================================================================
    // 3. 同心圓計算工具（Inner Radius = Outer Radius - Padding）
    // =========================================================================
    function concentric(outerRadius, padding) {
        return Math.max(0, outerRadius - padding)
    }
}