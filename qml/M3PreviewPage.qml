import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls

Rectangle {
    id: root

    // =========================================================================
    // 1. 預覽頁內部狀態與輔助函式
    // =========================================================================
    property string activeSection: "all" // "all" | "color" | "type" | "button" | "card" | "switch" | "slider" | "textfield" | "dialog" | "navrail" | "snackbar"
    property string lastButtonEvent: "點擊任一按鈕或以 Tab / Space 鍵盤操作測試互動"
    property string lastDialogEvent: "點擊下方按鈕開啟不同類型的 M3Dialog（支援 Esc 或點擊遮罩關閉）"
    property string lastNavRailEvent: "點擊導覽項目、展開按鈕或頂部 FAB 測試互動"
    property string lastSnackbarEvent: "點擊按鈕觸發提示列與 FIFO 佇列（滑鼠懸停可暫停倒數）"
    property int cardClickCount: 0
    property int innerBtnClickCount: 0
    property int tickTenths: 0
    property bool tfPasswordVisible: false

    readonly property var seedPresets: [
        { name: "莫蘭迪綠", hex: "#949C81" },
        { name: "莫蘭迪藍", hex: "#6B8399" },
        { name: "M3 預設紫", hex: "#6750A4" },
        { name: "陶土橘",   hex: "#B55D3D" },
        { name: "深海青",   hex: "#006A6A" },
        { name: "純灰測試", hex: "#808080" }
    ]

    readonly property var variantList: [
        "tonalSpot", "expressive", "vibrant", "neutral", "fidelity", "monochrome"
    ]

    readonly property var typographyRows: [
        { role: "displayLarge",   spec: "57 / 64", sample: "Aa 01 展示大字" },
        { role: "displayMedium",  spec: "45 / 52", sample: "Aa 02 展示中字" },
        { role: "displaySmall",   spec: "36 / 44", sample: "Aa 03 展示小字" },
        { role: "headlineLarge",  spec: "32 / 40", sample: "Headline Large 大標題" },
        { role: "headlineMedium", spec: "28 / 36", sample: "Headline Medium 次標題" },
        { role: "headlineSmall",  spec: "24 / 32", sample: "Headline Small 區段標題" },
        { role: "titleLarge",     spec: "22 / 28", sample: "Title Large 頁首與卡片大標" },
        { role: "titleMedium",    spec: "16 / 24", sample: "Title Medium 列表主項目與區塊標題" },
        { role: "titleSmall",     spec: "14 / 20", sample: "Title Small 頁籤與次級標題" },
        { role: "bodyLarge",      spec: "16 / 24", sample: "Body Large 主要閱讀段落，確認中英文混排行高與間距。" },
        { role: "bodyMedium",     spec: "14 / 20", sample: "Body Medium 標準介面內文，常用於卡片說明與設定敘述。" },
        { role: "bodySmall",      spec: "12 / 16", sample: "Body Small 輔助備註、副標題與次要提示資訊。" },
        { role: "labelLarge",     spec: "14 / 20", sample: "Label Large 按鈕與主要操作標籤" },
        { role: "labelMedium",    spec: "12 / 16", sample: "Label Medium 導覽項目與徽章" },
        { role: "labelSmall",     spec: "11 / 16", sample: "Label Small 時間戳記與微標籤" }
    ]

    function colorToHex(c) {
        function hex2(v) {
            let n = Math.max(0, Math.min(255, Math.round(v * 255)))
            let s = n.toString(16).toUpperCase()
            return s.length < 2 ? ("0" + s) : s
        }
        return "#" + hex2(c.r) + hex2(c.g) + hex2(c.b)
    }

    function formatClock(tenths) {
        let totalSec = Math.floor(tenths / 10)
        let mins = Math.floor(totalSec / 60) % 60
        let secs = totalSec % 60
        let t = tenths % 10
        let mm = mins < 10 ? ("0" + mins) : ("" + mins)
        let ss = secs < 10 ? ("0" + secs) : ("" + secs)
        return mm + ":" + ss + "." + t
    }

    color: M3Color.surface

    Behavior on color {
        ColorAnimation {
            duration: M3Motion.fastEffectsDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: M3Motion.fastEffectsCurve
        }
    }

    Timer {
        interval: 100
        running: root.visible && (root.activeSection === "all" || root.activeSection === "type")
        repeat: true
        onTriggered: root.tickTenths = (root.tickTenths + 1) % 36000
    }

    // =========================================================================
    // 2. 頁面專用內嵌元件（色票方塊、區塊標題）
    // =========================================================================
    component ColorSwatch: Rectangle {
        property string title: ""
        property color bgColor: M3Color.surface
        property color fgColor: M3Color.onSurface
        property bool bordered: false

        implicitWidth: M3Spacing.scaled(164)
        implicitHeight: M3Spacing.scaled(68)
        radius: M3Shape.medium
        color: bgColor
        border.width: bordered ? 1 : 0
        border.color: M3Color.outlineVariant

        Column {
            anchors.fill: parent
            anchors.margins: M3Spacing.sm
            spacing: M3Spacing.xxs

            M3Text {
                width: parent.width
                text: title
                role: "labelMedium"
                emphasized: true
                textColor: fgColor
                elide: Text.ElideRight
            }

            M3Text {
                width: parent.width
                text: root.colorToHex(bgColor)
                role: "labelSmall"
                textColor: M3Color.withAlpha(fgColor, 0.85)
            }
        }
    }

    component SectionHeader: RowLayout {
        property string title: ""
        property string subtitle: ""

        Layout.fillWidth: true
        spacing: M3Spacing.sm

        ColumnLayout {
            Layout.fillWidth: true
            spacing: M3Spacing.xxs

            M3Text {
                Layout.fillWidth: true
                text: title
                role: "headlineSmall"
                emphasized: true
                wrapMode: Text.WordWrap
            }
            M3Text {
                Layout.fillWidth: true
                visible: subtitle.length > 0
                text: subtitle
                role: "bodySmall"
                textColor: M3Color.onSurfaceVariant
                wrapMode: Text.WordWrap
            }
        }
    }

    // =========================================================================
    // 3. 主版面（頂部即時控制列 + 可捲動展示內容）
    // =========================================================================
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // --- 頂部固定控制列 ---
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: controlCol.implicitHeight + M3Spacing.md * 2
            color: M3Color.surfaceContainer

            ColumnLayout {
                id: controlCol
                anchors.fill: parent
                anchors.margins: M3Spacing.md
                spacing: M3Spacing.sm

                // 第一排：標題、斷點資訊、深淺模式與分類篩選
                RowLayout {
                    Layout.fillWidth: true
                    spacing: M3Spacing.sm

                    M3Icon {
                        iconName: "palette"
                        size: M3Spacing.iconMedium
                        color: M3Color.primary
                        filled: true
                    }

                    M3Text {
                        text: "M3 Expressive 系統預覽"
                        role: "titleLarge"
                        emphasized: true
                    }

                    M3Text {
                        text: M3Spacing.windowSizeClass + " (" + Math.round(root.width) + "×" + Math.round(root.height)
                              + " | scale " + M3Spacing.uiScale.toFixed(2) + ")"
                        role: "labelMedium"
                        textColor: M3Color.onSurfaceVariant
                    }

                    Item { Layout.fillWidth: true }

                    M3Button {
                        variant: "tonal"
                        size: "xs"
                        iconName: M3Color.isDark ? "light_mode" : "dark_mode"
                        text: M3Color.isDark ? "淺色模式" : "深色模式"
                        onClicked: M3Color.isDark = !M3Color.isDark
                    }

                    M3Button {
                        variant: "outlined"
                        size: "xs"
                        text: "Spec " + M3Color.specVersion
                        onClicked: M3Color.specVersion = (M3Color.specVersion === "2025" ? "2021" : "2025")
                    }

                    M3Button {
                        variant: "outlined"
                        size: "xs"
                        text: M3Color.platform === "phone" ? "Phone" : "Watch"
                        onClicked: M3Color.platform = (M3Color.platform === "phone" ? "watch" : "phone")
                    }

                    M3Button {
                        variant: "outlined"
                        size: "xs"
                        text: "對比 " + M3Color.contrastLevel.toFixed(1)
                        onClicked: {
                            if (M3Color.contrastLevel < 0.25) M3Color.contrastLevel = 0.5
                            else if (M3Color.contrastLevel < 0.75) M3Color.contrastLevel = 1.0
                            else M3Color.contrastLevel = 0.0
                        }
                    }

                    M3Button {
                        variant: "outlined"
                        size: "xs"
                        text: "Scale " + M3Spacing.uiScale.toFixed(2)
                        onClicked: {
                            if (M3Spacing.uiScale < 0.95) M3Spacing.uiScale = 1.0
                            else if (M3Spacing.uiScale < 1.1) M3Spacing.uiScale = 1.15
                            else M3Spacing.uiScale = 0.85
                        }
                    }
                }

                // 第二排：SeedColor 預設色豆 + 自訂 Hex + Variant 切換
                Flow {
                    Layout.fillWidth: true
                    spacing: M3Spacing.sm

                    Repeater {
                        model: root.seedPresets
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool selected: root.colorToHex(M3Color.seedColor) === modelData.hex

                            width: M3Spacing.scaled(28)
                            height: M3Spacing.scaled(28)
                            radius: M3Shape.fullFor(height)
                            color: modelData.hex
                            border.width: selected ? 3 : 1
                            border.color: selected ? M3Color.onSurface : M3Color.outlineVariant

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    M3Color.seedColor = modelData.hex
                                    hexInput.text = modelData.hex
                                }
                            }
                        }
                    }

                    // 自訂 Hex 輸入框（輸入 6 碼色碼按 Enter 生效）
                    Rectangle {
                        width: M3Spacing.scaled(98)
                        height: M3Spacing.scaled(28)
                        radius: M3Shape.small
                        color: M3Color.surfaceContainerLowest
                        border.width: hexInput.activeFocus ? 2 : 1
                        border.color: hexInput.activeFocus ? M3Color.primary : M3Color.outline

                        TextInput {
                            id: hexInput
                            anchors.fill: parent
                            anchors.leftMargin: M3Spacing.sm
                            anchors.rightMargin: M3Spacing.sm
                            verticalAlignment: TextInput.AlignVCenter
                            text: root.colorToHex(M3Color.seedColor)
                            color: M3Color.onSurface
                            selectionColor: M3Color.primaryContainer
                            selectedTextColor: M3Color.onPrimaryContainer
                            font: M3Typography.labelMedium
                            maximumLength: 7
                            onAccepted: {
                                if (/^#[0-9a-fA-F]{6}$/.test(text)) {
                                    M3Color.seedColor = text
                                }
                            }
                        }
                    }

                    // Variant 變體切換按鈕群
                    Repeater {
                        model: root.variantList
                        delegate: M3Button {
                            required property string modelData
                            variant: M3Color.variant === modelData ? "filled" : "outlined"
                            size: "xs"
                            enforceTouchTarget: false
                            text: modelData
                            onClicked: M3Color.variant = modelData
                        }
                    }
                }

                // 第三排：區塊快速篩選
                Flow {
                    Layout.fillWidth: true
                    spacing: M3Spacing.xs

                    Repeater {
                        model: [
                            { id: "all",    label: "全部展示", icon: "grid_view" },
                            { id: "color",  label: "M3Color 色票", icon: "palette" },
                            { id: "type",   label: "30 組字階", icon: "text_fields" },
                            { id: "button", label: "M3Button", icon: "smart_button" },
                            { id: "card",   label: "M3Card 實戰", icon: "dashboard" },
                            { id: "switch",    label: "M3Switch", icon: "toggle_on" },
                            { id: "slider",    label: "M3Slider", icon: "tune" },
                            { id: "textfield", label: "M3TextField", icon: "edit_note" },
                            { id: "dialog",    label: "M3Dialog", icon: "wysiwyg" },
                            { id: "navrail",   label: "M3NavRail", icon: "view_sidebar" },
                            { id: "snackbar",  label: "M3Snackbar", icon: "notifications" }
                        ]
                        delegate: M3Button {
                            required property var modelData
                            variant: root.activeSection === modelData.id ? "tonal" : "text"
                            size: "xs"
                            enforceTouchTarget: false
                            iconName: modelData.icon
                            iconFilled: root.activeSection === modelData.id
                            text: modelData.label
                            onClicked: {
                                root.activeSection = modelData.id
                                scroller.contentY = 0
                            }
                        }
                    }
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: M3Spacing.dividerThickness
                color: M3Color.outlineVariant
            }
        }

        // --- 可捲動展示主體 ---
        Flickable {
            id: scroller
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: width
            contentHeight: contentColumn.implicitHeight + M3Spacing.screenMargin * 2
            boundsBehavior: Flickable.StopAtBounds

            Controls.ScrollBar.vertical: Controls.ScrollBar {
                policy: Controls.ScrollBar.AsNeeded
            }

            ColumnLayout {
                id: contentColumn
                x: M3Spacing.screenMargin
                y: M3Spacing.screenMargin
                width: scroller.width - M3Spacing.screenMargin * 2
                spacing: M3Spacing.xxl

                // =============================================================
                // SECTION 1: M3Color 完整色票矩陣
                // =============================================================
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: M3Spacing.md
                    visible: root.activeSection === "all" || root.activeSection === "color"

                    RowLayout {
                        Layout.fillWidth: true
                        SectionHeader {
                            title: "1. M3Color 色票系統"
                            subtitle: "驗證 CAM16 / HCT、5 階表面色差、Fixed 角色、Spec 2025 Dim 與語意調和"
                        }
                        M3Button {
                            variant: "tonal"
                            size: "xs"
                            checkable: true
                            checked: M3Color.harmonizeStatusColors
                            iconName: "auto_fix_high"
                            text: M3Color.harmonizeStatusColors ? "語意調和：開" : "語意調和：關"
                            onClicked: M3Color.harmonizeStatusColors = !M3Color.harmonizeStatusColors
                        }
                    }

                    // 1-A. Primary / Secondary / Tertiary / Error 核心色盤
                    M3Text { text: "Core Roles（Primary / Secondary / Tertiary / Error + Spec 2025 Dim）"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }
                    Flow {
                        Layout.fillWidth: true
                        spacing: M3Spacing.sm

                        ColorSwatch { title: "primary";            bgColor: M3Color.primary;            fgColor: M3Color.onPrimary }
                        ColorSwatch { title: "primaryContainer";   bgColor: M3Color.primaryContainer;   fgColor: M3Color.onPrimaryContainer }
                        ColorSwatch { title: "primaryDim";         bgColor: M3Color.primaryDim;         fgColor: M3Color.onPrimary }
                        ColorSwatch { title: "primaryFixed";       bgColor: M3Color.primaryFixed;       fgColor: M3Color.onPrimaryFixed }
                        ColorSwatch { title: "primaryFixedDim";    bgColor: M3Color.primaryFixedDim;    fgColor: M3Color.onPrimaryFixedVariant }

                        ColorSwatch { title: "secondary";          bgColor: M3Color.secondary;          fgColor: M3Color.onSecondary }
                        ColorSwatch { title: "secondaryContainer"; bgColor: M3Color.secondaryContainer; fgColor: M3Color.onSecondaryContainer }
                        ColorSwatch { title: "secondaryDim";       bgColor: M3Color.secondaryDim;       fgColor: M3Color.onSecondary }
                        ColorSwatch { title: "secondaryFixed";     bgColor: M3Color.secondaryFixed;     fgColor: M3Color.onSecondaryFixed }
                        ColorSwatch { title: "secondaryFixedDim";  bgColor: M3Color.secondaryFixedDim;  fgColor: M3Color.onSecondaryFixedVariant }

                        ColorSwatch { title: "tertiary";           bgColor: M3Color.tertiary;           fgColor: M3Color.onTertiary }
                        ColorSwatch { title: "tertiaryContainer";  bgColor: M3Color.tertiaryContainer;  fgColor: M3Color.onTertiaryContainer }
                        ColorSwatch { title: "tertiaryDim";        bgColor: M3Color.tertiaryDim;        fgColor: M3Color.onTertiary }
                        ColorSwatch { title: "tertiaryFixed";      bgColor: M3Color.tertiaryFixed;      fgColor: M3Color.onTertiaryFixed }
                        ColorSwatch { title: "tertiaryFixedDim";   bgColor: M3Color.tertiaryFixedDim;   fgColor: M3Color.onTertiaryFixedVariant }

                        ColorSwatch { title: "error";              bgColor: M3Color.error;              fgColor: M3Color.onError }
                        ColorSwatch { title: "errorContainer";     bgColor: M3Color.errorContainer;     fgColor: M3Color.onErrorContainer }
                        ColorSwatch { title: "errorDim";           bgColor: M3Color.errorDim;           fgColor: M3Color.onError }
                    }

                    // 1-B. Surface 5 階容器階層（並列呈現色階過渡）
                    M3Text { text: "Surface & 5-Level Surface Containers（層次對比檢核）"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }
                    Flow {
                        Layout.fillWidth: true
                        spacing: M3Spacing.sm

                        ColorSwatch { title: "surfaceDim";              bgColor: M3Color.surfaceDim;              fgColor: M3Color.onSurface; bordered: true }
                        ColorSwatch { title: "surface";                 bgColor: M3Color.surface;                 fgColor: M3Color.onSurface; bordered: true }
                        ColorSwatch { title: "surfaceBright";           bgColor: M3Color.surfaceBright;           fgColor: M3Color.onSurface; bordered: true }
                        ColorSwatch { title: "containerLowest";         bgColor: M3Color.surfaceContainerLowest;  fgColor: M3Color.onSurface; bordered: true }
                        ColorSwatch { title: "containerLow";            bgColor: M3Color.surfaceContainerLow;     fgColor: M3Color.onSurface; bordered: true }
                        ColorSwatch { title: "container";               bgColor: M3Color.surfaceContainer;        fgColor: M3Color.onSurface; bordered: true }
                        ColorSwatch { title: "containerHigh";           bgColor: M3Color.surfaceContainerHigh;    fgColor: M3Color.onSurface; bordered: true }
                        ColorSwatch { title: "containerHighest";        bgColor: M3Color.surfaceContainerHighest; fgColor: M3Color.onSurface; bordered: true }
                    }

                    // 1-C. 擴充語意狀態色 + Outline / Inverse / Disabled
                    M3Text { text: "Status Colors（Success / Warning / Info）& System Tokens"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }
                    Flow {
                        Layout.fillWidth: true
                        spacing: M3Spacing.sm

                        ColorSwatch { title: "success";          bgColor: M3Color.success;          fgColor: M3Color.onSuccess }
                        ColorSwatch { title: "successContainer"; bgColor: M3Color.successContainer; fgColor: M3Color.onSuccessContainer }
                        ColorSwatch { title: "warning";          bgColor: M3Color.warning;          fgColor: M3Color.onWarning }
                        ColorSwatch { title: "warningContainer"; bgColor: M3Color.warningContainer; fgColor: M3Color.onWarningContainer }
                        ColorSwatch { title: "info";             bgColor: M3Color.info;             fgColor: M3Color.onInfo }
                        ColorSwatch { title: "infoContainer";    bgColor: M3Color.infoContainer;    fgColor: M3Color.onInfoContainer }

                        ColorSwatch { title: "outline";          bgColor: M3Color.outline;          fgColor: M3Color.surface }
                        ColorSwatch { title: "outlineVariant";   bgColor: M3Color.outlineVariant;   fgColor: M3Color.onSurface }
                        ColorSwatch { title: "inverseSurface";   bgColor: M3Color.inverseSurface;   fgColor: M3Color.inverseOnSurface }
                        ColorSwatch { title: "inversePrimary";   bgColor: M3Color.inversePrimary;   fgColor: M3Color.onPrimaryContainer }
                        ColorSwatch { title: "disabledContainer"; bgColor: M3Color.disabledContainer; fgColor: M3Color.disabledContent; bordered: true }
                    }
                }

                // =============================================================
                // SECTION 2: 30 組字階（15 Baseline + 15 Emphasized）與 Tabular
                // =============================================================
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: M3Spacing.md
                    visible: root.activeSection === "all" || root.activeSection === "type"

                    RowLayout {
                        Layout.fillWidth: true
                        SectionHeader {
                            title: "2. M3Typography 與 M3Text（30 組字階）"
                            subtitle: "左側 Baseline、右側 M3 Expressive Emphasized，內建 FixedHeight 行高防呆"
                        }
                        M3Button {
                            variant: "outlined"
                            size: "xs"
                            checkable: true
                            checked: M3Typography.cjkLineHeightBoost
                            text: M3Typography.cjkLineHeightBoost ? "中文行高 +2px：開" : "中文行高 +2px：關"
                            onClicked: M3Typography.cjkLineHeightBoost = !M3Typography.cjkLineHeightBoost
                        }
                    }

                    // 等寬數字即時對照（需 Qt 6.7+ 才會呈現等寬效果）
                    M3Card {
                        variant: "filled"
                        Layout.fillWidth: true
                        contentItem: RowLayout {
                            spacing: M3Spacing.xl

                            ColumnLayout {
                                spacing: M3Spacing.xxs
                                M3Text { text: "標準比例數字 (tabular: false)"; role: "labelMedium"; textColor: M3Color.onSurfaceVariant }
                                M3Text {
                                    text: root.formatClock(root.tickTenths)
                                    role: "displaySmall"
                                    tabular: false
                                    textColor: M3Color.onSurface
                                }
                            }

                            ColumnLayout {
                                spacing: M3Spacing.xxs
                                M3Text { text: "等寬數字 (tabular: true, Qt 6.7+)"; role: "labelMedium"; textColor: M3Color.primary }
                                M3Text {
                                    text: root.formatClock(root.tickTenths)
                                    role: "displaySmall"
                                    tabular: true
                                    textColor: M3Color.primary
                                }
                            }

                            Item { Layout.fillWidth: true }
                        }
                    }

                    // 15 角色 x 2 字重 = 完整 30 組對照清單
                    M3Card {
                        variant: "outlined"
                        Layout.fillWidth: true
                        contentItem: ColumnLayout {
                            spacing: M3Spacing.sm

                            Repeater {
                                model: root.typographyRows
                                delegate: ColumnLayout {
                                    required property var modelData
                                    required property int index
                                    Layout.fillWidth: true
                                    spacing: M3Spacing.xs

                                    Rectangle {
                                        visible: index > 0
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: M3Spacing.dividerThickness
                                        color: M3Color.outlineVariant
                                    }

                                    GridLayout {
                                        Layout.fillWidth: true
                                        columns: M3Spacing.isCompact ? 1 : 2
                                        columnSpacing: M3Spacing.lg
                                        rowSpacing: M3Spacing.xs

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.preferredWidth: 0
                                            spacing: M3Spacing.xxs
                                            M3Text {
                                                Layout.fillWidth: true
                                                text: modelData.role + "  (" + modelData.spec + " dp)"
                                                role: "labelSmall"
                                                textColor: M3Color.onSurfaceVariant
                                            }
                                            M3Text {
                                                Layout.fillWidth: true
                                                text: modelData.sample
                                                role: modelData.role
                                                emphasized: false
                                                wrapMode: Text.WordWrap
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.preferredWidth: 0
                                            spacing: M3Spacing.xxs
                                            M3Text {
                                                Layout.fillWidth: true
                                                text: modelData.role + "Emphasized"
                                                role: "labelSmall"
                                                textColor: M3Color.primary
                                            }
                                            M3Text {
                                                Layout.fillWidth: true
                                                text: modelData.sample
                                                role: modelData.role
                                                emphasized: true
                                                wrapMode: Text.WordWrap
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // SECTION 3: M3Button 全變體、尺寸、Toggle 與動效測試
                // =============================================================
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: M3Spacing.md
                    visible: root.activeSection === "all" || root.activeSection === "button"

                    RowLayout {
                        Layout.fillWidth: true
                        SectionHeader {
                            title: "3. M3Button 元件測試"
                            subtitle: root.lastButtonEvent
                        }
                        M3Button {
                            variant: "outlined"
                            size: "xs"
                            text: "動效：" + M3Motion.scheme
                            onClicked: M3Motion.scheme = (M3Motion.scheme === "expressive" ? "standard" : "expressive")
                        }
                        M3Button {
                            variant: "outlined"
                            size: "xs"
                            checkable: true
                            checked: M3Motion.reducedMotion
                            text: M3Motion.reducedMotion ? "減速模式：開" : "減速模式：關"
                            onClicked: M3Motion.reducedMotion = !M3Motion.reducedMotion
                        }
                    }

                    M3Card {
                        variant: "outlined"
                        Layout.fillWidth: true
                        contentItem: ColumnLayout {
                            spacing: M3Spacing.lg

                            // 3-A. 5 種標準變體
                            M3Text { text: "5 種標準變體（長按觀察 Expressive 圓角形變與水波紋）"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }
                            Flow {
                                Layout.fillWidth: true
                                spacing: M3Spacing.sm

                                M3Button { variant: "filled";   text: "Filled";   iconName: "play_arrow"; onClicked: root.lastButtonEvent = "點擊 Filled 按鈕" }
                                M3Button { variant: "tonal";    text: "Tonal";    iconName: "tune";       onClicked: root.lastButtonEvent = "點擊 Tonal 按鈕" }
                                M3Button { variant: "elevated"; text: "Elevated"; iconName: "add";        onClicked: root.lastButtonEvent = "點擊 Elevated 按鈕" }
                                M3Button { variant: "outlined"; text: "Outlined"; iconName: "share";      onClicked: root.lastButtonEvent = "點擊 Outlined 按鈕" }
                                M3Button { variant: "text";     text: "Text";     trailingIconName: "chevron_right"; onClicked: root.lastButtonEvent = "點擊 Text 按鈕" }
                            }

                            // 3-B. Expressive Toggle 模式（選中時膠囊 <-> 圓角矩形形變 + 圖示實心化）
                            M3Text { text: "Expressive Toggle 切換模式（checkable: true）"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }
                            Flow {
                                Layout.fillWidth: true
                                spacing: M3Spacing.sm

                                M3Button { variant: "filled";   checkable: true; checked: true;  iconName: "favorite";  text: checked ? "已收藏" : "收藏"; onClicked: root.lastButtonEvent = "Filled Toggle: " + checked }
                                M3Button { variant: "tonal";    checkable: true; checked: false; iconName: "bluetooth"; text: checked ? "已連線" : "藍牙"; onClicked: root.lastButtonEvent = "Tonal Toggle: " + checked }
                                M3Button { variant: "elevated"; checkable: true; checked: false; iconName: "bookmark";  text: checked ? "已書籤" : "書籤"; onClicked: root.lastButtonEvent = "Elevated Toggle: " + checked }
                                M3Button { variant: "outlined"; checkable: true; checked: false; iconName: "notifications"; text: checked ? "通知開" : "靜音"; onClicked: root.lastButtonEvent = "Outlined Toggle: " + checked }
                            }

                            // 3-C. 尺寸 (xs / sm / md)、外型 (round / square) 與 Disabled 狀態
                            M3Text { text: "尺寸、圓角風格與 Disabled 狀態"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }
                            Flow {
                                Layout.fillWidth: true
                                spacing: M3Spacing.sm

                                M3Button { variant: "filled"; size: "xs"; text: "XS (32dp)" }
                                M3Button { variant: "filled"; size: "sm"; text: "SM (40dp)" }
                                M3Button { variant: "filled"; size: "md"; iconName: "play_circle"; text: "MD (56dp)" }
                                M3Button { variant: "tonal";  size: "sm"; shapeStyle: "square"; iconName: "folder"; text: "Square 外型" }
                                M3Button { variant: "filled";   enabled: false; iconName: "block"; text: "Disabled Filled" }
                                M3Button { variant: "outlined"; enabled: false; text: "Disabled Outlined" }
                            }
                        }
                    }
                }

                // =============================================================
                // SECTION 4: M3Card 變體、點擊事件不衝突與複合卡片實戰
                // =============================================================
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: M3Spacing.md
                    visible: root.activeSection === "all" || root.activeSection === "card"

                    SectionHeader {
                        title: "4. M3Card 變體與複合元件實戰"
                        subtitle: "卡片本體點擊：" + root.cardClickCount + " 次 ｜ 內部按鈕點擊：" + root.innerBtnClickCount + " 次（驗證事件不互相搶奪）"
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: M3Spacing.isCompact ? 1 : 3
                        columnSpacing: M3Spacing.md
                        rowSpacing: M3Spacing.md

                        // Filled Card
                        M3Card {
                            variant: "filled"
                            interactive: true
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            onClicked: root.cardClickCount += 1

                            contentItem: ColumnLayout {
                                spacing: M3Spacing.sm
                                RowLayout {
                                    M3Icon { iconName: "speaker"; color: M3Color.primary; filled: true }
                                    M3Text { text: "Filled Card"; role: "titleMedium"; emphasized: true }
                                }
                                M3Text {
                                    Layout.fillWidth: true
                                    text: "以 surfaceContainerHighest 呈現實色層次，零陰影效能開銷，點擊此區域觸發卡片水波紋。"
                                    role: "bodyMedium"
                                    textColor: M3Color.onSurfaceVariant
                                    wrapMode: Text.WordWrap
                                }
                                Item { Layout.fillHeight: true }
                                RowLayout {
                                    Layout.fillWidth: true
                                    Item { Layout.fillWidth: true }
                                    M3Button {
                                        variant: "tonal"
                                        size: "xs"
                                        text: "內部操作"
                                        onClicked: root.innerBtnClickCount += 1
                                    }
                                }
                            }
                        }

                        // Elevated Card
                        M3Card {
                            variant: "elevated"
                            interactive: true
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            onClicked: root.cardClickCount += 1

                            contentItem: ColumnLayout {
                                spacing: M3Spacing.sm
                                RowLayout {
                                    M3Icon { iconName: "album"; color: M3Color.tertiary; filled: true }
                                    M3Text { text: "Elevated Card"; role: "titleMedium"; emphasized: true }
                                }
                                M3Text {
                                    Layout.fillWidth: true
                                    text: "以 surfaceContainerLow 搭配背景層輕量陰影，適合突顯主要互動項目。"
                                    role: "bodyMedium"
                                    textColor: M3Color.onSurfaceVariant
                                    wrapMode: Text.WordWrap
                                }
                                Item { Layout.fillHeight: true }
                                RowLayout {
                                    Layout.fillWidth: true
                                    Item { Layout.fillWidth: true }
                                    M3Button {
                                        variant: "filled"
                                        size: "xs"
                                        iconName: "play_arrow"
                                        text: "播放"
                                        onClicked: root.innerBtnClickCount += 1
                                    }
                                }
                            }
                        }

                        // Outlined Card
                        M3Card {
                            variant: "outlined"
                            interactive: true
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            onClicked: root.cardClickCount += 1

                            contentItem: ColumnLayout {
                                spacing: M3Spacing.sm
                                RowLayout {
                                    M3Icon { iconName: "tune"; color: M3Color.secondary; filled: true }
                                    M3Text { text: "Outlined Card"; role: "titleMedium"; emphasized: true }
                                }
                                M3Text {
                                    Layout.fillWidth: true
                                    text: "以 surface 底色配 1px outlineVariant 細框線，清爽克制，適合設定區塊或資料卡片。"
                                    role: "bodyMedium"
                                    textColor: M3Color.onSurfaceVariant
                                    wrapMode: Text.WordWrap
                                }
                                Item { Layout.fillHeight: true }
                                RowLayout {
                                    Layout.fillWidth: true
                                    Item { Layout.fillWidth: true }
                                    M3Button {
                                        variant: "outlined"
                                        size: "xs"
                                        text: "檢視細節"
                                        onClicked: root.innerBtnClickCount += 1
                                    }
                                }
                            }
                        }
                    }

                    // 複合實戰卡片：同心圓（M3Shape.concentric）+ 狀態色膠囊 + 多重按鈕
                    M3Card {
                        variant: "elevated"
                        cardRadius: M3Shape.cardLarge
                        Layout.fillWidth: true

                        contentItem: RowLayout {
                            spacing: M3Spacing.lg

                            // 內嵌同心圓視覺區塊（Outer 16 - Padding 16 範例改用內距 8 -> 內角 8）
                            Rectangle {
                                Layout.preferredWidth: M3Spacing.scaled(84)
                                Layout.preferredHeight: M3Spacing.scaled(84)
                                radius: M3Shape.concentric(M3Shape.cardLarge, M3Spacing.sm)
                                color: M3Color.primaryContainer

                                M3Icon {
                                    anchors.centerIn: parent
                                    iconName: "music_note"
                                    size: M3Spacing.iconLarge
                                    color: M3Color.onPrimaryContainer
                                    filled: true
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: M3Spacing.xs

                                RowLayout {
                                    spacing: M3Spacing.sm
                                    M3Text { text: "無損音訊輸出模組"; role: "titleMedium"; emphasized: true }

                                    Rectangle {
                                        implicitWidth: badgeText.implicitWidth + M3Spacing.sm * 2
                                        implicitHeight: M3Spacing.scaled(22)
                                        radius: M3Shape.fullFor(height)
                                        color: M3Color.successContainer

                                        M3Text {
                                            id: badgeText
                                            anchors.centerIn: parent
                                            text: "已連線 · 96kHz"
                                            role: "labelSmall"
                                            emphasized: true
                                            textColor: M3Color.onSuccessContainer
                                        }
                                    }
                                }

                                M3Text {
                                    Layout.fillWidth: true
                                    text: "整合 M3Card、M3Shape.concentric 同心圓角、Success 語意徽章、M3Icon 與多組 M3Button。"
                                    role: "bodyMedium"
                                    textColor: M3Color.onSurfaceVariant
                                    wrapMode: Text.WordWrap
                                }
                            }

                            RowLayout {
                                spacing: M3Spacing.xs
                                M3Button {
                                    variant: "tonal"
                                    checkable: true
                                    iconName: "favorite"
                                    text: checked ? "已收藏" : "收藏"
                                }
                                M3Button {
                                    variant: "filled"
                                    iconName: "equalizer"
                                    text: "音場設定"
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // SECTION 5: M3Switch 開關（三段圓球形變、雙圖示與停用狀態）
                // =============================================================
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: M3Spacing.md
                    visible: root.activeSection === "all" || root.activeSection === "switch"

                    SectionHeader {
                        title: "5. M3Switch 開關元件"
                        subtitle: "驗證 16dp / 24dp / 28dp 三段圓球形變、40dp 狀態層、圖示模式與鍵盤焦點框"
                    }

                    M3Card {
                        variant: "outlined"
                        Layout.fillWidth: true
                        contentItem: ColumnLayout {
                            spacing: M3Spacing.lg

                            // 5-A. 標準樣式（預設 checked 顯示 check，unchecked 為 16dp 圓球）
                            M3Text { text: "標準樣式（長按觀察 28dp 按壓形變，拖曳驗證即時跟手）"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }
                            Flow {
                                Layout.fillWidth: true
                                spacing: M3Spacing.xl

                                M3Switch {
                                    id: swBluetooth
                                    checked: true
                                    text: checked ? "藍牙音訊：已開啟" : "藍牙音訊：已關閉"
                                }
                                M3Switch {
                                    id: swAutoBrightness
                                    checked: false
                                    text: checked ? "自動亮度：開" : "自動亮度：關"
                                }
                                RowLayout {
                                    spacing: M3Spacing.sm
                                    M3Text { text: "無標籤純開關"; role: "bodyMedium"; textColor: M3Color.onSurfaceVariant }
                                    M3Switch { checked: true }
                                    M3Switch { checked: false }
                                }
                            }

                            // 5-B. 雙圖示、自訂圖示與無圖示模式
                            M3Text { text: "圖示模式（雙圖示 24dp / 自訂圖示 / 純圓球無圖示）"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }
                            Flow {
                                Layout.fillWidth: true
                                spacing: M3Spacing.xl

                                M3Switch {
                                    checked: false
                                    uncheckedIconName: "close"
                                    text: "雙圖示 (check / close)"
                                }
                                M3Switch {
                                    checked: true
                                    checkedIconName: "notifications"
                                    uncheckedIconName: "notifications_off"
                                    text: checked ? "通知提示：開啟" : "通知提示：靜音"
                                }
                                M3Switch {
                                    checked: true
                                    showIcons: false
                                    text: "無圖示純形變 (showIcons: false)"
                                }
                            }

                            // 5-C. Disabled 停用狀態
                            M3Text { text: "Disabled 停用狀態"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }
                            Flow {
                                Layout.fillWidth: true
                                spacing: M3Spacing.xl

                                M3Switch {
                                    enabled: false
                                    checked: false
                                    text: "停用（關）"
                                }
                                M3Switch {
                                    enabled: false
                                    checked: true
                                    text: "停用（開）"
                                }
                                M3Switch {
                                    enabled: false
                                    checked: false
                                    uncheckedIconName: "close"
                                    text: "停用（雙圖示）"
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // SECTION 6: M3Slider 滑桿（Expressive 斷開軌道、尺寸、刻度與數值膠囊）
                // =============================================================
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: M3Spacing.md
                    visible: root.activeSection === "all" || root.activeSection === "slider"

                    SectionHeader {
                        title: "6. M3Slider 滑桿元件"
                        subtitle: "驗證斷開式雙段軌道、4dp↔2dp 拉柄動畫、懸浮數值膠囊、停止點與離散刻度"
                    }

                    M3Card {
                        variant: "outlined"
                        Layout.fillWidth: true
                        contentItem: ColumnLayout {
                            spacing: M3Spacing.lg

                            // 6-A. 3 種 Expressive 軌道尺寸
                            M3Text { text: "3 種軌道尺寸（xs 16dp / sm 24dp / md 40dp，按住拖曳顯示數值膠囊）"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: M3Spacing.md

                                // XS (16dp)
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: M3Spacing.xxs
                                    RowLayout {
                                        Layout.fillWidth: true
                                        M3Text { text: "XS (16dp 標準預設)"; role: "labelLarge"; textColor: M3Color.onSurface }
                                        Item { Layout.fillWidth: true }
                                        M3Text {
                                            text: Math.round(sliderXs.value) + "%"
                                            role: "labelLarge"
                                            emphasized: true
                                            tabular: true
                                            textColor: M3Color.primary
                                        }
                                    }
                                    M3Slider {
                                        id: sliderXs
                                        Layout.fillWidth: true
                                        size: "xs"
                                        from: 0
                                        to: 100
                                        value: 38
                                        valueFormatter: function(v) { return Math.round(v) + "%" }
                                    }
                                }

                                // SM (24dp)
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: M3Spacing.xxs
                                    RowLayout {
                                        Layout.fillWidth: true
                                        M3Text { text: "SM (24dp 中型軌道)"; role: "labelLarge"; textColor: M3Color.onSurface }
                                        Item { Layout.fillWidth: true }
                                        M3Text {
                                            text: Math.round(sliderSm.value) + "%"
                                            role: "labelLarge"
                                            emphasized: true
                                            tabular: true
                                            textColor: M3Color.primary
                                        }
                                    }
                                    M3Slider {
                                        id: sliderSm
                                        Layout.fillWidth: true
                                        size: "sm"
                                        from: 0
                                        to: 100
                                        value: 62
                                        valueFormatter: function(v) { return Math.round(v) + "%" }
                                    }
                                }

                                // MD (40dp)
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: M3Spacing.xxs
                                    RowLayout {
                                        Layout.fillWidth: true
                                        M3Icon { iconName: "volume_up"; size: M3Spacing.iconSmall; color: M3Color.primary; filled: true }
                                        M3Text { text: "MD (40dp 主音量強調軌道)"; role: "labelLarge"; textColor: M3Color.onSurface }
                                        Item { Layout.fillWidth: true }
                                        M3Text {
                                            text: Math.round(sliderMd.value) + "%"
                                            role: "titleMedium"
                                            emphasized: true
                                            tabular: true
                                            textColor: M3Color.primary
                                        }
                                    }
                                    M3Slider {
                                        id: sliderMd
                                        Layout.fillWidth: true
                                        size: "md"
                                        from: 0
                                        to: 100
                                        value: 74
                                        valueFormatter: function(v) { return Math.round(v) + "%" }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: M3Spacing.dividerThickness
                                color: M3Color.outlineVariant
                            }

                            // 6-B. 離散分段模式（stepSize > 0 自動繪製刻度點）
                            M3Text { text: "離散分段模式（stepSize > 0，軌道顯示刻度點與自訂格式化）"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: M3Spacing.isCompact ? 1 : 2
                                columnSpacing: M3Spacing.lg
                                rowSpacing: M3Spacing.md

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    spacing: M3Spacing.xxs
                                    RowLayout {
                                        Layout.fillWidth: true
                                        M3Text { text: "EQ 增益 (-12 ~ +12 dB, step 2)"; role: "labelMedium"; textColor: M3Color.onSurface }
                                        Item { Layout.fillWidth: true }
                                        M3Text {
                                            text: (sliderEq.value > 0 ? "+" : "") + Math.round(sliderEq.value) + " dB"
                                            role: "labelLarge"
                                            emphasized: true
                                            tabular: true
                                            textColor: M3Color.primary
                                        }
                                    }
                                    M3Slider {
                                        id: sliderEq
                                        Layout.fillWidth: true
                                        size: "sm"
                                        from: -12
                                        to: 12
                                        stepSize: 2
                                        value: 4
                                        valueFormatter: function(v) { return (v > 0 ? "+" : "") + Math.round(v) + " dB" }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    spacing: M3Spacing.xxs
                                    RowLayout {
                                        Layout.fillWidth: true
                                        M3Text { text: "播放倍速 (0.5x ~ 2.0x, step 0.25)"; role: "labelMedium"; textColor: M3Color.onSurface }
                                        Item { Layout.fillWidth: true }
                                        M3Text {
                                            text: sliderSpeed.value.toFixed(2) + "x"
                                            role: "labelLarge"
                                            emphasized: true
                                            tabular: true
                                            textColor: M3Color.primary
                                        }
                                    }
                                    M3Slider {
                                        id: sliderSpeed
                                        Layout.fillWidth: true
                                        size: "xs"
                                        from: 0.5
                                        to: 2.0
                                        stepSize: 0.25
                                        value: 1.25
                                        valueFormatter: function(v) { return v.toFixed(2) + "x" }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: M3Spacing.dividerThickness
                                color: M3Color.outlineVariant
                            }

                            // 6-C. 精簡模式（隱藏膠囊與停止點）與 Disabled 狀態
                            M3Text { text: "精簡選項與 Disabled 停用狀態"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: M3Spacing.isCompact ? 1 : 2
                                columnSpacing: M3Spacing.lg
                                rowSpacing: M3Spacing.md

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    spacing: M3Spacing.xxs
                                    M3Text { text: "隱藏數值膠囊與停止點"; role: "labelMedium"; textColor: M3Color.onSurfaceVariant }
                                    M3Slider {
                                        Layout.fillWidth: true
                                        from: 0
                                        to: 100
                                        value: 45
                                        showValueLabel: false
                                        showStopIndicator: false
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    spacing: M3Spacing.xxs
                                    M3Text { text: "Disabled 停用狀態（離散刻度）"; role: "labelMedium"; textColor: M3Color.onSurfaceVariant }
                                    M3Slider {
                                        Layout.fillWidth: true
                                        enabled: false
                                        from: 0
                                        to: 100
                                        stepSize: 20
                                        value: 60
                                    }
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // SECTION 7: M3TextField 文字輸入框（Filled / Outlined、缺口標籤與驗證）
                // =============================================================
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: M3Spacing.md
                    visible: root.activeSection === "all" || root.activeSection === "textfield"

                    SectionHeader {
                        title: "7. M3TextField 文字輸入框"
                        subtitle: "驗證 Filled / Outlined 雙變體、真透明缺口浮動標籤、前後綴、清除鈕、密碼切換、字數統計與錯誤態"
                    }

                    M3Card {
                        variant: "outlined"
                        Layout.fillWidth: true
                        contentItem: ColumnLayout {
                            spacing: M3Spacing.lg

                            // 7-A. Filled vs Outlined 基礎變體（浮動標籤、清除鈕與字數統計）
                            M3Text { text: "Filled / Outlined 變體（含前置圖示、一鍵清除與字數統計）"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: M3Spacing.isCompact ? 1 : 2
                                columnSpacing: M3Spacing.lg
                                rowSpacing: M3Spacing.md

                                M3TextField {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    Layout.alignment: Qt.AlignTop
                                    variant: "filled"
                                    label: "裝置名稱 (Filled)"
                                    placeholderText: "例如：客廳主機"
                                    text: "Hi-Fi DAC Pro"
                                    leadingIconName: "speaker"
                                    clearable: true
                                    maximumLength: 24
                                    showCounter: true
                                    supportingText: "聚焦或懸停時可點擊右側清除鈕"
                                }

                                M3TextField {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    Layout.alignment: Qt.AlignTop
                                    variant: "outlined"
                                    label: "Wi-Fi SSID (Outlined)"
                                    placeholderText: "輸入無線網路名稱"
                                    text: "Studio_5GHz"
                                    leadingIconName: "wifi"
                                    clearable: true
                                    maximumLength: 32
                                    showCounter: true
                                    supportingText: "Outlined 真透明缺口浮動標籤"
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: M3Spacing.dividerThickness
                                color: M3Color.outlineVariant
                            }

                            // 7-B. Prefix / Suffix 與密碼切換＋即時驗證
                            M3Text { text: "Prefix / Suffix 前後綴與密碼切換（含即時長度驗證）"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: M3Spacing.isCompact ? 1 : 2
                                columnSpacing: M3Spacing.lg
                                rowSpacing: M3Spacing.md

                                M3TextField {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    Layout.alignment: Qt.AlignTop
                                    variant: "filled"
                                    label: "音訊取樣率"
                                    placeholderText: "44.1 / 96 / 192"
                                    prefixText: "PCM"
                                    suffixText: "kHz"
                                    text: "96"
                                    clearable: true
                                    supportingText: "支援 Prefix / Suffix 語意前後綴"
                                    reserveSupportingSpace: true
                                }

                                M3TextField {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    Layout.alignment: Qt.AlignTop
                                    variant: "outlined"
                                    label: "存取密碼"
                                    placeholderText: "請輸入至少 6 碼密碼"
                                    text: "12345"
                                    leadingIconName: "lock"
                                    echoMode: root.tfPasswordVisible ? TextInput.Normal : TextInput.Password
                                    trailingIconName: root.tfPasswordVisible ? "visibility_off" : "visibility"
                                    trailingIconClickable: true
                                    onTrailingIconClicked: root.tfPasswordVisible = !root.tfPasswordVisible
                                    error: text.length > 0 && text.length < 6
                                    errorText: error ? "密碼長度至少需 6 碼（目前 " + text.length + " 碼）" : ""
                                    supportingText: "點擊右側眼睛圖示切換明文／遮罩"
                                    reserveSupportingSpace: true
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: M3Spacing.dividerThickness
                                color: M3Color.outlineVariant
                            }

                            // 7-C. 錯誤狀態、唯讀與 Disabled 停用狀態
                            M3Text { text: "錯誤狀態、唯讀模式與 Disabled 停用狀態"; role: "titleSmall"; textColor: M3Color.onSurfaceVariant }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: M3Spacing.isCompact ? 1 : 2
                                columnSpacing: M3Spacing.lg
                                rowSpacing: M3Spacing.md

                                M3TextField {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    Layout.alignment: Qt.AlignTop
                                    variant: "filled"
                                    label: "伺服器 IP（自動錯誤圖示）"
                                    text: "192.168.999.1"
                                    leadingIconName: "dns"
                                    error: true
                                    errorText: "格式不符，請輸入有效 IPv4 位址"
                                }

                                M3TextField {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    Layout.alignment: Qt.AlignTop
                                    variant: "outlined"
                                    label: "硬體序號（唯讀）"
                                    text: "SN-2026-A8F3-0912"
                                    leadingIconName: "memory"
                                    readOnly: true
                                    supportingText: "readOnly: true，可選取但不可編輯"
                                }

                                M3TextField {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    Layout.alignment: Qt.AlignTop
                                    variant: "filled"
                                    enabled: false
                                    label: "Filled Disabled"
                                    text: "停用狀態內容"
                                    leadingIconName: "block"
                                    supportingText: "enabled: false"
                                }

                                M3TextField {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    Layout.alignment: Qt.AlignTop
                                    variant: "outlined"
                                    enabled: false
                                    label: "Outlined Disabled"
                                    text: "停用狀態內容"
                                    supportingText: "enabled: false"
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // SECTION 8: M3Dialog 對話框（基礎警告、Hero 圖示、複合表單與捲動）
                // =============================================================
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: M3Spacing.md
                    visible: root.activeSection === "all" || root.activeSection === "dialog"

                    SectionHeader {
                        title: "8. M3Dialog 對話框元件"
                        subtitle: root.lastDialogEvent
                    }

                    M3Card {
                        variant: "outlined"
                        Layout.fillWidth: true
                        contentItem: ColumnLayout {
                            spacing: M3Spacing.lg

                            M3Text {
                                text: "點擊開啟 4 種常見 M3 對話框情境（驗證 Scrim 遮罩、Expressive 進出場動效、表單插槽與自動捲動分隔線）"
                                role: "titleSmall"
                                textColor: M3Color.onSurfaceVariant
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: M3Spacing.sm

                                M3Button {
                                    variant: "filled"
                                    iconName: "info"
                                    text: "基礎確認對話框"
                                    onClicked: basicDialog.open()
                                }

                                M3Button {
                                    variant: "tonal"
                                    iconName: "delete"
                                    text: "Hero 圖示 + 額外按鈕"
                                    onClicked: heroDialog.open()
                                }

                                M3Button {
                                    variant: "elevated"
                                    iconName: "tune"
                                    text: "複合表單對話框"
                                    onClicked: formDialog.open()
                                }

                                M3Button {
                                    variant: "outlined"
                                    iconName: "article"
                                    text: "長內容捲動對話框"
                                    onClicked: scrollableDialog.open()
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // SECTION 9: M3NavigationRail 側邊導覽列（收合／展開、Extended FAB、徽章）
                // =============================================================
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: M3Spacing.md
                    visible: root.activeSection === "all" || root.activeSection === "navrail"

                    RowLayout {
                        Layout.fillWidth: true
                        SectionHeader {
                            title: "9. M3NavigationRail 側邊導覽列"
                            subtitle: root.lastNavRailEvent
                        }
                        M3Button {
                            variant: "tonal"
                            size: "xs"
                            iconName: demoNavRail.expanded ? "menu_open" : "menu"
                            text: demoNavRail.expanded ? "已展開 (220dp)" : "已收合 (80dp)"
                            onClicked: demoNavRail.expanded = !demoNavRail.expanded
                        }
                        M3Button {
                            variant: "outlined"
                            size: "xs"
                            text: "標籤：" + demoNavRail.labelBehavior
                            onClicked: {
                                if (demoNavRail.labelBehavior === "always") demoNavRail.labelBehavior = "selected"
                                else if (demoNavRail.labelBehavior === "selected") demoNavRail.labelBehavior = "none"
                                else demoNavRail.labelBehavior = "always"
                            }
                        }
                        M3Button {
                            variant: "outlined"
                            size: "xs"
                            text: "對齊：" + demoNavRail.groupAlignment
                            onClicked: {
                                if (demoNavRail.groupAlignment === "top") demoNavRail.groupAlignment = "center"
                                else if (demoNavRail.groupAlignment === "center") demoNavRail.groupAlignment = "bottom"
                                else demoNavRail.groupAlignment = "top"
                            }
                        }
                    }

                    // 內嵌互動容器（左側 M3NavigationRail + 右側即時對應內容面板）
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: M3Spacing.scaled(540)
                        radius: M3Shape.cardLarge
                        color: M3Color.surfaceContainerLowest
                        border.width: 1
                        border.color: M3Color.outlineVariant
                        clip: true

                        RowLayout {
                            anchors.fill: parent
                            spacing: 0

                            M3NavigationRail {
                                id: demoNavRail
                                Layout.fillHeight: true
                                showExpandButton: true
                                expanded: false
                                fabIconName: "add"
                                fabText: "新增播放清單"
                                containerColor: M3Color.surfaceContainerLow
                                items: [
                                    { label: "首頁",   icon: "home" },
                                    { label: "音樂庫", icon: "library_music", badge: 12 },
                                    { label: "通知",   icon: "notifications", badge: 128 },
                                    { label: "探索",   icon: "explore", showDot: true },
                                    { label: "已停用", icon: "lock", enabled: false }
                                ]
                                footerData: [
                                    M3Button {
                                        Layout.alignment: Qt.AlignHCenter
                                        variant: "text"
                                        size: "xs"
                                        enforceTouchTarget: false
                                        iconName: "settings"
                                        text: demoNavRail.expanded ? "系統設定" : ""
                                        onClicked: root.lastNavRailEvent = "點擊底部 footerData「系統設定」按鈕"
                                    }
                                ]
                                onItemClicked: function(idx) {
                                    root.lastNavRailEvent = "切換導覽項目 #" + idx + "：「" + items[idx].label + "」"
                                }
                                onFabClicked: {
                                    root.lastNavRailEvent = "點擊頂部 FAB（「" + fabText + "」）"
                                    demoSnackbar.show("已觸發 NavigationRail FAB：新增播放清單", "開啟")
                                }
                            }

                            // 右側對應內容預覽面板
                            Item {
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                ColumnLayout {
                                    anchors.centerIn: parent
                                    width: Math.min(parent.width - M3Spacing.xl * 2, M3Spacing.scaled(460))
                                    spacing: M3Spacing.md

                                    Rectangle {
                                        Layout.alignment: Qt.AlignHCenter
                                        width: M3Spacing.scaled(64)
                                        height: width
                                        radius: M3Shape.large
                                        color: M3Color.secondaryContainer

                                        M3Icon {
                                            anchors.centerIn: parent
                                            iconName: demoNavRail.items[demoNavRail.currentIndex].icon
                                            size: M3Spacing.iconLarge
                                            color: M3Color.onSecondaryContainer
                                            filled: true
                                        }
                                    }

                                    M3Text {
                                        Layout.fillWidth: true
                                        text: "目前頁面：" + demoNavRail.items[demoNavRail.currentIndex].label
                                        role: "headlineSmall"
                                        emphasized: true
                                        horizontalAlignment: Text.AlignHCenter
                                    }

                                    M3Text {
                                        Layout.fillWidth: true
                                        text: "狀態：" + (demoNavRail.expanded ? "展開模式 (Extended FAB + 靠右徽章)" : "收合模式 (膠囊指示器 + 右上角徽章)")
                                              + "\nlabelBehavior: " + demoNavRail.labelBehavior
                                              + " ｜ groupAlignment: " + demoNavRail.groupAlignment
                                        role: "bodyMedium"
                                        textColor: M3Color.onSurfaceVariant
                                        horizontalAlignment: Text.AlignHCenter
                                        wrapMode: Text.WordWrap
                                    }
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // SECTION 10: M3Snackbar 訊息提示列（單／雙行、長動作、FIFO 佇列）
                // =============================================================
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: M3Spacing.md
                    visible: root.activeSection === "all" || root.activeSection === "snackbar"

                    RowLayout {
                        Layout.fillWidth: true
                        SectionHeader {
                            title: "10. M3Snackbar 訊息提示列"
                            subtitle: root.lastSnackbarEvent
                        }
                        M3Button {
                            variant: "outlined"
                            size: "xs"
                            text: "停靠：" + demoSnackbar.horizontalAlignment
                            onClicked: {
                                if (demoSnackbar.horizontalAlignment === "center") demoSnackbar.horizontalAlignment = "left"
                                else if (demoSnackbar.horizontalAlignment === "left") demoSnackbar.horizontalAlignment = "right"
                                else demoSnackbar.horizontalAlignment = "center"
                            }
                        }
                    }

                    M3Card {
                        variant: "outlined"
                        Layout.fillWidth: true
                        contentItem: ColumnLayout {
                            spacing: M3Spacing.lg

                            M3Text {
                                text: "基本樣式、語意圖示、長動作換行與 FIFO 佇列測試"
                                role: "titleSmall"
                                textColor: M3Color.onSurfaceVariant
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: M3Spacing.sm

                                M3Button {
                                    variant: "filled"
                                    iconName: "notifications"
                                    text: "基礎訊息"
                                    onClicked: demoSnackbar.show("已儲存音場設定並即時套用")
                                }

                                M3Button {
                                    variant: "tonal"
                                    iconName: "undo"
                                    text: "復原動作 + 關閉鈕"
                                    onClicked: demoSnackbar.show("已從播放清單移除 1 首曲目", "復原", {
                                        showCloseIcon: true,
                                        iconName: "delete",
                                        duration: 5000,
                                        actionCallback: function() {
                                            root.lastSnackbarEvent = "Snackbar 回呼：已執行「復原」移除曲目"
                                        }
                                    })
                                }

                                M3Button {
                                    variant: "tonal"
                                    iconName: "check_circle"
                                    text: "成功狀態圖示"
                                    onClicked: demoSnackbar.show("韌體更新已完成，目前版本 v2.4.1", "", {
                                        iconName: "check_circle",
                                        iconColor: M3Color.successContainer,
                                        showCloseIcon: true
                                    })
                                }

                                M3Button {
                                    variant: "outlined"
                                    iconName: "wrap_text"
                                    text: "長動作換行 (longerAction)"
                                    onClicked: demoSnackbar.show("偵測到新的 96kHz USB DAC 音訊裝置，是否切換為預設輸出？", "立即切換輸出裝置", {
                                        longerAction: true,
                                        showCloseIcon: true,
                                        duration: 6000
                                    })
                                }

                                M3Button {
                                    variant: "outlined"
                                    iconName: "queue"
                                    text: "連續推入 3 則 (FIFO 佇列)"
                                    onClicked: {
                                        demoSnackbar.show("佇列訊息 1 / 3：正在連線至 DAC 裝置…", "", { duration: 1800 })
                                        demoSnackbar.show("佇列訊息 2 / 3：正在同步取樣率 96kHz…", "", { duration: 1800 })
                                        demoSnackbar.show("佇列訊息 3 / 3：全部初始化完成！", "確認", {
                                            duration: 3500,
                                            iconName: "check_circle",
                                            iconColor: M3Color.successContainer
                                        })
                                        root.lastSnackbarEvent = "已推入 3 則訊息至 FIFO 佇列，將依序播放"
                                    }
                                }

                                M3Button {
                                    variant: "outlined"
                                    iconName: "push_pin"
                                    text: "常駐提示 (duration: 0)"
                                    onClicked: demoSnackbar.show("離線模式：網路斷線中，請手動關閉或點選重試", "重試", {
                                        duration: 0,
                                        showCloseIcon: true,
                                        iconName: "wifi_off",
                                        replace: true
                                    })
                                }

                                M3Button {
                                    variant: "text"
                                    iconName: "clear_all"
                                    text: "清空佇列並關閉"
                                    onClicked: {
                                        demoSnackbar.clearQueue()
                                        root.lastSnackbarEvent = "已清空 Snackbar 佇列並關閉目前提示"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // =========================================================================
    // 4. M3Dialog 預覽實例（掛載於頁面根層，透過 Overlay.overlay 置中顯示）
    // =========================================================================

    // 4-1. 基礎確認對話框（無圖示、左對齊標題、text 確認鈕）
    M3Dialog {
        id: basicDialog
        title: "重新啟動音訊引擎？"
        message: "切換取樣率設定後將短暫中斷目前播放約 0.5 秒，並自動套用新的濾波器參數。"
        cancelText: "稍後再說"
        confirmText: "立即重啟"
        onAccepted: root.lastDialogEvent = "基礎對話框：已點擊「立即重啟」"
        onRejected: root.lastDialogEvent = "基礎對話框：已取消操作"
    }

    // 4-2. Hero 圖示警告對話框 + Filled 確認鈕 + extraActions
    M3Dialog {
        id: heroDialog
        iconName: "delete_forever"
        iconColor: M3Color.error
        title: "清除所有自訂等化器設定？"
        message: "此操作會移除 6 組已儲存的 EQ 預設檔並還原為原廠平直曲線，刪除後無法復原。"
        cancelText: "取消"
        confirmText: "確定清除"
        confirmVariant: "filled"
        extraActions: [
            M3Button {
                variant: "text"
                text: "先匯出備份"
                onClicked: {
                    root.lastDialogEvent = "Hero 對話框：已觸發 extraActions「先匯出備份」"
                    heroDialog.close()
                }
            }
        ]
        onAccepted: root.lastDialogEvent = "Hero 對話框：已確認清除 EQ 設定"
        onRejected: root.lastDialogEvent = "Hero 對話框：已取消清除"
    }

    // 4-3. 複合表單對話框（default bodyData + closeOnAccept 手動驗證）
    M3Dialog {
        id: formDialog
        iconName: "speaker"
        iconColor: M3Color.primary
        title: "新增輸出裝置設定"
        message: "請填寫裝置識別名稱與預設輸出參數："
        cancelText: "取消"
        confirmText: "儲存設定"
        confirmVariant: "tonal"
        closeOnAccept: false
        showDividers: true

        M3TextField {
            id: dlgDeviceName
            Layout.fillWidth: true
            variant: "outlined"
            label: "裝置名稱"
            placeholderText: "至少輸入 2 個字元"
            text: "書房 DAC"
            clearable: true
            error: text.trim().length < 2
            errorText: error ? "裝置名稱至少需 2 個字元" : ""
            reserveSupportingSpace: true
        }

        M3Switch {
            id: dlgHiResSwitch
            checked: true
            text: checked ? "啟用 96kHz 無損直通" : "使用標準 48kHz 輸出"
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: M3Spacing.xxs
            RowLayout {
                Layout.fillWidth: true
                M3Text { text: "預設開機音量"; role: "labelLarge"; textColor: M3Color.onSurface }
                Item { Layout.fillWidth: true }
                M3Text {
                    text: Math.round(dlgVolumeSlider.value) + "%"
                    role: "labelLarge"
                    emphasized: true
                    tabular: true
                    textColor: M3Color.primary
                }
            }
            M3Slider {
                id: dlgVolumeSlider
                Layout.fillWidth: true
                size: "xs"
                from: 0
                to: 100
                value: 40
            }
        }

        onAccepted: {
            if (dlgDeviceName.text.trim().length < 2) {
                root.lastDialogEvent = "表單對話框：驗證未通過，保持開啟等待修正"
                return
            }
            root.lastDialogEvent = "表單對話框：已儲存「" + dlgDeviceName.text.trim() + "」("
                + (dlgHiResSwitch.checked ? "96kHz" : "48kHz") + ", 音量 "
                + Math.round(dlgVolumeSlider.value) + "%)"
            formDialog.close()
        }
        onRejected: root.lastDialogEvent = "表單對話框：已取消新增裝置"
    }

    // 4-4. 長內容可捲動對話框（超出 _maxBodyHeight 自動顯示上下分隔線並啟用捲動）
    M3Dialog {
        id: scrollableDialog
        title: "M3 Expressive 系統更新說明"
        message: "以下為本次元件庫整合項目與操作摘要（內容超出可視高度時將自動啟用內部捲動並顯示上下分隔線）：\n\n"
            + "1. M3Color：整合官方 CAM16 / HCT 色彩引擎，支援 Spec 2025 / 2021、5 階表面色階、Fixed 角色與語意狀態色調和。\n\n"
            + "2. M3Typography & M3Text：完整 15 種字階 × Baseline / Emphasized 共 30 組字型，內建中文行高補強與等寬數字切換。\n\n"
            + "3. M3Button & M3Card：支援 5 種按鈕變體、Expressive 圓角形變、水波紋狀態層與 3 種卡片表面層級。\n\n"
            + "4. M3Switch & M3Slider：支援 16dp / 24dp / 28dp 三段圓球形變、斷開式雙段軌道、離散刻度點與懸浮數值膠囊。\n\n"
            + "5. M3TextField & M3Dialog：支援 Filled / Outlined 透明缺口浮動標籤、前後綴驗證、Modal Scrim 遮罩與自動捲動對話框。\n\n"
            + "6. 鍵盤與無障礙：所有互動元件均支援 Tab 鍵盤焦點巡覽、Focus Ring 指示框與 48dp 最小觸控熱區。"
        cancelText: ""
        confirmText: "我知道了"
        confirmVariant: "filled"
        onAccepted: root.lastDialogEvent = "長內容對話框：已確認閱讀更新說明"
    }

    // =========================================================================
    // 5. M3Snackbar 全域提示列實例（透過 T.Overlay.overlay 浮動於視窗底部）
    // =========================================================================
    M3Snackbar {
        id: demoSnackbar
        onActionTriggered: function(actionText) {
            root.lastSnackbarEvent = "Snackbar 動作觸發：「" + actionText + "」"
        }
        onDismissed: function(byUser) {
            root.lastSnackbarEvent = byUser ? "Snackbar：由使用者關閉" : "Snackbar：倒數結束自動關閉"
        }
    }
}