pragma Singleton
import QtQuick

QtObject {
    id: root

    // =========================================================================
    // 1. 全域縮放與響應式視窗寬度（建議於主視窗綁定：M3Spacing.windowWidth = width）
    // =========================================================================
    property real uiScale: 1.0
    property real windowWidth: 1024

    function scaled(px) {
        return Math.round(px * uiScale)
    }

    // M3 標準 5 階 Window Size Classes（以邏輯 dp 寬度判定）
    readonly property real _logicalWidth: windowWidth / Math.max(0.1, uiScale)
    readonly property bool isCompact:    _logicalWidth < 600
    readonly property bool isMedium:     _logicalWidth >= 600  && _logicalWidth < 840
    readonly property bool isExpanded:   _logicalWidth >= 840  && _logicalWidth < 1200
    readonly property bool isLarge:      _logicalWidth >= 1200 && _logicalWidth < 1600
    readonly property bool isExtraLarge: _logicalWidth >= 1600

    readonly property string windowSizeClass: {
        if (isCompact)  return "compact"
        if (isMedium)   return "medium"
        if (isExpanded) return "expanded"
        if (isLarge)    return "large"
        return "extraLarge"
    }

    // =========================================================================
    // 2. M3 基礎 4dp / 8dp 階梯（System Spacing Scale）
    // =========================================================================
    readonly property int none: 0
    readonly property int xxs:  scaled(2)    // 微距、Focus Ring 外距
    readonly property int xs:   scaled(4)
    readonly property int sm:   scaled(8)
    readonly property int md:   scaled(12)
    readonly property int lg:   scaled(16)
    readonly property int xl:   scaled(24)
    readonly property int xxl:  scaled(32)
    readonly property int xxxl: scaled(48)

    // =========================================================================
    // 3. 元件與版面語意別名（Semantic Layout Tokens）
    // =========================================================================
    // M3 規範：Compact 螢幕邊界留白 16dp，Medium 以上（>= 600dp）為 24dp
    readonly property int screenMargin:       isCompact ? lg : xl
    // M3 規範：多欄主面板間距（Pane spacing）標準為 24dp
    readonly property int paneGap:            xl
    readonly property int cardPadding:        lg
    readonly property int dialogPadding:      xl
    readonly property int sectionGap:         xl
    readonly property int listItemHorizontal: lg
    readonly property int listItemVertical:   sm

    // =========================================================================
    // 4. 無障礙觸控熱區、焦點框與標準圖示尺寸
    // =========================================================================
    readonly property int minTouchTarget:   scaled(48) // M3 強制最小互動熱區 (48x48dp)
    readonly property int focusRingWidth:   scaled(3)  // M3 標準 Focus Indicator 寬度
    readonly property int focusRingOffset:  scaled(2)  // M3 標準 Focus Indicator 外距
    readonly property int iconSmall:        scaled(18) // 按鈕、Chip 內嵌圖示
    readonly property int iconMedium:       scaled(24) // 標準工具列、導覽列圖示
    readonly property int iconLarge:        scaled(32) // 大型功能圖示
    readonly property int dividerThickness: 1          // 標準分隔線厚度
}