import QtQuick
import QtQuick.Layouts

FocusScope {
    id: root

    // =========================================================================
    // 1. M3 輸入框樣式與內容屬性
    // =========================================================================
    // 兩種 M3 標準變體："filled" | "outlined"
    property string variant: "filled"

    property string label: ""
    property string placeholderText: ""
    property string prefixText: ""
    property string suffixText: ""
    property string supportingText: ""
    property string errorText: ""
    property bool error: false

    // 圖示與互動設定
    property string leadingIconName: ""
    property string trailingIconName: ""
    property bool leadingIconClickable: false
    property bool trailingIconClickable: false
    property bool clearable: false                // 聚焦且有內容時自動顯示清除按鈕
    property bool showErrorIcon: true             // 錯誤狀態且無自訂尾端圖示時自動顯示錯誤圖示

    // 標籤與輔助列排版控制
    property bool alwaysFloatLabel: false
    property bool showCounter: false              // 需搭配 maximumLength（小於 32767）顯示字數統計
    property bool reserveSupportingSpace: false   // 開啟後即使無錯誤訊息也預留高度，防止表單跳動
    property bool enableRipple: true

    // 透傳原生 TextInput 常用屬性與方法
    property alias text: input.text
    property alias echoMode: input.echoMode
    property alias validator: input.validator
    property alias inputMethodHints: input.inputMethodHints
    property alias maximumLength: input.maximumLength
    property alias readOnly: input.readOnly
    property alias acceptableInput: input.acceptableInput
    property alias cursorPosition: input.cursorPosition
    property alias selectedText: input.selectedText
    property alias inputItem: input

    signal accepted()
    signal editingFinished()
    signal textEdited()
    signal cleared()
    signal leadingIconClicked()
    signal trailingIconClicked()

    function clear() {
        input.clear()
        root.cleared()
    }

    function selectAll() {
        input.selectAll()
    }

    // =========================================================================
    // 2. 內部狀態計算與 M3 語意配色矩陣
    // =========================================================================
    readonly property bool _isOutlined: variant === "outlined"
    readonly property bool _isError:    error || errorText.length > 0
    readonly property bool _hasLabel:   label.length > 0
    readonly property bool _isFloated:  activeFocus || input.text.length > 0 || alwaysFloatLabel
    readonly property bool _isHovered:  boxHover.hovered && enabled

    readonly property bool _hasLeading: leadingIconName.length > 0
    readonly property bool _showAutoErrorIcon: _isError && showErrorIcon && trailingIconName.length === 0
    readonly property bool _showClearIcon: clearable && enabled && !readOnly
        && input.text.length > 0 && (activeFocus || _isHovered)
        && trailingIconName.length === 0 && !_showAutoErrorIcon

    readonly property string _effectiveTrailingIcon: {
        if (trailingIconName.length > 0) return trailingIconName
        if (_showAutoErrorIcon)          return "error"
        if (_showClearIcon)              return "cancel"
        return ""
    }
    readonly property bool _hasTrailing: _effectiveTrailingIcon.length > 0
    readonly property bool _trailingInteractive: enabled && (_showClearIcon || (trailingIconName.length > 0 && trailingIconClickable))

    readonly property bool _hasCounter: showCounter && input.maximumLength > 0 && input.maximumLength < 32767
    readonly property string _activeSupportingText: (_isError && errorText.length > 0) ? errorText : supportingText
    readonly property bool _showSupportingRow: reserveSupportingSpace || _activeSupportingText.length > 0 || _hasCounter

    // M3 幾何尺寸權杖
    readonly property int _boxHeight:   M3Spacing.scaled(56)
    readonly property int _boxRadius:   M3Shape.textField
    readonly property int _iconSlotW:   M3Spacing.scaled(48)
    readonly property int _textLeftPad:  _hasLeading  ? M3Spacing.scaled(52) : M3Spacing.lg
    readonly property int _textRightPad: _hasTrailing ? M3Spacing.scaled(52) : M3Spacing.lg
    readonly property int _borderWidth: (activeFocus && enabled) ? 2 : 1

    // 配色規則（嚴格對齊 M3 Filled / Outlined 狀態矩陣）
    readonly property color _containerColor: {
        if (_isOutlined) return "transparent"
        if (!enabled)    return M3Color.withAlpha(M3Color.onSurface, 0.04)
        return M3Color.surfaceContainerHighest
    }

    readonly property color _indicatorColor: {
        if (!enabled)    return _isOutlined ? M3Color.disabledOutline : M3Color.disabledContent
        if (_isError)    return M3Color.error
        if (activeFocus) return M3Color.primary
        if (_isHovered)  return M3Color.onSurface
        return _isOutlined ? M3Color.outline : M3Color.onSurfaceVariant
    }

    readonly property color _labelColor: {
        if (!enabled)    return M3Color.disabledContent
        if (_isError)    return M3Color.error
        if (activeFocus) return M3Color.primary
        if (_isHovered && !_isFloated) return M3Color.onSurface
        return M3Color.onSurfaceVariant
    }

    readonly property color _trailingIconColor: {
        if (!enabled) return M3Color.disabledContent
        if (_isError && (_showAutoErrorIcon || trailingIconName.length > 0)) return M3Color.error
        return M3Color.onSurfaceVariant
    }

    readonly property color _supportingColor: {
        if (!enabled) return M3Color.disabledContent
        if (_isError) return M3Color.error
        return M3Color.onSurfaceVariant
    }

    implicitWidth: M3Spacing.scaled(280)
    implicitHeight: rootColumn.implicitHeight

    // =========================================================================
    // 3. 主版面（輸入盒體 + 輔助／錯誤訊息列）
    // =========================================================================
    Column {
        id: rootColumn
        width: parent.width
        spacing: 0

        // Outlined 模式預留 8dp 頂部空間，避免浮起標籤與上方元件重疊
        Item {
            width: 1
            height: (root._isOutlined && root._hasLabel) ? M3Spacing.sm : 0
            visible: height > 0
        }

        // ---------------------------------------------------------------------
        // 3-A. 56dp 輸入盒體
        // ---------------------------------------------------------------------
        Item {
            id: box
            width: parent.width
            height: root._boxHeight

            // Outlined 缺口幾何參數（純 QtQuick 實作真透明缺口）
            readonly property real _floatedLabelWidth: Math.min(
                floatingLabel.implicitWidth * 0.75,
                Math.max(0.0, width - M3Spacing.lg * 2)
            )
            property real _notchWidth: (root._isOutlined && root._hasLabel && root._isFloated)
                ? (_floatedLabelWidth + M3Spacing.xs * 2)
                : 0.0

            Behavior on _notchWidth {
                NumberAnimation {
                    duration: M3Motion.fastEffectsDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: M3Motion.fastEffectsCurve
                }
            }

            readonly property int _notchLeft: Math.max(root._boxRadius, Math.floor(M3Spacing.lg - M3Spacing.xs))
            readonly property int _notchRight: Math.min(
                Math.max(_notchLeft, Math.floor(width - root._boxRadius)),
                Math.ceil(_notchLeft + _notchWidth)
            )
            readonly property bool _useNotch: root._isOutlined && _notchWidth > 0.5 && _notchRight > _notchLeft

            HoverHandler {
                id: boxHover
            }

            // 點擊空白內距處自動聚焦至輸入框
            MouseArea {
                anchors.fill: parent
                enabled: root.enabled
                cursorShape: Qt.IBeamCursor
                onPressed: function(mouse) {
                    input.forceActiveFocus()
                    if (mouse.x >= root._textLeftPad) {
                        input.cursorPosition = input.text.length
                    }
                }
            }

            // [Filled 背景] 僅頂部圓角（需 Qt 6.7+；低於 6.7 請改為 radius: root._boxRadius）
            Rectangle {
                id: filledBg
                anchors.fill: parent
                visible: !root._isOutlined
                color: root._containerColor
                topLeftRadius:     M3Shape.textFieldCorners.topLeft
                topRightRadius:    M3Shape.textFieldCorners.topRight
                bottomLeftRadius:  M3Shape.textFieldCorners.bottomLeft
                bottomRightRadius: M3Shape.textFieldCorners.bottomRight

                // Filled 懸停 State Layer（8% 疊層）
                Rectangle {
                    anchors.fill: parent
                    color: M3Color.onSurface
                    opacity: (root._isHovered && !root.activeFocus) ? M3Color.stateHoverOpacity : 0.0
                    topLeftRadius:     parent.topLeftRadius
                    topRightRadius:    parent.topRightRadius
                    bottomLeftRadius:  parent.bottomLeftRadius
                    bottomRightRadius: parent.bottomRightRadius

                    Behavior on opacity {
                        NumberAnimation {
                            duration: M3Motion.stateLayerDuration
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: M3Motion.fastEffectsCurve
                        }
                    }
                }

                // Filled 底部指示線（1px <-> 2px）
                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: root._borderWidth
                    color: root._indicatorColor

                    Behavior on color {
                        ColorAnimation {
                            duration: M3Motion.fastEffectsDuration
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: M3Motion.fastEffectsCurve
                        }
                    }
                }
            }

            // [Outlined 完整外框] 未浮起時繪製單一完整邊框
            Rectangle {
                anchors.fill: parent
                visible: root._isOutlined && !box._useNotch
                color: "transparent"
                radius: root._boxRadius
                border.width: root._borderWidth
                border.color: root._indicatorColor

                Behavior on border.color {
                    ColorAnimation {
                        duration: M3Motion.fastEffectsDuration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: M3Motion.fastEffectsCurve
                    }
                }
            }

            // [Outlined 真透明缺口外框] 浮起時由左裁切 + 右裁切 + 底部中段拼出無縫透明缺口
            Item {
                anchors.fill: parent
                visible: box._useNotch

                // 左側裁切段
                Item {
                    x: 0
                    y: 0
                    width: box._notchLeft
                    height: parent.height
                    clip: true

                    Rectangle {
                        x: 0
                        y: 0
                        width: box.width
                        height: box.height
                        radius: root._boxRadius
                        color: "transparent"
                        border.width: root._borderWidth
                        border.color: root._indicatorColor
                    }
                }

                // 右側裁切段
                Item {
                    x: box._notchRight
                    y: 0
                    width: Math.max(0, box.width - box._notchRight)
                    height: parent.height
                    clip: true

                    Rectangle {
                        x: -box._notchRight
                        y: 0
                        width: box.width
                        height: box.height
                        radius: root._boxRadius
                        color: "transparent"
                        border.width: root._borderWidth
                        border.color: root._indicatorColor
                    }
                }

                // 缺口正下方底線補齊段（整數座標對齊，避免半透明框線重疊加深）
                Rectangle {
                    x: box._notchLeft
                    y: box.height - root._borderWidth
                    width: Math.max(0, box._notchRight - box._notchLeft)
                    height: root._borderWidth
                    color: root._indicatorColor
                }
            }

            // [Leading Icon 槽位]
            Item {
                id: leadingSlot
                visible: root._hasLeading
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: root._iconSlotW
                height: root._iconSlotW

                Item {
                    width: M3Spacing.scaled(40)
                    height: width
                    anchors.centerIn: parent

                    M3StateLayer {
                        visible: root.leadingIconClickable && root.enabled
                        radius: M3Shape.fullFor(height)
                        stateColor: M3Color.onSurfaceVariant
                        hovered: leadingMouse.containsMouse
                        pressed: leadingMouse.pressed
                        enableRipple: root.enableRipple
                    }

                    M3Icon {
                        anchors.centerIn: parent
                        iconName: root.leadingIconName
                        size: M3Spacing.iconMedium
                        color: root.enabled ? M3Color.onSurfaceVariant : M3Color.disabledContent
                    }
                }

                MouseArea {
                    id: leadingMouse
                    anchors.fill: parent
                    enabled: root.leadingIconClickable && root.enabled
                    hoverEnabled: enabled
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: root.leadingIconClicked()
                }
            }

            // [輸入內容區：Prefix + TextInput + Placeholder + Suffix]
            Item {
                id: inputArea
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: root._textLeftPad
                anchors.rightMargin: root._textRightPad
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.topMargin:    (!root._isOutlined && root._hasLabel) ? M3Spacing.scaled(24) : 0
                anchors.bottomMargin: (!root._isOutlined && root._hasLabel) ? M3Spacing.scaled(6)  : 0

                RowLayout {
                    anchors.fill: parent
                    spacing: M3Spacing.xxs

                    M3Text {
                        visible: root._isFloated && root.prefixText.length > 0
                        text: root.prefixText
                        role: "bodyLarge"
                        textColor: root.enabled ? M3Color.onSurfaceVariant : M3Color.disabledContent
                        verticalAlignment: Text.AlignVCenter
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        M3Text {
                            anchors.fill: parent
                            visible: input.text.length === 0
                                     && root.placeholderText.length > 0
                                     && (!root._hasLabel || root._isFloated)
                            text: root.placeholderText
                            role: "bodyLarge"
                            textColor: root.enabled ? M3Color.onSurfaceVariant : M3Color.disabledContent
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                        }

                        TextInput {
                            id: input
                            anchors.fill: parent
                            focus: true
                            enabled: root.enabled
                            clip: true
                            selectByMouse: true
                            activeFocusOnTab: true
                            verticalAlignment: TextInput.AlignVCenter
                            font: M3Typography.bodyLarge
                            color: root.enabled ? M3Color.onSurface : M3Color.disabledContent
                            selectionColor: M3Color.primaryContainer
                            selectedTextColor: M3Color.onPrimaryContainer

                            cursorDelegate: Rectangle {
                                visible: input.cursorVisible && input.activeFocus && !input.readOnly
                                width: 2
                                color: root._isError ? M3Color.error : M3Color.primary
                            }

                            onAccepted: root.accepted()
                            onEditingFinished: root.editingFinished()
                            onTextEdited: root.textEdited()
                        }
                    }

                    M3Text {
                        visible: root._isFloated && root.suffixText.length > 0
                        text: root.suffixText
                        role: "bodyLarge"
                        textColor: root.enabled ? M3Color.onSurfaceVariant : M3Color.disabledContent
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            // [Trailing Icon / Error / Clear 槽位]
            Item {
                id: trailingSlot
                visible: root._hasTrailing
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: root._iconSlotW
                height: root._iconSlotW

                Item {
                    width: M3Spacing.scaled(40)
                    height: width
                    anchors.centerIn: parent

                    M3StateLayer {
                        visible: root._trailingInteractive
                        radius: M3Shape.fullFor(height)
                        stateColor: root._trailingIconColor
                        hovered: trailingMouse.containsMouse
                        pressed: trailingMouse.pressed
                        enableRipple: root.enableRipple
                    }

                    M3Icon {
                        anchors.centerIn: parent
                        iconName: root._effectiveTrailingIcon
                        size: M3Spacing.iconMedium
                        color: root._trailingIconColor
                        filled: root._showAutoErrorIcon
                    }
                }

                MouseArea {
                    id: trailingMouse
                    anchors.fill: parent
                    enabled: root._trailingInteractive
                    hoverEnabled: enabled
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        if (root._showClearIcon) {
                            root.clear()
                            input.forceActiveFocus()
                        } else {
                            root.trailingIconClicked()
                        }
                    }
                }
            }

            // [浮動標籤] 透過 transformOrigin TopLeft 同步動畫 x / y / scale，避免字級跳動
            M3Text {
                id: floatingLabel
                visible: root._hasLabel
                text: root.label
                role: "bodyLarge"
                textColor: root._labelColor
                elide: Text.ElideRight
                transformOrigin: Item.TopLeft

                readonly property real _restingMaxW: Math.max(0.0, box.width - root._textLeftPad - root._textRightPad)
                readonly property real _floatedMaxW: root._isOutlined
                    ? Math.max(0.0, (box.width - M3Spacing.lg * 2) / 0.75)
                    : Math.max(0.0, _restingMaxW / 0.75)

                width: Math.min(implicitWidth, root._isFloated ? _floatedMaxW : _restingMaxW)
                scale: root._isFloated ? 0.75 : 1.0

                x: (root._isOutlined && root._isFloated) ? M3Spacing.lg : root._textLeftPad
                y: {
                    if (!root._isFloated) return (box.height - height) * 0.5
                    if (root._isOutlined) return -(height * 0.75) * 0.5
                    return M3Spacing.scaled(6)
                }

                Behavior on x {
                    NumberAnimation {
                        duration: M3Motion.fastSpatialDuration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: M3Motion.fastSpatialCurve
                    }
                }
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
                Behavior on textColor {
                    ColorAnimation {
                        duration: M3Motion.fastEffectsDuration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: M3Motion.fastEffectsCurve
                    }
                }
            }
        }

        // ---------------------------------------------------------------------
        // 3-B. 輔助說明／錯誤訊息與字數計數列
        // ---------------------------------------------------------------------
        Item {
            width: parent.width
            height: root._showSupportingRow
                ? (M3Spacing.xs + Math.max(supportingRow.implicitHeight, M3Typography.bodySmallLineHeight))
                : 0
            visible: root._showSupportingRow

            RowLayout {
                id: supportingRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: M3Spacing.xs
                anchors.leftMargin: M3Spacing.lg
                anchors.rightMargin: M3Spacing.lg
                spacing: M3Spacing.lg

                M3Text {
                    Layout.fillWidth: true
                    text: root._activeSupportingText
                    role: "bodySmall"
                    textColor: root._supportingColor
                    wrapMode: Text.WordWrap
                }

                M3Text {
                    visible: root._hasCounter
                    Layout.alignment: Qt.AlignTop
                    text: input.text.length + " / " + input.maximumLength
                    role: "bodySmall"
                    tabular: true
                    textColor: root._supportingColor
                }
            }
        }
    }
}