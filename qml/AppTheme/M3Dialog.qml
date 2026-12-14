import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import QtQuick.Effects

T.Popup {
    id: root

    // =========================================================================
    // 1. M3 對話框內容與操作介面
    // =========================================================================
    property string iconName: ""
    property color iconColor: M3Color.secondary
    property string title: ""
    property string message: ""

    // 底部標準操作按鈕（留空即隱藏該按鈕）
    property string confirmText: "確定"
    property string cancelText: "取消"
    property string confirmVariant: "text"   // "text"(M3 標準預設) | "filled" | "tonal"
    property bool confirmEnabled: true
    property bool closeOnAccept: true        // 表單驗證未過時可設為 false，改由外部手動呼叫 close()

    // 強制顯示內容上下分隔線（若未開啟，內容超出高度可捲動時仍會自動顯示）
    property bool showDividers: false
    property bool enableElevationShadow: true

    // 允許直接在 M3Dialog { ... } 內放入自訂表單元件（如 M3TextField / M3Switch）
    default property alias bodyData: customBody.data
    // 額外自訂底部按鈕插槽（置於標準按鈕左側）
    property alias extraActions: extraActionsRow.data

    signal accepted()
    signal rejected()

    // =========================================================================
    // 2. 幾何約束與狀態判斷
    // =========================================================================
    readonly property real _overlayW: T.Overlay.overlay ? T.Overlay.overlay.width  : 640
    readonly property real _overlayH: T.Overlay.overlay ? T.Overlay.overlay.height : 480
    readonly property int _minDialogW: M3Spacing.scaled(280)
    readonly property int _maxDialogW: Math.min(
        M3Spacing.scaled(560),
        Math.max(_minDialogW, Math.floor(_overlayW - M3Spacing.xl * 2))
    )
    readonly property int _maxBodyHeight: Math.max(
        M3Spacing.scaled(120),
        Math.floor(_overlayH - M3Spacing.scaled(240))
    )

    readonly property bool _hasIcon:    iconName.length > 0
    readonly property bool _hasTitle:   title.length > 0
    readonly property bool _hasMessage: message.length > 0
    readonly property bool _hasCustom:  customBody.children.length > 0
    readonly property bool _hasBody:    _hasMessage || _hasCustom
    readonly property bool _hasActions: cancelText.length > 0 || confirmText.length > 0 || extraActionsRow.children.length > 0
    readonly property bool _isScrollable: bodyFlickable.contentHeight > bodyFlickable.height + 1
    readonly property bool _showShadow: enableElevationShadow

    // =========================================================================
    // 3. Popup 居中、遮罩與 M3 Expressive 進出動效
    // =========================================================================
    anchors.centerIn: T.Overlay.overlay
    modal: true
    dim: true
    focus: true
    padding: 0
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside

    implicitWidth: Math.max(_minDialogW, Math.min(_maxDialogW, mainColumn.implicitWidth))
    implicitHeight: Math.min(
        Math.max(M3Spacing.scaled(120), _overlayH - M3Spacing.xl * 2),
        mainColumn.implicitHeight
    )

    T.Overlay.modal: Rectangle {
        color: M3Color.withAlpha(M3Color.scrim, 0.32)
    }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation {
                property: "opacity"
                from: 0.0
                to: 1.0
                duration: M3Motion.fastEffectsDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: M3Motion.fastEffectsCurve
            }
            NumberAnimation {
                property: "scale"
                from: 0.90
                to: 1.0
                duration: M3Motion.fastSpatialDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: M3Motion.fastSpatialCurve
            }
        }
    }

    exit: Transition {
        ParallelAnimation {
            NumberAnimation {
                property: "opacity"
                from: 1.0
                to: 0.0
                duration: M3Motion.fastEffectsDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: M3Motion.fastEffectsCurve
            }
            NumberAnimation {
                property: "scale"
                from: 1.0
                to: 0.94
                duration: M3Motion.fastEffectsDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: M3Motion.fastEffectsCurve
            }
        }
    }

    // =========================================================================
    // 4. 背景層（surfaceContainerHigh + 28dp 圓角 + Level 3 陰影）
    // =========================================================================
    background: Item {
        Rectangle {
            id: dialogBgRect
            anchors.fill: parent
            visible: !root._showShadow
            radius: M3Shape.dialog
            color: M3Color.surfaceContainerHigh
        }

        MultiEffect {
            anchors.fill: dialogBgRect
            source: dialogBgRect
            visible: root._showShadow
            autoPaddingEnabled: true
            shadowEnabled: true
            shadowColor: M3Color.withAlpha(M3Color.shadow, M3Color.isDark ? 0.55 : 0.24)
            shadowBlur: 0.60
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 4
        }
    }

    // =========================================================================
    // 5. 內容結構（Header -> 可捲動 Body + 分隔線 -> Actions）
    // =========================================================================
    contentItem: ColumnLayout {
        id: mainColumn
        spacing: 0

        // --- Header（Hero Icon + Headline）---
        ColumnLayout {
            visible: root._hasIcon || root._hasTitle
            Layout.fillWidth: true
            Layout.topMargin: M3Spacing.dialogPadding
            Layout.leftMargin: M3Spacing.dialogPadding
            Layout.rightMargin: M3Spacing.dialogPadding
            Layout.bottomMargin: root._hasBody ? M3Spacing.lg : M3Spacing.xl
            spacing: M3Spacing.lg

            M3Icon {
                visible: root._hasIcon
                Layout.alignment: Qt.AlignHCenter
                iconName: root.iconName
                size: M3Spacing.iconMedium
                color: root.iconColor
            }

            M3Text {
                visible: root._hasTitle
                Layout.fillWidth: true
                text: root.title
                role: "headlineSmall"
                textColor: M3Color.onSurface
                horizontalAlignment: root._hasIcon ? Text.AlignHCenter : Text.AlignLeft
                wrapMode: Text.WordWrap
            }
        }

        // 上分隔線（僅捲動或強制顯示時出現）
        Rectangle {
            visible: root._hasBody && (root.showDividers || root._isScrollable)
            Layout.fillWidth: true
            Layout.preferredHeight: M3Spacing.dividerThickness
            color: M3Color.outlineVariant
        }

        // --- Body（Supporting Text + 自訂表單內容）---
        Flickable {
            id: bodyFlickable
            visible: root._hasBody
            Layout.fillWidth: true
            Layout.topMargin: (root._hasIcon || root._hasTitle) ? 0 : M3Spacing.dialogPadding
            Layout.preferredWidth: Math.min(bodyContent.implicitWidth, root._maxDialogW)
            Layout.preferredHeight: Math.min(bodyContent.implicitHeight, root._maxBodyHeight)
            contentWidth: width
            contentHeight: bodyContent.implicitHeight
            clip: true
            interactive: root._isScrollable
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: bodyContent
                width: bodyFlickable.width
                spacing: M3Spacing.lg

                Item {
                    visible: root.showDividers || root._isScrollable
                    Layout.preferredHeight: M3Spacing.md
                }

                M3Text {
                    visible: root._hasMessage
                    Layout.fillWidth: true
                    Layout.leftMargin: M3Spacing.dialogPadding
                    Layout.rightMargin: M3Spacing.dialogPadding
                    text: root.message
                    role: "bodyMedium"
                    textColor: M3Color.onSurfaceVariant
                    wrapMode: Text.WordWrap
                }

                ColumnLayout {
                    id: customBody
                    visible: root._hasCustom
                    Layout.fillWidth: true
                    Layout.leftMargin: M3Spacing.dialogPadding
                    Layout.rightMargin: M3Spacing.dialogPadding
                    spacing: M3Spacing.md
                }

                Item {
                    visible: root.showDividers || root._isScrollable
                    Layout.preferredHeight: M3Spacing.md
                }
            }
        }

        // 下分隔線
        Rectangle {
            visible: root._hasBody && (root.showDividers || root._isScrollable)
            Layout.fillWidth: true
            Layout.preferredHeight: M3Spacing.dividerThickness
            color: M3Color.outlineVariant
        }

        // --- Actions 底部按鈕列 ---
        RowLayout {
            visible: root._hasActions
            Layout.fillWidth: true
            Layout.topMargin: (root.showDividers || root._isScrollable) ? M3Spacing.md : M3Spacing.xl
            Layout.leftMargin: M3Spacing.dialogPadding
            Layout.rightMargin: M3Spacing.dialogPadding
            Layout.bottomMargin: M3Spacing.lg
            spacing: M3Spacing.sm

            RowLayout {
                id: extraActionsRow
                spacing: M3Spacing.sm
            }

            Item { Layout.fillWidth: true }

            M3Button {
                visible: root.cancelText.length > 0
                variant: "text"
                text: root.cancelText
                onClicked: {
                    root.rejected()
                    root.close()
                }
            }

            M3Button {
                visible: root.confirmText.length > 0
                variant: root.confirmVariant
                text: root.confirmText
                enabled: root.confirmEnabled
                onClicked: {
                    root.accepted()
                    if (root.closeOnAccept) {
                        root.close()
                    }
                }
            }
        }
    }
}