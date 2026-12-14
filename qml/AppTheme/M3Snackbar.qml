import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import QtQuick.Effects

T.Popup {
    id: root

    // =========================================================================
    // 1. 公開設定屬性
    // =========================================================================
    // 水平停靠位置："center"（標準預設） | "left" | "right"
    property string horizontalAlignment: "center"
    bottomMargin: M3Spacing.lg
    property int horizontalMargin: M3Spacing.lg
    property int minSnackbarWidth: M3Spacing.scaled(288)
    property int maxSnackbarWidth: M3Spacing.scaled(560)

    // 預設自動關閉時間（毫秒）；設為 0 代表持續顯示直到使用者點擊動作或關閉
    property int defaultDuration: 4000
    property bool enableRipple: true
    property bool enableElevationShadow: true

    // =========================================================================
    // 2. 內部當前顯示狀態與 FIFO 佇列
    // =========================================================================
    property string _message: ""
    property string _actionText: ""
    property string _iconName: ""
    property color  _iconColor: M3Color.inverseOnSurface
    property bool   _showCloseIcon: false
    property bool   _longerAction: false
    property int    _currentDuration: defaultDuration
    property var    _actionCallback: null
    property bool   _dismissedByUser: false
    property var    _queue: []

    // 動畫專用偏移量（避免 Transition 覆寫 y 的響應式綁定）
    property real _slideOffset: 0.0

    signal actionTriggered(string actionText)
    signal dismissed(bool byUser)

    // =========================================================================
    // 3. 公開呼叫 API
    // =========================================================================
    // 用法：
    //   snackbar.show("已儲存設定")
    //   snackbar.show("已移除裝置", "復原", { duration: 5000, showCloseIcon: true, actionCallback: function() { ... } })
    //   options 支援欄位：duration, showCloseIcon, longerAction, iconName, iconColor, actionCallback, replace
    function show(message, actionText, options) {
        let opts = options ? options : ({})
        let entry = {
            message: message ? String(message) : "",
            actionText: actionText ? String(actionText) : "",
            duration: (opts.duration !== undefined) ? Number(opts.duration) : root.defaultDuration,
            showCloseIcon: opts.showCloseIcon === true,
            longerAction: opts.longerAction === true,
            iconName: opts.iconName ? String(opts.iconName) : "",
            iconColor: (opts.iconColor !== undefined && opts.iconColor !== null) ? opts.iconColor : M3Color.inverseOnSurface,
            actionCallback: (typeof opts.actionCallback === "function") ? opts.actionCallback : null
        }

        if (opts.replace === true) {
            _queue = []
            _loadEntry(entry)
            if (!root.opened) {
                root.open()
            } else {
                autoDismissTimer.restart()
            }
            return
        }

        if (root.opened || root.visible) {
            _queue.push(entry)
        } else {
            _loadEntry(entry)
            root.open()
        }
    }

    function dismiss() {
        autoDismissTimer.stop()
        _dismissedByUser = true
        root.close()
    }

    function clearQueue() {
        _queue = []
        dismiss()
    }

    function _loadEntry(entry) {
        _message = entry.message
        _actionText = entry.actionText
        _currentDuration = entry.duration
        _showCloseIcon = entry.showCloseIcon
        _longerAction = entry.longerAction
        _iconName = entry.iconName
        _iconColor = entry.iconColor
        _actionCallback = entry.actionCallback
        _dismissedByUser = false
    }

    // =========================================================================
    // 4. 非模態 Overlay 定位與進出動效
    // =========================================================================
    readonly property real _overlayW: T.Overlay.overlay ? T.Overlay.overlay.width  : 640
    readonly property real _overlayH: T.Overlay.overlay ? T.Overlay.overlay.height : 480
    readonly property real _clampedMaxW: Math.max(
        M3Spacing.scaled(200),
        Math.min(maxSnackbarWidth, _overlayW - horizontalMargin * 2)
    )
    readonly property real _targetY: Math.max(horizontalMargin, _overlayH - height - bottomMargin)
    readonly property bool _showShadow: enableElevationShadow

    parent: T.Overlay.overlay
    modal: false
    dim: false
    focus: false
    padding: 0
    closePolicy: T.Popup.NoAutoClose

    x: {
        if (horizontalAlignment === "left")  return horizontalMargin
        if (horizontalAlignment === "right") return Math.max(horizontalMargin, _overlayW - width - horizontalMargin)
        return Math.round((_overlayW - width) * 0.5)
    }
    y: _targetY + _slideOffset

    implicitWidth: Math.max(
        Math.min(minSnackbarWidth, _clampedMaxW),
        Math.min(_clampedMaxW, mainLayout.implicitWidth)
    )
    implicitHeight: Math.max(M3Spacing.minTouchTarget, mainLayout.implicitHeight)

    onOpened: {
        if (_currentDuration > 0) {
            autoDismissTimer.restart()
        }
    }

    onClosed: {
        autoDismissTimer.stop()
        root.dismissed(_dismissedByUser)
        if (_queue.length > 0) {
            let nextEntry = _queue.shift()
            _loadEntry(nextEntry)
            Qt.callLater(function() { root.open() })
        }
    }

    // 滑鼠懸停於提示列時自動暫停倒數，移開後重新計時（M3 無障礙規範）
    Timer {
        id: autoDismissTimer
        interval: Math.max(100, root._currentDuration)
        repeat: false
        running: root.opened && root._currentDuration > 0 && !snackHover.hovered
        onTriggered: {
            root._dismissedByUser = false
            root.close()
        }
    }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "opacity"
                from: 0.0
                to: 1.0
                duration: M3Motion.fastEffectsDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: M3Motion.fastEffectsCurve
            }
            NumberAnimation {
                target: root
                property: "_slideOffset"
                from: M3Spacing.lg
                to: 0.0
                duration: M3Motion.fastSpatialDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: M3Motion.fastSpatialCurve
            }
        }
    }

    exit: Transition {
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "opacity"
                from: 1.0
                to: 0.0
                duration: M3Motion.fastEffectsDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: M3Motion.fastEffectsCurve
            }
            NumberAnimation {
                target: root
                property: "_slideOffset"
                from: 0.0
                to: M3Spacing.sm
                duration: M3Motion.fastEffectsDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: M3Motion.fastEffectsCurve
            }
        }
    }

    // =========================================================================
    // 5. 背景層（inverseSurface + 4dp 圓角 + Level 3 陰影）
    // =========================================================================
    background: Item {
        Rectangle {
            id: snackBgRect
            anchors.fill: parent
            visible: !root._showShadow
            radius: M3Shape.extraSmall
            color: M3Color.inverseSurface
        }

        MultiEffect {
            anchors.fill: snackBgRect
            source: snackBgRect
            visible: root._showShadow
            autoPaddingEnabled: true
            shadowEnabled: true
            shadowColor: M3Color.withAlpha(M3Color.shadow, M3Color.isDark ? 0.55 : 0.28)
            shadowBlur: 0.55
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 4
        }
    }

    // =========================================================================
    // 6. 內容區（單／雙行內文 + Inverse Primary 動作鈕 + 關閉鈕）
    // =========================================================================
    contentItem: Item {
        implicitWidth: mainLayout.implicitWidth
        implicitHeight: mainLayout.implicitHeight

        HoverHandler {
            id: snackHover
        }

        // 內嵌標準動作按鈕（使用 M3Color.inversePrimary 與 StateLayer）
        component SnackActionButton: Item {
            id: actBtn
            implicitWidth: Math.max(M3Spacing.scaled(48), actText.implicitWidth + M3Spacing.md * 2)
            implicitHeight: M3Spacing.scaled(36)

            M3StateLayer {
                id: actState
                radius: M3Shape.fullFor(height)
                stateColor: M3Color.inversePrimary
                hovered: actMouse.containsMouse
                pressed: actMouse.pressed
                enableRipple: root.enableRipple
            }

            M3Text {
                id: actText
                anchors.centerIn: parent
                text: root._actionText
                role: "labelLarge"
                emphasized: true
                textColor: M3Color.inversePrimary
            }

            MouseArea {
                id: actMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPressed: function(mouse) {
                    actState.triggerRipple(mouse.x, mouse.y)
                }
                onClicked: {
                    let cb = root._actionCallback
                    let txt = root._actionText
                    root._dismissedByUser = true
                    autoDismissTimer.stop()
                    root.close()
                    if (cb) cb()
                    root.actionTriggered(txt)
                }
            }
        }

        ColumnLayout {
            id: mainLayout
            anchors.fill: parent
            spacing: 0

            // 主橫列：選配圖示 + 訊息文字 +（一般模式下）動作鈕 + 關閉鈕
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: M3Spacing.lg
                Layout.rightMargin: (root._showCloseIcon || (root._actionText.length > 0 && !root._longerAction))
                    ? M3Spacing.sm
                    : M3Spacing.lg
                Layout.topMargin: M3Spacing.sm
                Layout.bottomMargin: (root._longerAction && root._actionText.length > 0) ? M3Spacing.xs : M3Spacing.sm
                spacing: M3Spacing.sm

                M3Icon {
                    visible: root._iconName.length > 0
                    Layout.alignment: Qt.AlignVCenter
                    iconName: root._iconName
                    size: M3Spacing.iconSmall
                    color: root._iconColor
                    filled: true
                }

                M3Text {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    Layout.topMargin: M3Spacing.xs
                    Layout.bottomMargin: M3Spacing.xs
                    text: root._message
                    role: "bodyMedium"
                    textColor: M3Color.inverseOnSurface
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }

                SnackActionButton {
                    visible: root._actionText.length > 0 && !root._longerAction
                    Layout.alignment: Qt.AlignVCenter
                }

                // 選配關閉圖示鈕（40dp 圓形 StateLayer）
                Item {
                    visible: root._showCloseIcon
                    Layout.preferredWidth: M3Spacing.scaled(40)
                    Layout.preferredHeight: M3Spacing.scaled(40)
                    Layout.alignment: Qt.AlignVCenter

                    M3StateLayer {
                        id: closeState
                        radius: M3Shape.fullFor(height)
                        stateColor: M3Color.inverseOnSurface
                        hovered: closeMouse.containsMouse
                        pressed: closeMouse.pressed
                        enableRipple: root.enableRipple
                    }

                    M3Icon {
                        anchors.centerIn: parent
                        iconName: "close"
                        size: M3Spacing.iconMedium
                        color: M3Color.inverseOnSurface
                    }

                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPressed: function(mouse) {
                            closeState.triggerRipple(mouse.x, mouse.y)
                        }
                        onClicked: root.dismiss()
                    }
                }
            }

            // 長動作按鈕換行列（longerAction: true 時啟用）
            RowLayout {
                visible: root._longerAction && root._actionText.length > 0
                Layout.fillWidth: true
                Layout.leftMargin: M3Spacing.lg
                Layout.rightMargin: M3Spacing.sm
                Layout.bottomMargin: M3Spacing.sm

                Item { Layout.fillWidth: true }
                SnackActionButton {}
            }
        }
    }
}