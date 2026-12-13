import QtQuick
import QtQuick.Effects

Item {
    id: root

    // =========================================================================
    // 1. 外部綁定屬性
    // =========================================================================
    // 疊層與水波紋基準色（依 M3 規範應傳入元件的前景內容色，如 onPrimary / onSurface）
    property color stateColor: M3Color.onSurface
    // 同步父容器圓角，確保疊層與水波紋完美貼合圓角邊界
    property real radius: 0

    property bool hovered: false
    property bool pressed: false
    property bool focused: false         // 是否呈現焦點 State Layer (10%)
    property bool showFocusRing: false   // 是否呈現 3dp 外框 Focus Ring（鍵盤／旋鈕導覽用）
    property bool dragged: false

    property bool enableRipple: true
    property color focusRingColor: M3Color.secondary

    anchors.fill: parent

    // =========================================================================
    // 2. 公開水波紋控制 API（支援精確點擊座標，亦可只綁定 pressed 自動由中心擴散）
    // =========================================================================
    property bool _rippleActive: false
    property bool _rippleManual: false
    property real _rippleX: width * 0.5
    property real _rippleY: height * 0.5
    property real _rippleMaxRadius: 0.0

    function triggerRipple(pressX, pressY) {
        if (!enabled || !enableRipple || M3Motion.reducedMotion) return
        _rippleManual = true
        _startRipple(pressX, pressY)
    }

    function releaseRipple() {
        if (!_rippleActive) return
        rippleFadeAnim.start()
    }

    function _startRipple(px, py) {
        rippleFadeAnim.stop()
        rippleExpandAnim.stop()

        _rippleX = px
        _rippleY = py
        let dx = Math.max(px, width - px)
        let dy = Math.max(py, height - py)
        _rippleMaxRadius = Math.sqrt(dx * dx + dy * dy)

        rippleCircle.radiusProgress = 0.0
        rippleCircle.opacity = M3Color.statePressedOpacity
        _rippleActive = true
        rippleExpandAnim.start()
    }

    onPressedChanged: {
        if (pressed) {
            if (!_rippleManual && enabled && enableRipple && !M3Motion.reducedMotion) {
                _startRipple(width * 0.5, height * 0.5)
            }
        } else {
            _rippleManual = false
            releaseRipple()
        }
    }

    // =========================================================================
    // 3. M3 State Layer 平面狀態疊層（Hover / Focus / Dragged / 無波紋按壓）
    // =========================================================================
    readonly property real _overlayOpacity: {
        if (!enabled) return 0.0
        if (dragged) return M3Color.stateDraggedOpacity
        if (pressed) return (enableRipple && !M3Motion.reducedMotion) ? 0.0 : M3Color.statePressedOpacity
        if (focused) return M3Color.stateFocusOpacity
        if (hovered) return M3Color.stateHoverOpacity
        return 0.0
    }

    Rectangle {
        id: stateOverlay
        anchors.fill: parent
        radius: root.radius
        color: root.stateColor
        opacity: root._overlayOpacity

        Behavior on opacity {
            NumberAnimation {
                duration: M3Motion.stateLayerDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: M3Motion.fastEffectsCurve
            }
        }
    }

    // =========================================================================
    // 4. 圓角裁切水波紋（僅在 _rippleActive 時啟用 MultiEffect 遮罩）
    // =========================================================================
    Item {
        id: rippleHost
        anchors.fill: parent
        visible: false
        layer.enabled: root._rippleActive

        Rectangle {
            id: rippleCircle
            property real radiusProgress: 0.0
            readonly property real currentRadius: root._rippleMaxRadius * radiusProgress

            x: root._rippleX - currentRadius
            y: root._rippleY - currentRadius
            width: currentRadius * 2
            height: currentRadius * 2
            radius: currentRadius
            color: root.stateColor
            opacity: 0.0
        }
    }

    Rectangle {
        id: rippleMask
        anchors.fill: parent
        radius: root.radius
        visible: false
        layer.enabled: root._rippleActive
        layer.smooth: true
    }

    MultiEffect {
        anchors.fill: parent
        source: rippleHost
        maskEnabled: true
        maskSource: rippleMask
        visible: root._rippleActive
    }

    NumberAnimation {
        id: rippleExpandAnim
        target: rippleCircle
        property: "radiusProgress"
        from: 0.0
        to: 1.0
        duration: M3Motion.rippleExpandDuration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: M3Motion.defaultEffectsCurve
    }

    NumberAnimation {
        id: rippleFadeAnim
        target: rippleCircle
        property: "opacity"
        to: 0.0
        duration: M3Motion.rippleFadeDuration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: M3Motion.fastEffectsCurve
        onFinished: {
            if (!root.pressed) {
                rippleExpandAnim.stop()
                root._rippleActive = false
            }
        }
    }

    // =========================================================================
    // 5. M3 標準 Focus Ring（外距 2dp、線寬 3dp，同心外擴圓角）
    // =========================================================================
    Rectangle {
        id: focusRing
        readonly property int _outset: M3Spacing.focusRingOffset + M3Spacing.focusRingWidth

        anchors.fill: parent
        anchors.margins: -_outset
        color: "transparent"
        border.width: M3Spacing.focusRingWidth
        border.color: root.focusRingColor
        radius: root.radius > 0 ? (root.radius + _outset) : M3Shape.extraSmall
        visible: root.enabled && root.showFocusRing
    }
}