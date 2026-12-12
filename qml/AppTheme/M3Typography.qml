pragma Singleton
import QtQuick

QtObject {
    id: root

    readonly property real uiScale: 1

    function scaled(px) {
        return Math.round(px * uiScale)
    }

    // =========================================================================
    // 1. 外部可調參數（可綁定 QFontDatabase 載入的字型名稱）
    // =========================================================================
    property string fontFamily: "Noto Sans TC"
    // 中文方塊字筆畫較密，開啟後自動將內文與小標題行高加寬 2px 提升閱讀性
    property bool cjkLineHeightBoost: true

    readonly property int _cjkOffset: cjkLineHeightBoost ? 2 : 0

    // =========================================================================
    // 2. Display 展示字（巨型數據、計時器、首頁主視覺標語）
    // =========================================================================
    readonly property font displayLarge: Qt.font({
        family: fontFamily, pixelSize: scaled(57), weight: Font.Normal, letterSpacing: -0.25
    })
    readonly property int displayLargeLineHeight: scaled(64)

    readonly property font displayMedium: Qt.font({
        family: fontFamily, pixelSize: scaled(45), weight: Font.Normal, letterSpacing: 0.0
    })
    readonly property int displayMediumLineHeight: scaled(52)

    readonly property font displaySmall: Qt.font({
        family: fontFamily, pixelSize: scaled(36), weight: Font.Normal, letterSpacing: 0.0
    })
    readonly property int displaySmallLineHeight: scaled(44)

    // =========================================================================
    // 3. Headline 大標題（頁面與大區塊的核心主題）
    // =========================================================================
    readonly property font headlineLarge: Qt.font({
        family: fontFamily, pixelSize: scaled(32), weight: Font.Normal, letterSpacing: 0.0
    })
    readonly property int headlineLargeLineHeight: scaled(40)

    readonly property font headlineMedium: Qt.font({
        family: fontFamily, pixelSize: scaled(28), weight: Font.Normal, letterSpacing: 0.0
    })
    readonly property int headlineMediumLineHeight: scaled(36)

    readonly property font headlineSmall: Qt.font({
        family: fontFamily, pixelSize: scaled(24), weight: Font.Normal, letterSpacing: 0.0
    })
    readonly property int headlineSmallLineHeight: scaled(32)

    // =========================================================================
    // 4. Title 小標題（卡片標題、AppBar 標題、列表主項目）
    // =========================================================================
    readonly property font titleLarge: Qt.font({
        family: fontFamily, pixelSize: scaled(22), weight: Font.Normal, letterSpacing: 0.0
    })
    readonly property int titleLargeLineHeight: scaled(28 + _cjkOffset)

    readonly property font titleMedium: Qt.font({
        family: fontFamily, pixelSize: scaled(16), weight: Font.Medium, letterSpacing: 0.15
    })
    readonly property int titleMediumLineHeight: scaled(24 + _cjkOffset)

    readonly property font titleSmall: Qt.font({
        family: fontFamily, pixelSize: scaled(14), weight: Font.Medium, letterSpacing: 0.1
    })
    readonly property int titleSmallLineHeight: scaled(20 + _cjkOffset)

    // =========================================================================
    // 5. Body 內文（長段落閱讀文字、設定說明）
    // =========================================================================
    readonly property font bodyLarge: Qt.font({
        family: fontFamily, pixelSize: scaled(16), weight: Font.Normal, letterSpacing: 0.5
    })
    readonly property int bodyLargeLineHeight: scaled(24 + _cjkOffset)

    readonly property font bodyMedium: Qt.font({
        family: fontFamily, pixelSize: scaled(14), weight: Font.Normal, letterSpacing: 0.25
    })
    readonly property int bodyMediumLineHeight: scaled(20 + _cjkOffset)

    readonly property font bodySmall: Qt.font({
        family: fontFamily, pixelSize: scaled(12), weight: Font.Normal, letterSpacing: 0.4
    })
    readonly property int bodySmallLineHeight: scaled(16 + _cjkOffset)

    // =========================================================================
    // 6. Label 標籤（按鈕文字、Chip 標籤、導覽項目、時間戳記）
    // =========================================================================
    readonly property font labelLarge: Qt.font({
        family: fontFamily, pixelSize: scaled(14), weight: Font.Medium, letterSpacing: 0.1
    })
    readonly property int labelLargeLineHeight: scaled(20)

    readonly property font labelMedium: Qt.font({
        family: fontFamily, pixelSize: scaled(12), weight: Font.Medium, letterSpacing: 0.5
    })
    readonly property int labelMediumLineHeight: scaled(16)

    readonly property font labelSmall: Qt.font({
        family: fontFamily, pixelSize: scaled(11), weight: Font.Medium, letterSpacing: 0.5
    })
    readonly property int labelSmallLineHeight: scaled(16)
}