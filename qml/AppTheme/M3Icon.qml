import QtQuick

Item {
    id: root

    // =========================================================================
    // 1. 圖示內容與外觀設定
    // =========================================================================
    // 支援 Material Symbols 連字名稱（如 "play_arrow"、"settings"）或 Unicode 碼位
    property string iconName: ""
    // 請對應你透過 FontLoader / QFontDatabase 實際載入的字型家族名稱
    property string fontFamily: "Material Symbols Rounded"

    property int size: M3Spacing.iconMedium     // 預設 24dp（可用 M3Spacing.iconSmall / iconLarge）
    property color color: M3Color.onSurface

    // =========================================================================
    // 2. Material Symbols 4 大可變字型軸（需 Qt 6.7+ 與 Variable Font TTF）
    // =========================================================================
    property bool filled: false                 // FILL: 0 (空心) <-> 1 (實心)
    property int weight: 400                    // wght: 100 ~ 700（M3 標準 400）
    property int grade: M3Color.isDark ? -25 : 0 // GRAD: 深色模式預設 -25 避免發光膨脹
    property real opticalSize: Math.max(20, Math.min(48, Math.round(size / Math.max(0.1, M3Spacing.uiScale))))
    property bool animateFill: false

    property real _fillValue: filled ? 1.0 : 0.0
    Behavior on _fillValue {
        enabled: root.animateFill && !M3Motion.reducedMotion
        NumberAnimation {
            duration: M3Motion.fastEffectsDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: M3Motion.fastEffectsCurve
        }
    }

    implicitWidth: size
    implicitHeight: size

    Text {
        id: glyph
        anchors.centerIn: parent
        text: root.iconName
        color: root.enabled ? root.color : M3Color.disabledContent
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering

        font.family: root.fontFamily
        font.pixelSize: root.size
        // 若目標環境低於 Qt 6.7，請移除下行 variableAxes 並改為切換靜態 Filled/Outlined 字型檔
        font.variableAxes: ({
            "FILL": root._fillValue,
            "wght": root.weight,
            "GRAD": root.grade,
            "opsz": root.opticalSize
        })

        Behavior on color {
            ColorAnimation {
                duration: M3Motion.fastEffectsDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: M3Motion.fastEffectsCurve
            }
        }
    }
}