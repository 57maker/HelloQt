import QtQuick
import QtQuick.Layouts
import QtQuick.Effects

Rectangle {
    id: root

    // =========================================================================
    // 1. 導覽資料與外型設定
    // =========================================================================
    // 每個項目支援欄位：{ label: "首頁", icon: "home", badge: 0, badgeText: "", showDot: false, enabled: true }
    property var items: []
    property int currentIndex: 0

    // M3 Expressive 可展開導覽列（收合 80dp <-> 展開 220dp）
    property bool expanded: false
    property bool showExpandButton: false
    property int collapsedWidth: M3Spacing.scaled(80)
    property int expandedWidth:  M3Spacing.scaled(220)

    // 選配頂部 FAB（留空 fabIconName 即隱藏；展開時若有 fabText 自動變為 Extended FAB）
    property string fabIconName: ""
    property string fabText: ""
    property color fabColor: M3Color.primaryContainer
    property color fabContentColor: M3Color.onPrimaryContainer
    property bool enableFabShadow: true

    // 標籤與垂直排版規則
    // labelBehavior: "always" | "selected" | "none"（僅影響收合模式，展開模式永遠顯示文字）
    property string labelBehavior: "always"
    // groupAlignment: "top" | "center" | "bottom"
    property string groupAlignment: "top"

    property color containerColor: M3Color.surface
    property bool showDivider: true
    property bool enableRipple: true

    // 底部自訂插槽（適合放設定、深淺模式切換按鈕）
    property alias footerData: footerCol.data

    signal itemClicked(int index)
    signal fabClicked()

    // =========================================================================
    // 2. 幾何對齊基準（確保選單鈕、FAB、導覽圖示在收合／展開皆精準對齊同一垂直軸）
    // =========================================================================
    readonly property int _collapsedPillW: M3Spacing.scaled(56)
    readonly property int _collapsedPillH: M3Spacing.scaled(32)
    readonly property int _expandedPillH:  M3Spacing.scaled(56)
    readonly property int _pillMargin:     Math.max(M3Spacing.sm, Math.round((collapsedWidth - _collapsedPillW) * 0.5))
    readonly property int _iconLeftOffset: Math.round((_collapsedPillW - M3Spacing.iconMedium) * 0.5)
    readonly property bool _hasFab:        fabIconName.length > 0

    color: containerColor
    clip: true

    // 動畫綁定於 implicitWidth，無論放在 RowLayout 或 Anchors 版面都能流暢伸縮
    implicitWidth: expanded ? expandedWidth : collapsedWidth
    implicitHeight: M3Spacing.scaled(360)

    Behavior on implicitWidth {
        NumberAnimation {
            duration: M3Motion.defaultSpatialDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: M3Motion.defaultSpatialCurve
        }
    }

    Behavior on color {
        ColorAnimation {
            duration: M3Motion.fastEffectsDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: M3Motion.fastEffectsCurve
        }
    }

    // =========================================================================
    // 3. 主版面（頂部展開鈕 + FAB -> 導覽項目群 -> 底部插槽）
    // =========================================================================
    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: M3Spacing.md
        anchors.bottomMargin: M3Spacing.lg
        spacing: M3Spacing.sm

        // --- 3-A. 頂部收合／展開切換按鈕 ---
        Item {
            visible: root.showExpandButton
            Layout.fillWidth: true
            Layout.preferredHeight: M3Spacing.minTouchTarget

            Item {
                id: menuBtnBox
                x: root._pillMargin + Math.round((root._collapsedPillW - width) * 0.5)
                y: 0
                width: M3Spacing.minTouchTarget
                height: M3Spacing.minTouchTarget
                activeFocusOnTab: true

                Item {
                    anchors.centerIn: parent
                    width: M3Spacing.scaled(40)
                    height: width

                    M3StateLayer {
                        id: menuStateLayer
                        radius: M3Shape.fullFor(height)
                        stateColor: M3Color.onSurfaceVariant
                        hovered: menuMouse.containsMouse
                        pressed: menuMouse.pressed
                        focused: menuBtnBox.activeFocus
                        showFocusRing: menuBtnBox.activeFocus
                        enableRipple: root.enableRipple
                    }

                    M3Icon {
                        anchors.centerIn: parent
                        iconName: root.expanded ? "menu_open" : "menu"
                        size: M3Spacing.iconMedium
                        color: M3Color.onSurfaceVariant
                    }
                }

                MouseArea {
                    id: menuMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPressed: function(mouse) {
                        menuStateLayer.triggerRipple(mouse.x - 4, mouse.y - 4)
                    }
                    onClicked: root.expanded = !root.expanded
                }

                Keys.onReturnPressed: function(event) {
                    root.expanded = !root.expanded
                    event.accepted = true
                }
                Keys.onSpacePressed: function(event) {
                    root.expanded = !root.expanded
                    event.accepted = true
                }
            }
        }

        // --- 3-B. 選配 FAB（收合 56x56dp；展開且有文字時平滑延伸為 Extended FAB）---
        Item {
            visible: root._hasFab
            Layout.fillWidth: true
            Layout.preferredHeight: M3Spacing.scaled(56)
            Layout.bottomMargin: M3Spacing.sm

            Item {
                id: fabBox
                readonly property bool showExtendedText: root.expanded && root.fabText.length > 0
                readonly property bool showShadow: root.enableFabShadow

                x: root._pillMargin
                y: 0
                width: showExtendedText
                    ? Math.max(M3Spacing.scaled(56), root.width - root._pillMargin * 2)
                    : M3Spacing.scaled(56)
                height: M3Spacing.scaled(56)
                activeFocusOnTab: true

                Rectangle {
                    id: fabBgRect
                    anchors.fill: parent
                    visible: !fabBox.showShadow
                    radius: M3Shape.fab
                    color: root.fabColor
                }

                MultiEffect {
                    anchors.fill: fabBgRect
                    source: fabBgRect
                    visible: fabBox.showShadow
                    autoPaddingEnabled: true
                    shadowEnabled: true
                    shadowColor: M3Color.withAlpha(M3Color.shadow, M3Color.isDark ? 0.45 : 0.20)
                    shadowBlur: 0.40
                    shadowHorizontalOffset: 0
                    shadowVerticalOffset: fabMouse.containsMouse ? 3 : 2
                }

                M3StateLayer {
                    id: fabStateLayer
                    radius: M3Shape.fab
                    stateColor: root.fabContentColor
                    hovered: fabMouse.containsMouse
                    pressed: fabMouse.pressed
                    focused: fabBox.activeFocus
                    showFocusRing: fabBox.activeFocus
                    enableRipple: root.enableRipple
                }

                M3Icon {
                    x: root._iconLeftOffset
                    y: Math.round((parent.height - height) * 0.5)
                    iconName: root.fabIconName
                    size: M3Spacing.iconMedium
                    color: root.fabContentColor
                }

                M3Text {
                    x: root._iconLeftOffset + M3Spacing.iconMedium + M3Spacing.md
                    y: Math.round((parent.height - height) * 0.5)
                    width: Math.max(0, parent.width - x - M3Spacing.lg)
                    text: root.fabText
                    role: "labelLarge"
                    emphasized: true
                    textColor: root.fabContentColor
                    elide: Text.ElideRight
                    opacity: fabBox.showExtendedText ? 1.0 : 0.0
                    visible: opacity > 0.01

                    Behavior on opacity {
                        NumberAnimation {
                            duration: M3Motion.fastEffectsDuration
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: M3Motion.fastEffectsCurve
                        }
                    }
                }

                MouseArea {
                    id: fabMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPressed: function(mouse) {
                        fabStateLayer.triggerRipple(mouse.x, mouse.y)
                    }
                    onClicked: root.fabClicked()
                }

                Keys.onReturnPressed: function(event) {
                    fabStateLayer.triggerRipple(width * 0.5, height * 0.5)
                    root.fabClicked()
                    event.accepted = true
                }
                Keys.onSpacePressed: function(event) {
                    fabStateLayer.triggerRipple(width * 0.5, height * 0.5)
                    root.fabClicked()
                    event.accepted = true
                }
            }
        }

        // 上方彈性撐開（用於 center / bottom 對齊）
        Item {
            visible: root.groupAlignment === "center" || root.groupAlignment === "bottom"
            Layout.fillHeight: true
        }

        // --- 3-C. 導覽項目清單 ---
        ColumnLayout {
            Layout.fillWidth: true
            spacing: root.expanded ? M3Spacing.xs : M3Spacing.md

            Repeater {
                model: root.items
                delegate: Item {
                    id: navItem
                    required property var modelData
                    required property int index

                    readonly property bool isSelected:  index === root.currentIndex
                    readonly property bool itemEnabled: modelData.enabled !== undefined ? !!modelData.enabled : true
                    readonly property string itemLabel: modelData.label ? modelData.label : ""
                    readonly property string itemIcon:  modelData.icon  ? modelData.icon  : ""

                    readonly property int badgeCount:   modelData.badge !== undefined ? Number(modelData.badge) : 0
                    readonly property string badgeLabel: {
                        if (modelData.badgeText && String(modelData.badgeText).length > 0) return String(modelData.badgeText)
                        if (badgeCount > 99) return "99+"
                        if (badgeCount > 0)  return String(badgeCount)
                        return ""
                    }
                    readonly property bool hasLargeBadge: badgeLabel.length > 0
                    readonly property bool hasDotBadge:   !hasLargeBadge && (modelData.showDot === true)

                    readonly property bool showCollapsedLabel: !root.expanded && (
                        root.labelBehavior === "always" ||
                        (root.labelBehavior === "selected" && isSelected)
                    )
                    readonly property bool reserveLabelSlot: !root.expanded && root.labelBehavior !== "none"

                    readonly property color fgIconColor: {
                        if (!itemEnabled) return M3Color.disabledContent
                        return isSelected ? M3Color.onSecondaryContainer : M3Color.onSurfaceVariant
                    }
                    readonly property color fgLabelColor: {
                        if (!itemEnabled) return M3Color.disabledContent
                        if (root.expanded) return isSelected ? M3Color.onSecondaryContainer : M3Color.onSurfaceVariant
                        return isSelected ? M3Color.onSurface : M3Color.onSurfaceVariant
                    }

                    Layout.fillWidth: true
                    Layout.preferredHeight: root.expanded
                        ? root._expandedPillH
                        : (reserveLabelSlot ? M3Spacing.scaled(56) : M3Spacing.minTouchTarget)

                    enabled: itemEnabled
                    activeFocusOnTab: itemEnabled

                    function activate() {
                        if (!itemEnabled) return
                        root.currentIndex = index
                        root.itemClicked(index)
                    }

                    Keys.onReturnPressed: function(event) {
                        itemStateLayer.triggerRipple(pillBox.width * 0.5, pillBox.height * 0.5)
                        activate()
                        event.accepted = true
                    }
                    Keys.onSpacePressed: function(event) {
                        itemStateLayer.triggerRipple(pillBox.width * 0.5, pillBox.height * 0.5)
                        activate()
                        event.accepted = true
                    }

                    // Active Indicator 膠囊與互動疊層容器
                    Item {
                        id: pillBox
                        x: root._pillMargin
                        y: root.expanded
                            ? 0
                            : (navItem.reserveLabelSlot ? M3Spacing.xxs : Math.round((navItem.height - height) * 0.5))
                        width: root.expanded
                            ? Math.max(root._collapsedPillW, navItem.width - root._pillMargin * 2)
                            : root._collapsedPillW
                        height: root.expanded ? root._expandedPillH : root._collapsedPillH

                        // 選中膠囊背景（選中時由中心向外彈性展開）
                        Rectangle {
                            anchors.centerIn: parent
                            width: navItem.isSelected ? parent.width : Math.round(parent.width * 0.35)
                            height: parent.height
                            radius: M3Shape.fullFor(height)
                            color: M3Color.secondaryContainer
                            opacity: navItem.isSelected ? 1.0 : 0.0

                            Behavior on width {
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
                        }

                        M3StateLayer {
                            id: itemStateLayer
                            radius: M3Shape.fullFor(height)
                            stateColor: navItem.isSelected ? M3Color.onSecondaryContainer : M3Color.onSurface
                            hovered: navMouse.containsMouse
                            pressed: navMouse.pressed
                            focused: navItem.activeFocus
                            showFocusRing: navItem.activeFocus
                            enableRipple: root.enableRipple
                        }

                        // 圖示（收合／展開皆精準固定於 _iconLeftOffset，無水平位移）
                        M3Icon {
                            id: navIcon
                            x: root._iconLeftOffset
                            y: Math.round((parent.height - height) * 0.5)
                            iconName: navItem.itemIcon
                            size: M3Spacing.iconMedium
                            color: navItem.fgIconColor
                            filled: navItem.isSelected
                        }

                        // 展開模式文字標籤（置於圖示右側）
                        M3Text {
                            x: root._iconLeftOffset + M3Spacing.iconMedium + M3Spacing.md
                            y: Math.round((parent.height - height) * 0.5)
                            width: Math.max(0, parent.width - x - (expandedBadge.visible ? (expandedBadge.width + M3Spacing.lg) : M3Spacing.lg))
                            text: navItem.itemLabel
                            role: "labelLarge"
                            emphasized: navItem.isSelected
                            textColor: navItem.fgLabelColor
                            elide: Text.ElideRight
                            opacity: root.expanded ? 1.0 : 0.0
                            visible: opacity > 0.01

                            Behavior on opacity {
                                NumberAnimation {
                                    duration: M3Motion.fastEffectsDuration
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: M3Motion.fastEffectsCurve
                                }
                            }
                        }

                        // 展開模式徽章（靠右對齊）
                        Rectangle {
                            id: expandedBadge
                            visible: root.expanded && (navItem.hasLargeBadge || navItem.hasDotBadge)
                            anchors.right: parent.right
                            anchors.rightMargin: M3Spacing.lg
                            anchors.verticalCenter: parent.verticalCenter
                            width: navItem.hasLargeBadge
                                ? Math.max(M3Spacing.scaled(16), expBadgeText.implicitWidth + M3Spacing.xs * 2)
                                : M3Spacing.scaled(6)
                            height: navItem.hasLargeBadge ? M3Spacing.scaled(16) : M3Spacing.scaled(6)
                            radius: M3Shape.fullFor(height)
                            color: M3Color.error

                            M3Text {
                                id: expBadgeText
                                visible: navItem.hasLargeBadge
                                anchors.centerIn: parent
                                text: navItem.badgeLabel
                                role: "labelSmall"
                                emphasized: true
                                textColor: M3Color.onError
                            }
                        }

                        // 收合模式徽章（浮於圖示右上角）
                        Rectangle {
                            visible: !root.expanded && (navItem.hasLargeBadge || navItem.hasDotBadge)
                            x: navIcon.x + navIcon.width - (navItem.hasLargeBadge ? M3Spacing.sm : M3Spacing.xs)
                            y: navIcon.y - (navItem.hasLargeBadge ? M3Spacing.xs : 0)
                            width: navItem.hasLargeBadge
                                ? Math.max(M3Spacing.scaled(16), colBadgeText.implicitWidth + M3Spacing.xs * 2)
                                : M3Spacing.scaled(6)
                            height: navItem.hasLargeBadge ? M3Spacing.scaled(16) : M3Spacing.scaled(6)
                            radius: M3Shape.fullFor(height)
                            color: M3Color.error

                            M3Text {
                                id: colBadgeText
                                visible: navItem.hasLargeBadge
                                anchors.centerIn: parent
                                text: navItem.badgeLabel
                                role: "labelSmall"
                                emphasized: true
                                textColor: M3Color.onError
                            }
                        }
                    }

                    // 收合模式文字標籤（置於膠囊正下方）
                    M3Text {
                        visible: navItem.reserveLabelSlot && opacity > 0.01
                        opacity: navItem.showCollapsedLabel ? 1.0 : 0.0
                        x: M3Spacing.xs
                        y: pillBox.y + pillBox.height + M3Spacing.xs
                        width: navItem.width - M3Spacing.xs * 2
                        text: navItem.itemLabel
                        role: "labelMedium"
                        emphasized: navItem.isSelected
                        textColor: navItem.fgLabelColor
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight

                        Behavior on opacity {
                            NumberAnimation {
                                duration: M3Motion.fastEffectsDuration
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: M3Motion.fastEffectsCurve
                            }
                        }
                    }

                    // 涵蓋整格（含下方標籤）的點擊感測區
                    MouseArea {
                        id: navMouse
                        anchors.fill: parent
                        enabled: navItem.itemEnabled
                        hoverEnabled: true
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onPressed: function(mouse) {
                            let rx = Math.max(0, Math.min(pillBox.width,  mouse.x - pillBox.x))
                            let ry = Math.max(0, Math.min(pillBox.height, mouse.y - pillBox.y))
                            itemStateLayer.triggerRipple(rx, ry)
                        }
                        onClicked: navItem.activate()
                    }
                }
            }
        }

        // 下方彈性撐開（用於 top / center 對齊）
        Item {
            visible: root.groupAlignment === "top" || root.groupAlignment === "center"
            Layout.fillHeight: true
        }

        // --- 3-D. 底部自訂插槽（如深淺切換、系統狀態）---
        ColumnLayout {
            id: footerCol
            visible: children.length > 0
            Layout.fillWidth: true
            Layout.leftMargin: root._pillMargin
            Layout.rightMargin: root._pillMargin
            spacing: M3Spacing.sm
        }
    }

    // 右側 1px 分隔線
    Rectangle {
        visible: root.showDivider
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: M3Spacing.dividerThickness
        color: M3Color.outlineVariant
    }
}