import QtQuick
import QtQuick.Templates as T

T.Slider {
    id: root

    // =========================================================================
    // 1. M3 Expressive 滑桿樣式與行為介面
    // =========================================================================
    // 軌道尺寸："xs" (16dp 標準預設) | "sm" (24dp) | "md" (40dp 強調大軌道，如音量/亮度)
    property string size: "xs"

    // 按壓／拖曳或鍵盤聚焦時，於拉柄上方顯示懸浮數值膠囊
    property bool showValueLabel: true
    // 非作用軌末端顯示 4dp Stop Indicator 停止點
    property bool showStopIndicator: true
    // 離散模式（stepSize > 0）時於軌道上顯示分段刻度點
    property bool showTicks: stepSize > 0

    // 自訂數值顯示格式函式（預設依 stepSize 自動決定整數或小數 1 位）
    property var valueFormatter: function(v) {
        if (root.stepSize >= 1.0) return Math.round(v).toString()
        if (root.stepSize > 0.0 && root.stepSize < 1.0) return v.toFixed(1)
        return Math.round(v).toString()
    }

    property bool enforceTouchTarget: true

    // =========================================================================
    // 2. M3 Expressive 幾何參數與幀同步動畫寬度
    // =========================================================================
    readonly property int _trackHeight: {
        if (size === "md") return M3Spacing.scaled(40)
        if (size === "sm") return M3Spacing.scaled(24)
        return M3Spacing.scaled(16)
    }

    readonly property int _handleHeight: {
        if (size === "md") return M3Spacing.scaled(52)
        return M3Spacing.scaled(44)
    }

    readonly property int _outerTrackRadius: {
        if (size === "md") return M3Shape.medium
        return M3Shape.small
    }
    readonly property int _innerTrackRadius: M3Spacing.scaled(2)
    readonly property int _trackGap:         M3Spacing.scaled(6)
    readonly property int _stopDotSize:      M3Spacing.scaled(4)
    readonly property int _handleSlotWidth:  M3Spacing.scaled(4)

    // 拉柄寬度：靜止 4dp，按壓或鍵盤聚焦時平滑收窄為 2dp（軌道斷口同步跟隨）
    property real _animatedHandleWidth: (root.enabled && (root.pressed || root.visualFocus))
        ? M3Spacing.scaled(2)
        : M3Spacing.scaled(4)

    Behavior on _animatedHandleWidth {
        NumberAnimation {
            duration: M3Motion.fastSpatialDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: M3Motion.fastSpatialCurve
        }
    }

    // 計算離散刻度數量（上限 50 避免過密步進影響效能）
    readonly property int _tickCount: {
        if (!root.showTicks || root.stepSize <= 0 || root.to <= root.from) return 0
        let count = Math.round((root.to - root.from) / root.stepSize) + 1
        return (count >= 2 && count <= 50) ? count : 0
    }

    // =========================================================================
    // 3. M3 語意配色規則
    // =========================================================================
    readonly property color _activeTrackColor:   root.enabled ? M3Color.primary : M3Color.disabledContent
    readonly property color _inactiveTrackColor: root.enabled ? M3Color.secondaryContainer : M3Color.disabledContainer
    readonly property color _handleColor:        root.enabled ? M3Color.primary : M3Color.disabledContent
    readonly property color _activeTickColor:    root.enabled ? M3Color.onPrimary : M3Color.surface
    readonly property color _inactiveTickColor:  root.enabled ? M3Color.primary : M3Color.disabledContent

    // =========================================================================
    // 4. Control 預設幾何與鍵盤設定
    // =========================================================================
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    live: true

    leftPadding:  M3Spacing.sm
    rightPadding: M3Spacing.sm
    topPadding:   0
    bottomPadding: 0

    implicitWidth: M3Spacing.scaled(220)
    implicitHeight: Math.max(
        _handleHeight,
        enforceTouchTarget ? M3Spacing.minTouchTarget : _handleHeight
    )

    // =========================================================================
    // 5. 斷開式雙段軌道、端點停止點與離散刻度
    // =========================================================================
    background: Item {
        id: trackBg
        x: root.leftPadding
        y: root.topPadding + (root.availableHeight - height) * 0.5
        width: root.availableWidth
        height: root._trackHeight

        readonly property real _handleCenterX: root._handleSlotWidth * 0.5
            + root.visualPosition * Math.max(0.0, width - root._handleSlotWidth)
        readonly property real _halfBar: root._animatedHandleWidth * 0.5
        readonly property real _gapLeftEdge:  _handleCenterX - _halfBar - root._trackGap
        readonly property real _gapRightEdge: _handleCenterX + _halfBar + root._trackGap

        // 作用中軌道（左側大圓角，右側貼近拉柄 2dp 小圓角，需 Qt 6.7+）
        Rectangle {
            id: activeTrack
            x: 0
            y: 0
            width: Math.max(0.0, trackBg._gapLeftEdge)
            height: parent.height
            visible: width >= 2.0
            color: root._activeTrackColor
            topLeftRadius:     root._outerTrackRadius
            bottomLeftRadius:  root._outerTrackRadius
            topRightRadius:    root._innerTrackRadius
            bottomRightRadius: root._innerTrackRadius

            Behavior on color {
                ColorAnimation {
                    duration: M3Motion.fastEffectsDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: M3Motion.fastEffectsCurve
                }
            }
        }

        // 非作用軌道（左側貼近拉柄 2dp 小圓角，右側大圓角，需 Qt 6.7+）
        Rectangle {
            id: inactiveTrack
            x: Math.min(trackBg.width, Math.max(0.0, trackBg._gapRightEdge))
            y: 0
            width: Math.max(0.0, trackBg.width - x)
            height: parent.height
            visible: width >= 2.0
            color: root._inactiveTrackColor
            topLeftRadius:     root._innerTrackRadius
            bottomLeftRadius:  root._innerTrackRadius
            topRightRadius:    root._outerTrackRadius
            bottomRightRadius: root._outerTrackRadius

            Behavior on color {
                ColorAnimation {
                    duration: M3Motion.fastEffectsDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: M3Motion.fastEffectsCurve
                }
            }
        }

        // 末端 Stop Indicator（4dp 圓點，同心對齊右端圓角，滑近時自動隱藏）
        Rectangle {
            readonly property real _centerX: trackBg.width - root._outerTrackRadius
            width: root._stopDotSize
            height: root._stopDotSize
            radius: width * 0.5
            x: _centerX - width * 0.5
            y: (trackBg.height - height) * 0.5
            color: root._inactiveTickColor
            visible: root.showStopIndicator
                     && root._tickCount === 0
                     && (_centerX - width * 0.5) > (inactiveTrack.x + 2.0)
        }

        // 離散刻度點（stepSize > 0 時自動繪製，落於斷口內的點自動隱藏）
        Repeater {
            model: root._tickCount
            delegate: Rectangle {
                required property int index
                readonly property real _normPos: index / Math.max(1, root._tickCount - 1)
                readonly property real _dotCenterX: root._handleSlotWidth * 0.5
                    + _normPos * Math.max(0.0, trackBg.width - root._handleSlotWidth)
                readonly property bool _isActiveSide: _dotCenterX < trackBg._handleCenterX
                readonly property bool _inHandleGap: Math.abs(_dotCenterX - trackBg._handleCenterX)
                    < (trackBg._halfBar + root._trackGap + root._stopDotSize * 0.5 + 1.0)

                width: root._stopDotSize
                height: root._stopDotSize
                radius: width * 0.5
                x: _dotCenterX - width * 0.5
                y: (trackBg.height - height) * 0.5
                color: _isActiveSide ? root._activeTickColor : root._inactiveTickColor
                visible: !_inHandleGap
            }
        }
    }

    // =========================================================================
    // 6. 條狀拉柄、焦點框與懸浮數值膠囊
    // =========================================================================
    handle: Item {
        id: sliderHandle
        x: root.leftPadding + root.visualPosition * (root.availableWidth - width)
        y: root.topPadding + (root.availableHeight - height) * 0.5
        implicitWidth: root._handleSlotWidth
        implicitHeight: root._handleHeight
        width: implicitWidth
        height: implicitHeight

        readonly property bool _showBubble: root.showValueLabel
            && root.enabled
            && (root.pressed || root.visualFocus)

        // 垂直細長條拉柄（4dp <-> 2dp）
        Rectangle {
            id: handleBar
            anchors.centerIn: parent
            width: root._animatedHandleWidth
            height: parent.height
            radius: width * 0.5
            color: root._handleColor

            Behavior on color {
                ColorAnimation {
                    duration: M3Motion.fastEffectsDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: M3Motion.fastEffectsCurve
                }
            }
        }

        // M3 Focus Ring（鍵盤聚焦時包覆於拉柄外圍）
        Rectangle {
            readonly property int _outset: M3Spacing.focusRingOffset + M3Spacing.focusRingWidth
            anchors.fill: handleBar
            anchors.margins: -_outset
            color: "transparent"
            border.width: M3Spacing.focusRingWidth
            border.color: M3Color.secondary
            radius: M3Shape.fullFor(width)
            visible: root.enabled && root.visualFocus
        }

        // 懸浮數值膠囊（M3 Inverse Surface 膠囊，支援等寬數字防跳動）
        Rectangle {
            id: valueBubble
            z: 10
            anchors.horizontalCenter: parent.horizontalCenter
            y: sliderHandle._showBubble ? -(height + M3Spacing.sm) : -(height)
            implicitWidth: Math.max(M3Spacing.scaled(44), bubbleText.implicitWidth + M3Spacing.md * 2)
            implicitHeight: M3Spacing.scaled(32)
            width: implicitWidth
            height: implicitHeight
            radius: M3Shape.fullFor(height)
            color: M3Color.inverseSurface
            opacity: sliderHandle._showBubble ? 1.0 : 0.0
            scale: sliderHandle._showBubble ? 1.0 : 0.82
            visible: opacity > 0.01

            Behavior on y {
                NumberAnimation {
                    duration: M3Motion.fastSpatialDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: M3Motion.fastSpatialCurve
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: M3Motion.fastSpatialDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: M3Motion.fastSpatialCurve
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: M3Motion.fastEffectsDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: M3Motion.fastEffectsCurve
                }
            }

            M3Text {
                id: bubbleText
                anchors.centerIn: parent
                text: root.valueFormatter ? root.valueFormatter(root.value) : Math.round(root.value).toString()
                role: "labelMedium"
                emphasized: true
                tabular: true
                textColor: M3Color.inverseOnSurface
            }
        }
    }
}