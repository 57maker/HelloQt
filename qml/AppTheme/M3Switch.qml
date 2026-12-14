import QtQuick
import QtQuick.Templates as T

T.Switch {
    id: root

    // =========================================================================
    // 1. M3 開關外觀與圖示設定
    // =========================================================================
    property bool showIcons: true
    property string checkedIconName: "check"
    // M3 規範：留空時未勾選圓球為 16dp；若填入 "close" 則自動切換為 24dp 帶圖示樣式
    property string uncheckedIconName: ""

    property bool enableRipple: true
    property bool enforceTouchTarget: true

    // =========================================================================
    // 2. M3 幾何尺寸與三段圓球形變計算
    // =========================================================================
    readonly property int _trackWidth:  M3Spacing.scaled(52)
    readonly property int _trackHeight: M3Spacing.scaled(32)
    readonly property int _borderWidth: M3Spacing.scaled(2)
    readonly property int _stateLayerSize: M3Spacing.scaled(40)
    readonly property int _iconSize: M3Spacing.scaled(16)

    readonly property bool _hasCheckedIcon:   showIcons && checkedIconName.length > 0
    readonly property bool _hasUncheckedIcon: showIcons && uncheckedIconName.length > 0
    readonly property bool _showCurrentIcon:  checked ? _hasCheckedIcon : _hasUncheckedIcon

    readonly property int _thumbSize: {
        if (root.down && root.enabled) return M3Spacing.scaled(28)
        if (root.checked)              return M3Spacing.scaled(24)
        return _hasUncheckedIcon ? M3Spacing.scaled(24) : M3Spacing.scaled(16)
    }

    readonly property int _vInset: enforceTouchTarget
        ? Math.max(0, Math.round((M3Spacing.minTouchTarget - _trackHeight) * 0.5))
        : 0

    // =========================================================================
    // 3. M3 語意配色矩陣（涵蓋啟用、互動強調與 Disabled 狀態）
    // =========================================================================
    readonly property color _trackColor: {
        if (!root.enabled) {
            return root.checked
                ? M3Color.withAlpha(M3Color.onSurface, 0.12)
                : M3Color.withAlpha(M3Color.surfaceContainerHighest, 0.12)
        }
        return root.checked ? M3Color.primary : M3Color.surfaceContainerHighest
    }

    readonly property color _trackBorderColor: {
        if (root.checked) return "transparent"
        return root.enabled ? M3Color.outline : M3Color.disabledOutline
    }

    readonly property color _thumbColor: {
        if (!root.enabled) {
            return root.checked ? M3Color.surface : M3Color.disabledContent
        }
        let activeInteraction = root.down || root.hovered || root.visualFocus
        if (root.checked) {
            return activeInteraction ? M3Color.primaryContainer : M3Color.onPrimary
        }
        return activeInteraction ? M3Color.onSurfaceVariant : M3Color.outline
    }

    readonly property color _iconColor: {
        if (!root.enabled) {
            return root.checked
                ? M3Color.disabledContent
                : M3Color.withAlpha(M3Color.surfaceContainerHighest, 0.38)
        }
        return root.checked ? M3Color.onPrimaryContainer : M3Color.surfaceContainerHighest
    }

    // =========================================================================
    // 4. Control 佈局與互動設定
    // =========================================================================
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    spacing: M3Spacing.md

    topPadding: _vInset
    bottomPadding: _vInset
    leftPadding:  (root.text.length > 0 && !root.mirrored) ? (_trackWidth + spacing) : 0
    rightPadding: (root.text.length > 0 &&  root.mirrored) ? (_trackWidth + spacing) : 0

    implicitWidth: root.text.length > 0
        ? (_trackWidth + spacing + contentItem.implicitWidth)
        : _trackWidth
    implicitHeight: Math.max(
        _trackHeight + topPadding + bottomPadding,
        root.text.length > 0 ? (contentItem.implicitHeight + topPadding + bottomPadding) : 0
    )

    // =========================================================================
    // 5. 開關主體（軌道 + 焦點框 + 40dp 圓形狀態層 + 形變圓球）
    // =========================================================================
    indicator: Item {
        id: switchIndicator
        x: root.mirrored ? (root.width - width) : 0
        y: (root.height - height) * 0.5
        implicitWidth: root._trackWidth
        implicitHeight: root._trackHeight
        width: implicitWidth
        height: implicitHeight

        readonly property real _minCenterX: height * 0.5
        readonly property real _maxCenterX: width - height * 0.5
        property real _thumbCenterX: _minCenterX + root.visualPosition * (_maxCenterX - _minCenterX)

        // 拖曳過程即時跟手；點擊與放開時套用 M3 Expressive 彈性曲線
        Behavior on _thumbCenterX {
            enabled: !(root.down && root.visualPosition > 0.01 && root.visualPosition < 0.99)
                     && !M3Motion.reducedMotion
            NumberAnimation {
                duration: M3Motion.fastSpatialDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: M3Motion.fastSpatialCurve
            }
        }

        // 軌道本體
        Rectangle {
            id: trackRect
            anchors.fill: parent
            radius: M3Shape.fullFor(height)
            color: root._trackColor
            border.width: root.checked ? 0 : root._borderWidth
            border.color: root._trackBorderColor

            Behavior on color {
                ColorAnimation {
                    duration: M3Motion.fastEffectsDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: M3Motion.fastEffectsCurve
                }
            }
        }

        // M3 Focus Ring（包覆於軌道外緣，外距 2dp、線寬 3dp）
        Rectangle {
            readonly property int _outset: M3Spacing.focusRingOffset + M3Spacing.focusRingWidth
            anchors.fill: trackRect
            anchors.margins: -_outset
            color: "transparent"
            border.width: M3Spacing.focusRingWidth
            border.color: M3Color.secondary
            radius: trackRect.radius + _outset
            visible: root.enabled && root.visualFocus
        }

        // 40dp 圓形 State Layer（跟隨圓球中心移動）
        Item {
            width: root._stateLayerSize
            height: root._stateLayerSize
            x: switchIndicator._thumbCenterX - width * 0.5
            y: (switchIndicator.height - height) * 0.5

            M3StateLayer {
                radius: M3Shape.fullFor(height)
                stateColor: root.checked ? M3Color.primary : M3Color.onSurface
                hovered: root.hovered
                pressed: root.down
                focused: root.visualFocus
                showFocusRing: false
                enableRipple: root.enableRipple
            }
        }

        // 形變圓球（16dp <-> 24dp <-> 28dp）
        Rectangle {
            id: thumbRect
            width: root._thumbSize
            height: root._thumbSize
            x: switchIndicator._thumbCenterX - width * 0.5
            y: (switchIndicator.height - height) * 0.5
            radius: M3Shape.fullFor(height)
            color: root._thumbColor

            Behavior on width {
                NumberAnimation {
                    duration: M3Motion.fastSpatialDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: M3Motion.fastSpatialCurve
                }
            }
            Behavior on height {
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

            M3Icon {
                anchors.centerIn: parent
                iconName: root.checked ? root.checkedIconName : root.uncheckedIconName
                size: root._iconSize
                color: root._iconColor
                weight: 600
                opacity: root._showCurrentIcon ? 1.0 : 0.0
                scale: root._showCurrentIcon ? 1.0 : 0.5

                Behavior on opacity {
                    NumberAnimation {
                        duration: M3Motion.fastEffectsDuration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: M3Motion.fastEffectsCurve
                    }
                }
                Behavior on scale {
                    NumberAnimation {
                        duration: M3Motion.fastSpatialDuration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: M3Motion.fastSpatialCurve
                    }
                }
            }
        }
    }

    // =========================================================================
    // 6. 選配文字標籤（未設 text 時自動隱藏）
    // =========================================================================
    contentItem: M3Text {
        visible: root.text.length > 0
        text: root.text
        role: "bodyLarge"
        textColor: M3Color.onSurface
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}