pragma Singleton
import QtQuick

QtObject {
    id: root

    // 預設同步 M3Spacing.uiScale，維持與舊版 M3Typography.uiScale / scaled() 相容
    property real uiScale: M3Spacing.uiScale

    function scaled(px) {
        return Math.round(px * uiScale)
    }

    // =========================================================================
    // 1. 字型槽位與字重調整（支援 Brand / Plain 雙軌，預設皆跟隨 fontFamily）
    // =========================================================================
    property string fontFamily:      "Noto Sans TC"
    property string brandFontFamily: fontFamily    // Display、Headline、Title Large
    property string plainFontFamily: fontFamily    // Title Medium/Small、Body、Label

    // 中文方塊字筆畫較密，開啟後自動將內文與小標題行高加寬 2dp 提升閱讀性
    property bool cjkLineHeightBoost: true
    readonly property int _cjkOffset: cjkLineHeightBoost ? 2 : 0

    // M3 Expressive Emphasized 字重對應：
    // 基準 Normal(400) -> Medium(500)；基準 Medium(500) -> Bold(700)
    // 若繁體中文字型在 11~14px 下 Bold 筆畫過密，可將 emphasizedMediumWeight 改為 Font.DemiBold
    property int emphasizedNormalWeight: Font.Medium
    property int emphasizedMediumWeight: Font.Bold

    function _makeFont(family, px, weight, tracking) {
        return Qt.font({
            family: family,
            pixelSize: scaled(px),
            weight: weight,
            letterSpacing: tracking * uiScale
        })
    }

    // 轉換為等寬數字字型（需 Qt 6.7+，用於時鐘、計時器、即時儀表數值防止跳動）
    function tabular(baseFont) {
        return Qt.font({
            family: baseFont.family,
            pixelSize: baseFont.pixelSize,
            weight: baseFont.weight,
            letterSpacing: baseFont.letterSpacing,
            features: { "tnum": 1 }
        })
    }

    // =========================================================================
    // 2. Display 展示字（Brand Typeface）
    // =========================================================================
    readonly property font displayLarge:           _makeFont(brandFontFamily, 57, Font.Normal, -0.25)
    readonly property font displayLargeEmphasized: _makeFont(brandFontFamily, 57, emphasizedNormalWeight, -0.25)
    readonly property int  displayLargeLineHeight: scaled(64)

    readonly property font displayMedium:           _makeFont(brandFontFamily, 45, Font.Normal, 0.0)
    readonly property font displayMediumEmphasized: _makeFont(brandFontFamily, 45, emphasizedNormalWeight, 0.0)
    readonly property int  displayMediumLineHeight: scaled(52)

    readonly property font displaySmall:           _makeFont(brandFontFamily, 36, Font.Normal, 0.0)
    readonly property font displaySmallEmphasized: _makeFont(brandFontFamily, 36, emphasizedNormalWeight, 0.0)
    readonly property int  displaySmallLineHeight: scaled(44)

    // =========================================================================
    // 3. Headline 大標題（Brand Typeface）
    // =========================================================================
    readonly property font headlineLarge:           _makeFont(brandFontFamily, 32, Font.Normal, 0.0)
    readonly property font headlineLargeEmphasized: _makeFont(brandFontFamily, 32, emphasizedNormalWeight, 0.0)
    readonly property int  headlineLargeLineHeight: scaled(40)

    readonly property font headlineMedium:           _makeFont(brandFontFamily, 28, Font.Normal, 0.0)
    readonly property font headlineMediumEmphasized: _makeFont(brandFontFamily, 28, emphasizedNormalWeight, 0.0)
    readonly property int  headlineMediumLineHeight: scaled(36)

    readonly property font headlineSmall:           _makeFont(brandFontFamily, 24, Font.Normal, 0.0)
    readonly property font headlineSmallEmphasized: _makeFont(brandFontFamily, 24, emphasizedNormalWeight, 0.0)
    readonly property int  headlineSmallLineHeight: scaled(32)

    // =========================================================================
    // 4. Title 小標題（Large 用 Brand；Medium / Small 用 Plain）
    // =========================================================================
    readonly property font titleLarge:           _makeFont(brandFontFamily, 22, Font.Normal, 0.0)
    readonly property font titleLargeEmphasized: _makeFont(brandFontFamily, 22, emphasizedNormalWeight, 0.0)
    readonly property int  titleLargeLineHeight: scaled(28 + _cjkOffset)

    readonly property font titleMedium:           _makeFont(plainFontFamily, 16, Font.Medium, 0.15)
    readonly property font titleMediumEmphasized: _makeFont(plainFontFamily, 16, emphasizedMediumWeight, 0.15)
    readonly property int  titleMediumLineHeight: scaled(24 + _cjkOffset)

    readonly property font titleSmall:           _makeFont(plainFontFamily, 14, Font.Medium, 0.1)
    readonly property font titleSmallEmphasized: _makeFont(plainFontFamily, 14, emphasizedMediumWeight, 0.1)
    readonly property int  titleSmallLineHeight: scaled(20 + _cjkOffset)

    // =========================================================================
    // 5. Body 內文（Plain Typeface）
    // =========================================================================
    readonly property font bodyLarge:           _makeFont(plainFontFamily, 16, Font.Normal, 0.5)
    readonly property font bodyLargeEmphasized: _makeFont(plainFontFamily, 16, emphasizedNormalWeight, 0.5)
    readonly property int  bodyLargeLineHeight: scaled(24 + _cjkOffset)

    readonly property font bodyMedium:           _makeFont(plainFontFamily, 14, Font.Normal, 0.25)
    readonly property font bodyMediumEmphasized: _makeFont(plainFontFamily, 14, emphasizedNormalWeight, 0.25)
    readonly property int  bodyMediumLineHeight: scaled(20 + _cjkOffset)

    readonly property font bodySmall:           _makeFont(plainFontFamily, 12, Font.Normal, 0.4)
    readonly property font bodySmallEmphasized: _makeFont(plainFontFamily, 12, emphasizedNormalWeight, 0.4)
    readonly property int  bodySmallLineHeight: scaled(16 + _cjkOffset)

    // =========================================================================
    // 6. Label 標籤（Plain Typeface）
    // =========================================================================
    readonly property font labelLarge:           _makeFont(plainFontFamily, 14, Font.Medium, 0.1)
    readonly property font labelLargeEmphasized: _makeFont(plainFontFamily, 14, emphasizedMediumWeight, 0.1)
    readonly property int  labelLargeLineHeight: scaled(20)

    readonly property font labelMedium:           _makeFont(plainFontFamily, 12, Font.Medium, 0.5)
    readonly property font labelMediumEmphasized: _makeFont(plainFontFamily, 12, emphasizedMediumWeight, 0.5)
    readonly property int  labelMediumLineHeight: scaled(16)

    readonly property font labelSmall:           _makeFont(plainFontFamily, 11, Font.Medium, 0.5)
    readonly property font labelSmallEmphasized: _makeFont(plainFontFamily, 11, emphasizedMediumWeight, 0.5)
    readonly property int  labelSmallLineHeight: scaled(16)
}