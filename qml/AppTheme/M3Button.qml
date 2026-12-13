import QtQuick
import QtQuick.Templates as T
import QtQuick.Effects

T.AbstractButton {
    id: root

    // =========================================================================
    // 1. M3 按鈕樣式與內容設定
    // =========================================================================
    // 5 種 M3 標準變體："filled" | "tonal" | "elevated" | "outlined" | "text"
    property string variant: "filled"

    // M3 Expressive 常用 3 段尺寸："xs" (32dp) | "sm" (40dp 標準預設) | "md" (56dp)
    property string size: "sm"

    // 靜止外型："round" (膠囊預設) | "square" (圓角矩形)
    property string shapeStyle: "round"

    // 圖示（填入 Material Symbols 名稱，如 "play_arrow"；留空則不顯示）
    property string iconName: ""
    property string trailingIconName: ""
    property bool iconFilled: checkable && checked

    // 動效、陰影與無障礙熱區開關
    property bool enableRipple: true
    property bool enableElevationShadow: true
    property bool enforceTouchTarget: true

    // =========================================================================
    // 2. 尺寸、留白與圓角形變計算
    // =========================================================================
    readonly property int _visualHeight: {
        if (size === "xs") return M3Spacing.scaled(32)
        if (size === "md") return M3Spacing.scaled(56)
        return M3Spacing.scaled(40)
    }

    readonly property int _vInset: enforceTouchTarget
        ? Math.max(0, Math.round((M3Spacing.minTouchTarget - _visualHeight) * 0.5))
        : 0

    readonly property int _iconSize: size === "md" ? M3Spacing.iconMedium : M3Spacing.iconSmall
    readonly property int _itemGap:  size === "xs" ? M3Spacing.xs : M3Spacing.sm
    readonly property string _textRole: size === "md" ? "titleMedium" : "labelLarge"

    readonly property bool _hasLeading:  iconName.length > 0
    readonly property bool _hasTrailing: trailingIconName.length > 0
    readonly property bool _hasText:     text.length > 0

    // 依 M3 規範調整左右留白（有圖示側略縮、Text 變體較緊湊）
    readonly property int _basePadH: {
        if (variant === "text") return M3Spacing.md
        if (size === "xs")      return M3Spacing.md
        return M3Spacing.xl
    }
    readonly property int _iconSidePadH: {
        if (variant === "text") return M3Spacing.md
        if (size === "xs")      return M3Spacing.sm
        return M3Spacing.lg
    }

    readonly property int _squareRadius:  size === "md" ? M3Shape.large : M3Shape.medium
    readonly property int _pressedRadius: size === "md" ? M3Shape.buttonPressed : M3Shape.buttonSmallPressed

    // M3 Expressive 圓角狀態機：按壓 > Toggle 選中反轉 > 預設外型
    readonly property real _targetRadius: {
        if (root.down && root.enabled) return _pressedRadius
        if (root.checkable && root.checked) {
            return shapeStyle === "round" ? _squareRadius : M3Shape.fullFor(bg.height)
        }
        return shapeStyle === "square" ? _squareRadius : M3Shape.fullFor(bg.height)
    }

    // =========================================================================
    // 3. M3 語意配色矩陣（涵蓋一般按鈕、Expressive Toggle 與 Disabled 狀態）
    // =========================================================================
    readonly property color _containerColor: {
        if (!root.enabled) {
            return (variant === "outlined" || variant === "text") ? "transparent" : M3Color.disabledContainer
        }
        if (root.checkable) {
            switch (variant) {
            case "filled":   return root.checked ? M3Color.primary : M3Color.surfaceContainer
            case "tonal":    return root.checked ? M3Color.secondary : M3Color.secondaryContainer
            case "elevated": return root.checked ? M3Color.primary : M3Color.surfaceContainerLow
            case "outlined": return root.checked ? M3Color.inverseSurface : "transparent"
            case "text":     return root.checked ? M3Color.secondaryContainer : "transparent"
            default:         return M3Color.primary
            }
        }
        switch (variant) {
        case "filled":   return M3Color.primary
        case "tonal":    return M3Color.secondaryContainer
        case "elevated": return M3Color.surfaceContainerLow
        case "outlined": return "transparent"
        case "text":     return "transparent"
        default:         return M3Color.primary
        }
    }

    readonly property color _contentColor: {
        if (!root.enabled) return M3Color.disabledContent
        if (root.checkable) {
            switch (variant) {
            case "filled":   return root.checked ? M3Color.onPrimary : M3Color.onSurfaceVariant
            case "tonal":    return root.checked ? M3Color.onSecondary : M3Color.onSecondaryContainer
            case "elevated": return root.checked ? M3Color.onPrimary : M3Color.primary
            case "outlined": return root.checked ? M3Color.inverseOnSurface : M3Color.onSurfaceVariant
            case "text":     return root.checked ? M3Color.onSecondaryContainer : M3Color.primary
            default:         return M3Color.onPrimary
            }
        }
        switch (variant) {
        case "filled":   return M3Color.onPrimary
        case "tonal":    return M3Color.onSecondaryContainer
        case "elevated": return M3Color.primary
        case "outlined": return M3Color.primary
        case "text":     return M3Color.primary
        default:         return M3Color.onPrimary
        }
    }

    readonly property color _borderColor: {
        if (variant !== "outlined") return "transparent"
        if (!root.enabled) return M3Color.disabledOutline
        if (root.checkable && root.checked) return "transparent"
        return root.visualFocus ? M3Color.primary : M3Color.outline
    }

    readonly property bool _showShadow: variant === "elevated" && root.enabled && enableElevationShadow

    // =========================================================================
    // 4. Control 幾何、互動與鍵盤焦點設定
    // =========================================================================
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus

    topInset: _vInset
    bottomInset: _vInset
    topPadding: _vInset
    bottomPadding: _vInset
    leftPadding:  _hasLeading ? _iconSidePadH : _basePadH
    rightPadding: _hasTrailing ? _iconSidePadH : _basePadH

    implicitWidth: Math.max(
        implicitBackgroundWidth + leftInset + rightInset,
        implicitContentWidth + leftPadding + rightPadding
    )
    implicitHeight: Math.max(
        implicitBackgroundHeight + topInset + bottomInset,
        implicitContentHeight + topPadding + bottomPadding
    )

    onPressed: {
        // 滑鼠／觸控按下時依實際座標擴散水波紋；鍵盤空白鍵則由 M3StateLayer 自動從中心擴散
        if (pressX > 0 || pressY > 0) {
            let rx = Math.max(0, Math.min(bg.width, pressX - leftInset))
            let ry = Math.max(0, Math.min(bg.height, pressY - topInset))
            stateLayer.triggerRipple(rx, ry)
        }
    }

    // =========================================================================
    // 5. 背景層（容器、Elevated 陰影與 M3StateLayer）
    // =========================================================================
    background: Item {
        id: bg
        implicitWidth: M3Spacing.scaled(64)
        implicitHeight: root._visualHeight

        Rectangle {
            id: bgRect
            anchors.fill: parent
            visible: !root._showShadow
            color: root._containerColor
            radius: root._targetRadius
            border.width: root.variant === "outlined" ? 1 : 0
            border.color: root._borderColor

            Behavior on radius {
                NumberAnimation {
                    duration: M3Motion.fastSpatialDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: M3Motion.fastSpatialCurve
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: M3Motion.fastEffectsDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: M3Motion.fastEffectsCurve
                }
            }
        }

        // 僅在 elevated 變體啟用，且單獨套用於背景矩形（不重繪前景文字與水波紋）
        MultiEffect {
            anchors.fill: bgRect
            source: bgRect
            visible: root._showShadow
            autoPaddingEnabled: true
            shadowEnabled: true
            shadowColor: M3Color.withAlpha(M3Color.shadow, M3Color.isDark ? 0.45 : 0.18)
            shadowBlur: 0.35
            shadowHorizontalOffset: 0
            shadowVerticalOffset: root.hovered && !root.down ? 2 : 1
        }

        M3StateLayer {
            id: stateLayer
            radius: bgRect.radius
            stateColor: root._contentColor
            hovered: root.hovered
            pressed: root.down
            focused: root.visualFocus
            showFocusRing: root.visualFocus
            enableRipple: root.enableRipple
        }
    }

    // =========================================================================
    // 6. 前景內容（Leading Icon + M3Text + Trailing Icon）
    // =========================================================================
    contentItem: Item {
        implicitWidth: contentRow.implicitWidth
        implicitHeight: contentRow.implicitHeight

        Row {
            id: contentRow
            anchors.centerIn: parent
            spacing: root._itemGap

            M3Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: root._hasLeading
                iconName: root.iconName
                size: root._iconSize
                color: root._contentColor
                filled: root.iconFilled
            }

            M3Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: root._hasText
                text: root.text
                role: root._textRole
                textColor: root._contentColor
                elide: Text.ElideRight
            }

            M3Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: root._hasTrailing
                iconName: root.trailingIconName
                size: root._iconSize
                color: root._contentColor
                filled: root.iconFilled
            }
        }
    }
}