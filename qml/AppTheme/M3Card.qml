import QtQuick
import QtQuick.Templates as T
import QtQuick.Effects

T.Pane {
    id: root

    // =========================================================================
    // 1. M3 卡片樣式與互動介面
    // =========================================================================
    // 3 種 M3 標準變體："filled" | "elevated" | "outlined"
    property string variant: "filled"

    // 設為 true 時啟用可點擊模式（游標、鍵盤焦點、Hover/Ripple 回饋與 clicked 訊號）
    property bool interactive: false
    property bool dragged: false

    property int cardRadius: M3Shape.card       // 預設 medium (12dp)，大卡片可改 M3Shape.cardLarge
    property bool enableRipple: true
    property bool enableElevationShadow: true   // 低功耗硬體可設為 false 關閉高斯模糊陰影

    signal clicked()
    signal pressAndHold()

    // =========================================================================
    // 2. M3 表面色與邊框規則
    // =========================================================================
    readonly property color _containerColor: {
        if (!root.enabled) {
            if (variant === "outlined") return M3Color.surface
            if (variant === "elevated") return M3Color.withAlpha(M3Color.surface, 0.38)
            return M3Color.withAlpha(M3Color.surfaceVariant, 0.38)
        }
        switch (variant) {
        case "elevated": return M3Color.surfaceContainerLow
        case "outlined": return M3Color.surface
        case "filled":
        default:         return M3Color.surfaceContainerHighest
        }
    }

    readonly property color _borderColor: {
        if (variant !== "outlined") return "transparent"
        if (!root.enabled) return M3Color.disabledOutline
        return root.visualFocus ? M3Color.outline : M3Color.outlineVariant
    }

    readonly property bool _showShadow: variant === "elevated" && root.enabled && enableElevationShadow

    // =========================================================================
    // 3. Pane 留白與鍵盤操作
    // =========================================================================
    padding: M3Spacing.cardPadding
    implicitWidth: Math.max(
        implicitBackgroundWidth + leftInset + rightInset,
        contentWidth + leftPadding + rightPadding
    )
    implicitHeight: Math.max(
        implicitBackgroundHeight + topInset + bottomInset,
        contentHeight + topPadding + bottomPadding
    )
    hoverEnabled: interactive
    activeFocusOnTab: interactive

    Keys.onSpacePressed: function(event) {
        if (root.interactive && root.enabled) {
            stateLayer.triggerRipple(bg.width * 0.5, bg.height * 0.5)
            root.clicked()
            event.accepted = true
        }
    }

    Keys.onReturnPressed: function(event) {
        if (root.interactive && root.enabled) {
            stateLayer.triggerRipple(bg.width * 0.5, bg.height * 0.5)
            root.clicked()
            event.accepted = true
        }
    }

    // =========================================================================
    // 4. 背景層（容器、Elevated 陰影、互動感測與 M3StateLayer）
    // =========================================================================
    background: Item {
        id: bg

        Rectangle {
            id: cardBgRect
            anchors.fill: parent
            visible: !root._showShadow
            color: root._containerColor
            radius: root.cardRadius
            border.width: root.variant === "outlined" ? 1 : 0
            border.color: root._borderColor

            Behavior on color {
                ColorAnimation {
                    duration: M3Motion.fastEffectsDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: M3Motion.fastEffectsCurve
                }
            }
        }

        MultiEffect {
            anchors.fill: cardBgRect
            source: cardBgRect
            visible: root._showShadow
            autoPaddingEnabled: true
            shadowEnabled: true
            shadowColor: M3Color.withAlpha(M3Color.shadow, M3Color.isDark ? 0.48 : 0.16)
            shadowBlur: root.dragged ? 0.55 : 0.35
            shadowHorizontalOffset: 0
            shadowVerticalOffset: root.dragged ? 6 : (root.hovered && root.interactive ? 3 : 1)
        }

        // 置於背景層，不攔截卡片內部子按鈕的點擊事件
        MouseArea {
            id: cardMouseArea
            anchors.fill: parent
            enabled: root.interactive && root.enabled
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onPressed: function(mouse) {
                stateLayer.triggerRipple(mouse.x, mouse.y)
            }
            onClicked: root.clicked()
            onPressAndHold: root.pressAndHold()
        }

        M3StateLayer {
            id: stateLayer
            visible: root.interactive
            enabled: root.interactive && root.enabled
            radius: root.cardRadius
            stateColor: M3Color.onSurface
            hovered: root.hovered
            pressed: cardMouseArea.pressed
            focused: root.visualFocus
            showFocusRing: root.visualFocus
            dragged: root.dragged
            enableRipple: root.enableRipple
        }
    }
}