pragma Singleton
import QtQuick

QtObject {
    id: root

    // =========================================================================
    // 1. 全域動效方案與無障礙／低耗能開關
    // =========================================================================
    // "expressive"（M3 推薦預設，空間動畫帶微回彈） | "standard"（克制實用風格）
    property string scheme: "expressive"
    // 開啟後所有動效時間歸零（適合無障礙需求或極低階硬體）
    property bool reducedMotion: false

    readonly property bool _isExpressive: scheme === "expressive"

    function _dur(ms) {
        return reducedMotion ? 0 : ms
    }

    // =========================================================================
    // 2. Spatial 空間動效（位移、縮放、圓角形變，允許回彈）
    //    Qt Easing.BezierSpline 曲線格式：[x1, y1, x2, y2, 1.0, 1.0]
    // =========================================================================
    readonly property int fastSpatialDuration:    _dur(350)
    readonly property int defaultSpatialDuration: _dur(500)
    readonly property int slowSpatialDuration:    _dur(_isExpressive ? 650 : 750)

    readonly property var fastSpatialCurve: _isExpressive
        ? [0.42, 1.67, 0.21, 0.90, 1.0, 1.0]
        : [0.27, 1.06, 0.18, 1.00, 1.0, 1.0]

    readonly property var defaultSpatialCurve: _isExpressive
        ? [0.38, 1.21, 0.22, 1.00, 1.0, 1.0]
        : [0.27, 1.06, 0.18, 1.00, 1.0, 1.0]

    readonly property var slowSpatialCurve: _isExpressive
        ? [0.39, 1.29, 0.35, 0.98, 1.0, 1.0]
        : [0.27, 1.06, 0.18, 1.00, 1.0, 1.0]

    // =========================================================================
    // 3. Effects 效果動效（顏色、透明度、圖示 FILL 切換，零回彈）
    // =========================================================================
    readonly property int fastEffectsDuration:    _dur(150)
    readonly property int defaultEffectsDuration: _dur(200)
    readonly property int slowEffectsDuration:    _dur(300)

    readonly property var fastEffectsCurve:    [0.31, 0.94, 0.34, 1.00, 1.0, 1.0]
    readonly property var defaultEffectsCurve: [0.34, 0.80, 0.34, 1.00, 1.0, 1.0]
    readonly property var slowEffectsCurve:    [0.34, 0.88, 0.34, 1.00, 1.0, 1.0]

    // =========================================================================
    // 4. 常用互動快捷時間
    // =========================================================================
    readonly property int stateLayerDuration:   fastEffectsDuration
    readonly property int rippleExpandDuration: _dur(280)
    readonly property int rippleFadeDuration:   _dur(180)
}