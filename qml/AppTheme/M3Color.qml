pragma Singleton
import QtQuick
import "m3_engine.mjs" as M3_ENGINE

QtObject {
    id: root

    // =========================================================================
    // 1. 外部控制介面（修改任一屬性，整套色票單次原子重算）
    // =========================================================================
    property color seedColor: "#949C81"     // 品牌主色（支援 Hex 或 QColor）
    property bool isDark: false             // 淺色 / 深色模式切換

    // 對比等級：0.0 = Standard, 0.5 = Medium, 1.0 = High
    property real contrastLevel: 0.0

    // M3 風格變體：
    // "tonalSpot"(標準預設) | "expressive" | "vibrant" | "neutral" |
    // "monochrome" | "fidelity" | "content" | "rainbow" | "fruitSalad"
    property string variant: "tonalSpot"

    // 規範版本："2025"(M3 Expressive 最新版) | "2021"(早期基準版)
    property string specVersion: "2025"

    // 平台表面風格："phone"(標準深色表面) | "watch"(AMOLED 深黑高對比表面)
    property string platform: "phone"

    // 擴充語意狀態色基準與色相調和（Blend.harmonize）開關
    property bool harmonizeStatusColors: true
    property color successSeedColor: "#2E7D32"
    property color warningSeedColor: "#ED6C02"
    property color infoSeedColor:    "#0288D1"

    // =========================================================================
    // 2. 內部單次計算快取（避免 60+ 屬性重複實例化 DynamicScheme）
    // =========================================================================
    readonly property var _theme: M3_ENGINE.generateM3Theme({
        r: Math.round(seedColor.r * 255),
        g: Math.round(seedColor.g * 255),
        b: Math.round(seedColor.b * 255),
        isDark: isDark,
        contrastLevel: contrastLevel,
        variant: variant,
        specVersion: specVersion,
        platform: platform,
        harmonizeStatusColors: harmonizeStatusColors,
        successR: Math.round(successSeedColor.r * 255),
        successG: Math.round(successSeedColor.g * 255),
        successB: Math.round(successSeedColor.b * 255),
        warningR: Math.round(warningSeedColor.r * 255),
        warningG: Math.round(warningSeedColor.g * 255),
        warningB: Math.round(warningSeedColor.b * 255),
        infoR:    Math.round(infoSeedColor.r * 255),
        infoG:    Math.round(infoSeedColor.g * 255),
        infoB:    Math.round(infoSeedColor.b * 255)
    })

    function _toColor(argb) {
        const a = ((argb >>> 24) & 0xff) / 255.0
        const r = ((argb >>> 16) & 0xff) / 255.0
        const g = ((argb >>> 8)  & 0xff) / 255.0
        const b = ( argb         & 0xff) / 255.0
        return Qt.rgba(r, g, b, a)
    }

    // =========================================================================
    // 2.5 內部 on* 角色容器（避開 QML 同物件上 property foo 與 onFoo: 訊號處理器命名衝突）
    // =========================================================================
    readonly property QtObject _onRoles: QtObject {
        id: onRoles

        readonly property color onPrimary:               root._toColor(root._theme.roles.onPrimary)
        readonly property color onPrimaryContainer:      root._toColor(root._theme.roles.onPrimaryContainer)
        readonly property color onPrimaryFixed:          root._toColor(root._theme.roles.onPrimaryFixed)
        readonly property color onPrimaryFixedVariant:   root._toColor(root._theme.roles.onPrimaryFixedVariant)

        readonly property color onSecondary:             root._toColor(root._theme.roles.onSecondary)
        readonly property color onSecondaryContainer:    root._toColor(root._theme.roles.onSecondaryContainer)
        readonly property color onSecondaryFixed:        root._toColor(root._theme.roles.onSecondaryFixed)
        readonly property color onSecondaryFixedVariant: root._toColor(root._theme.roles.onSecondaryFixedVariant)

        readonly property color onTertiary:              root._toColor(root._theme.roles.onTertiary)
        readonly property color onTertiaryContainer:     root._toColor(root._theme.roles.onTertiaryContainer)
        readonly property color onTertiaryFixed:         root._toColor(root._theme.roles.onTertiaryFixed)
        readonly property color onTertiaryFixedVariant:  root._toColor(root._theme.roles.onTertiaryFixedVariant)

        readonly property color onError:                 root._toColor(root._theme.roles.onError)
        readonly property color onErrorContainer:        root._toColor(root._theme.roles.onErrorContainer)

        readonly property color onSurface:               root._toColor(root._theme.roles.onSurface)
        readonly property color onSurfaceVariant:        root._toColor(root._theme.roles.onSurfaceVariant)
        readonly property color onBackground:            root._toColor(root._theme.roles.onBackground)

        readonly property color onSuccess:               root._toColor(root._theme.roles.onSuccess)
        readonly property color onSuccessContainer:      root._toColor(root._theme.roles.onSuccessContainer)
        readonly property color onWarning:               root._toColor(root._theme.roles.onWarning)
        readonly property color onWarningContainer:      root._toColor(root._theme.roles.onWarningContainer)
        readonly property color onInfo:                  root._toColor(root._theme.roles.onInfo)
        readonly property color onInfoContainer:         root._toColor(root._theme.roles.onInfoContainer)
    }

    // =========================================================================
    // 3. M3 核心語意色角色（Primary / Secondary / Tertiary / Error + Fixed）
    // =========================================================================

    // --- Primary ---
    readonly property color primary:               _toColor(_theme.roles.primary)
    readonly property alias onPrimary:             onRoles.onPrimary
    readonly property color primaryContainer:      _toColor(_theme.roles.primaryContainer)
    readonly property alias onPrimaryContainer:    onRoles.onPrimaryContainer
    readonly property color primaryDim:            _toColor(_theme.roles.primaryDim) // Spec 2025
    readonly property color primaryFixed:          _toColor(_theme.roles.primaryFixed)
    readonly property color primaryFixedDim:       _toColor(_theme.roles.primaryFixedDim)
    readonly property alias onPrimaryFixed:        onRoles.onPrimaryFixed
    readonly property alias onPrimaryFixedVariant: onRoles.onPrimaryFixedVariant

    // --- Secondary ---
    readonly property color secondary:               _toColor(_theme.roles.secondary)
    readonly property alias onSecondary:             onRoles.onSecondary
    readonly property color secondaryContainer:      _toColor(_theme.roles.secondaryContainer)
    readonly property alias onSecondaryContainer:    onRoles.onSecondaryContainer
    readonly property color secondaryDim:            _toColor(_theme.roles.secondaryDim) // Spec 2025
    readonly property color secondaryFixed:          _toColor(_theme.roles.secondaryFixed)
    readonly property color secondaryFixedDim:       _toColor(_theme.roles.secondaryFixedDim)
    readonly property alias onSecondaryFixed:        onRoles.onSecondaryFixed
    readonly property alias onSecondaryFixedVariant: onRoles.onSecondaryFixedVariant

    // --- Tertiary ---
    readonly property color tertiary:               _toColor(_theme.roles.tertiary)
    readonly property alias onTertiary:             onRoles.onTertiary
    readonly property color tertiaryContainer:      _toColor(_theme.roles.tertiaryContainer)
    readonly property alias onTertiaryContainer:    onRoles.onTertiaryContainer
    readonly property color tertiaryDim:            _toColor(_theme.roles.tertiaryDim) // Spec 2025
    readonly property color tertiaryFixed:          _toColor(_theme.roles.tertiaryFixed)
    readonly property color tertiaryFixedDim:       _toColor(_theme.roles.tertiaryFixedDim)
    readonly property alias onTertiaryFixed:        onRoles.onTertiaryFixed
    readonly property alias onTertiaryFixedVariant: onRoles.onTertiaryFixedVariant

    // --- Error ---
    readonly property color error:            _toColor(_theme.roles.error)
    readonly property alias onError:          onRoles.onError
    readonly property color errorContainer:   _toColor(_theme.roles.errorContainer)
    readonly property alias onErrorContainer: onRoles.onErrorContainer
    readonly property color errorDim:         _toColor(_theme.roles.errorDim) // Spec 2025

    // =========================================================================
    // 4. Surface 表面系統、5 階色調容器、邊框與反轉色
    // =========================================================================
    readonly property color surface:                 _toColor(_theme.roles.surface)
    readonly property color surfaceDim:              _toColor(_theme.roles.surfaceDim)
    readonly property color surfaceBright:           _toColor(_theme.roles.surfaceBright)
    readonly property color surfaceContainerLowest:  _toColor(_theme.roles.surfaceContainerLowest)
    readonly property color surfaceContainerLow:     _toColor(_theme.roles.surfaceContainerLow)
    readonly property color surfaceContainer:        _toColor(_theme.roles.surfaceContainer)
    readonly property color surfaceContainerHigh:    _toColor(_theme.roles.surfaceContainerHigh)
    readonly property color surfaceContainerHighest: _toColor(_theme.roles.surfaceContainerHighest)
    readonly property color surfaceTint:             _toColor(_theme.roles.surfaceTint)

    readonly property alias onSurface:        onRoles.onSurface
    readonly property alias onSurfaceVariant: onRoles.onSurfaceVariant

    readonly property color outline:        _toColor(_theme.roles.outline)
    readonly property color outlineVariant: _toColor(_theme.roles.outlineVariant)

    readonly property color inverseSurface:   _toColor(_theme.roles.inverseSurface)
    readonly property color inverseOnSurface: _toColor(_theme.roles.inverseOnSurface)
    readonly property color inversePrimary:   _toColor(_theme.roles.inversePrimary)

    readonly property color scrim:  _toColor(_theme.roles.scrim)
    readonly property color shadow: _toColor(_theme.roles.shadow)

    // 舊版相容別名
    readonly property color background:     _toColor(_theme.roles.background)
    readonly property alias onBackground:   onRoles.onBackground
    readonly property color surfaceVariant: _toColor(_theme.roles.surfaceVariant)

    // =========================================================================
    // 5. 擴充語意狀態色（Success / Warning / Info，經 HCT 與 Harmonization 計算）
    // =========================================================================
    readonly property color success:            _toColor(_theme.roles.success)
    readonly property alias onSuccess:          onRoles.onSuccess
    readonly property color successContainer:   _toColor(_theme.roles.successContainer)
    readonly property alias onSuccessContainer: onRoles.onSuccessContainer

    readonly property color warning:            _toColor(_theme.roles.warning)
    readonly property alias onWarning:          onRoles.onWarning
    readonly property color warningContainer:   _toColor(_theme.roles.warningContainer)
    readonly property alias onWarningContainer: onRoles.onWarningContainer

    readonly property color info:            _toColor(_theme.roles.info)
    readonly property alias onInfo:          onRoles.onInfo
    readonly property color infoContainer:   _toColor(_theme.roles.infoContainer)
    readonly property alias onInfoContainer: onRoles.onInfoContainer

    // =========================================================================
    // 6. Disabled 狀態權杖與 M3 State Layer 互動疊層工具
    // =========================================================================
    readonly property color disabledContainer: Qt.rgba(onRoles.onSurface.r, onRoles.onSurface.g, onRoles.onSurface.b, 0.12)
    readonly property color disabledContent:   Qt.rgba(onRoles.onSurface.r, onRoles.onSurface.g, onRoles.onSurface.b, 0.38)
    readonly property color disabledOutline:   Qt.rgba(onRoles.onSurface.r, onRoles.onSurface.g, onRoles.onSurface.b, 0.12)

    // M3 標準互動狀態層透明度（Hover 8% / Focus 10% / Pressed 10% / Dragged 16%）
    readonly property real stateHoverOpacity:   0.08
    readonly property real stateFocusOpacity:   0.10
    readonly property real statePressedOpacity: 0.10
    readonly property real stateDraggedOpacity: 0.16

    function withAlpha(c, alpha) {
        return Qt.rgba(c.r, c.g, c.b, Math.max(0.0, Math.min(1.0, alpha)))
    }

    // 傳入該元件的前景內容色（例如 onPrimary 或 onSurface）與狀態名稱，回傳疊層色
    function stateLayer(contentColor, state) {
        let opacity = 0.0
        if (state === "hover")        opacity = stateHoverOpacity
        else if (state === "focus")   opacity = stateFocusOpacity
        else if (state === "pressed") opacity = statePressedOpacity
        else if (state === "dragged") opacity = stateDraggedOpacity
        return Qt.rgba(contentColor.r, contentColor.g, contentColor.b, opacity)
    }

    // 直接將 State Layer 與底色混合為不透明實色（適合用於不支持半透明疊層或需減少 Overdraw 的元件）
    function blendState(containerColor, contentColor, state) {
        const layer = stateLayer(contentColor, state)
        const a = layer.a
        return Qt.rgba(
            layer.r * a + containerColor.r * (1.0 - a),
            layer.g * a + containerColor.g * (1.0 - a),
            layer.b * a + containerColor.b * (1.0 - a),
            containerColor.a
        )
    }

    // =========================================================================
    // 7. 進階工具：從現有官方 TonalPalette 提取任意 HCT Tone (0 ~ 100)
    // =========================================================================
    // paletteName: "primary" | "secondary" | "tertiary" | "neutral" |
    //              "neutralVariant" | "error" | "success" | "warning" | "info"
    function paletteTone(paletteName, tone) {
        const pal = _theme.palettes[paletteName]
        if (!pal) return Qt.rgba(0, 0, 0, 1)
        const clamped = Math.max(0, Math.min(100, Math.round(tone)))
        return _toColor(pal.tone(clamped))
    }
}