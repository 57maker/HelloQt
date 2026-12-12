pragma Singleton
import QtQuick

QtObject {
    id: root

    // =========================================================================
    // 1. 外部控制介面（只需修改這兩個屬性，整支 App 自動重算所有色票）
    // =========================================================================
    property color seedColor: "#0061A4"   // 外部給定的主色（支援 Hex 字串或 QColor）
    property bool isDark: false           // 淺色 / 深色模式切換

    // =========================================================================
    // 2. 內部色彩空間轉換引擎（RGB -> Hue/Sat -> CIE L* Tone 鎖定）
    // =========================================================================
    readonly property var _seedInfo: _extractHueSat(seedColor)
    readonly property real _hue: _seedInfo.hue
    // 若外部傳入純灰階（飽和度趨近 0），自動抑制彩度避免色偏
    readonly property real _chromaScale: Math.min(1.0, _seedInfo.sat / 0.25)

    function _extractHueSat(c) {
        let r = c.r, g = c.g, b = c.b
        let max = Math.max(r, g, b)
        let min = Math.min(r, g, b)
        let d = max - min
        let h = 0.0
        if (d > 0.0001) {
            if (max === r)      h = ((g - b) / d + (g < b ? 6.0 : 0.0)) * 60.0
            else if (max === g) h = ((b - r) / d + 2.0) * 60.0
            else                h = ((r - g) / d + 4.0) * 60.0
        }
        let l = (max + min) * 0.5
        let s = (d === 0.0) ? 0.0 : d / (1.0 - Math.abs(2.0 * l - 1.0))
        return { hue: h, sat: s }
    }

    // 核心函式：給定色相 (0~360)、飽和度 (0~1) 與感知明度 Tone (0~100)
    // 透過 10 次二分搜尋匹配 CIE L* 相對亮度，確保黃色與藍色在相同 Tone 下具備相同對比度
    function toneColor(hueDeg, saturation, tone, applyGrayGuard = true) {
        let t = Math.max(0.0, Math.min(100.0, tone))
        if (t <= 0.0) return Qt.rgba(0, 0, 0, 1)
        if (t >= 100.0) return Qt.rgba(1, 1, 1, 1)

        let h = (((hueDeg % 360.0) + 360.0) % 360.0) / 360.0
        let sat = Math.max(0.0, Math.min(1.0, saturation * (applyGrayGuard ? _chromaScale : 1.0)))

        // CIE L* 轉線性相對亮度 Y (0.0 ~ 1.0)
        let targetY = (t > 8.0) ? Math.pow((t + 16.0) / 116.0, 3.0) : (t / 903.3)

        let low = 0.0, high = 1.0, mid = 0.5
        for (let i = 0; i < 10; ++i) {
            mid = (low + high) * 0.5
            let cand = Qt.hsla(h, sat, mid, 1.0)
            let rl = cand.r <= 0.04045 ? cand.r / 12.92 : Math.pow((cand.r + 0.055) / 1.055, 2.4)
            let gl = cand.g <= 0.04045 ? cand.g / 12.92 : Math.pow((cand.g + 0.055) / 1.055, 2.4)
            let bl = cand.b <= 0.04045 ? cand.b / 12.92 : Math.pow((cand.b + 0.055) / 1.055, 2.4)
            let y = 0.2126 * rl + 0.7152 * gl + 0.0722 * bl

            if (y < targetY) low = mid
            else high = mid
        }
        return Qt.hsla(h, sat, mid, 1.0)
    }

    // =========================================================================
    // 3. M3 完整語意色彩角色（Semantic Color Roles）
    // =========================================================================

    // --- Primary 主色調盤 (色相 = H, 高彩度) ---
    readonly property color primary:            isDark ? toneColor(_hue, 0.75, 80) : toneColor(_hue, 0.75, 40)
    readonly property color onPrimary:          isDark ? toneColor(_hue, 0.75, 20) : toneColor(_hue, 0.75, 100)
    readonly property color primaryContainer:   isDark ? toneColor(_hue, 0.65, 30) : toneColor(_hue, 0.70, 90)
    readonly property color onPrimaryContainer: isDark ? toneColor(_hue, 0.70, 90) : toneColor(_hue, 0.80, 10)

    // --- Secondary 輔色調盤 (色相 = H, 低彩度) ---
    readonly property color secondary:            isDark ? toneColor(_hue, 0.28, 80) : toneColor(_hue, 0.28, 40)
    readonly property color onSecondary:          isDark ? toneColor(_hue, 0.28, 20) : toneColor(_hue, 0.28, 100)
    readonly property color secondaryContainer:   isDark ? toneColor(_hue, 0.26, 30) : toneColor(_hue, 0.30, 90)
    readonly property color onSecondaryContainer: isDark ? toneColor(_hue, 0.30, 90) : toneColor(_hue, 0.35, 10)

    // --- Tertiary 強調色調盤 (色相 = H + 60°, 中彩度) ---
    readonly property color tertiary:            isDark ? toneColor(_hue + 60, 0.45, 80) : toneColor(_hue + 60, 0.45, 40)
    readonly property color onTertiary:          isDark ? toneColor(_hue + 60, 0.45, 20) : toneColor(_hue + 60, 0.45, 100)
    readonly property color tertiaryContainer:   isDark ? toneColor(_hue + 60, 0.40, 30) : toneColor(_hue + 60, 0.45, 90)
    readonly property color onTertiaryContainer: isDark ? toneColor(_hue + 60, 0.45, 90) : toneColor(_hue + 60, 0.50, 10)

    // =========================================================================
    // 4. 擴充語意狀態色（Success / Warning，固定語意色相，不受 seedColor 影響）
    // =========================================================================

    // --- Success 成功調盤 (固定語意綠 Hue 145°) ---
    readonly property color success:            isDark ? toneColor(145, 0.65, 80, false) : toneColor(145, 0.70, 40, false)
    readonly property color onSuccess:          isDark ? toneColor(145, 0.65, 20, false) : toneColor(145, 0.70, 100, false)
    readonly property color successContainer:   isDark ? toneColor(145, 0.55, 30, false) : toneColor(145, 0.60, 90, false)
    readonly property color onSuccessContainer: isDark ? toneColor(145, 0.60, 90, false) : toneColor(145, 0.75, 10, false)

    // --- Warning 警告調盤 (固定語意琥珀黃 Hue 42°) ---
    readonly property color warning:            isDark ? toneColor(42, 0.80, 80, false) : toneColor(32, 0.85, 40, false)
    readonly property color onWarning:          isDark ? toneColor(42, 0.80, 20, false) : toneColor(32, 0.85, 100, false)
    readonly property color warningContainer:   isDark ? toneColor(42, 0.70, 30, false) : toneColor(32, 0.80, 90, false)
    readonly property color onWarningContainer: isDark ? toneColor(42, 0.75, 90, false) : toneColor(32, 0.85, 10, false)

    // --- Error 錯誤警示調盤 (固定語意紅 Hue 25°, 不隨主色偏移) ---
    readonly property color error:            isDark ? toneColor(25, 0.75, 80, false) : toneColor(0, 0.75, 40, false)
    readonly property color onError:          isDark ? toneColor(25, 0.75, 20, false) : toneColor(0, 0.75, 100, false)
    readonly property color errorContainer:   isDark ? toneColor(25, 0.65, 30, false) : toneColor(0, 0.70, 90, false)
    readonly property color onErrorContainer: isDark ? toneColor(25, 0.70, 90, false) : toneColor(0, 0.80, 10, false)

    // =========================================================================
    // 5. Disabled 停用狀態權杖（基於 onSurface 固定透明度 12% 與 38%）
    // =========================================================================
    readonly property color disabledContainer: Qt.rgba(onSurface.r, onSurface.g, onSurface.b, 0.12)
    readonly property color disabledContent:   Qt.rgba(onSurface.r, onSurface.g, onSurface.b, 0.38)
    readonly property color disabledOutline:   Qt.rgba(onSurface.r, onSurface.g, onSurface.b, 0.12)    

    // --- Neutral 表面與 5 階色調高度容器 (色相 = H, 極低彩度 0.06) ---
    readonly property color surface:                 isDark ? toneColor(_hue, 0.06, 6)  : toneColor(_hue, 0.06, 98)
    readonly property color surfaceContainerLowest:  isDark ? toneColor(_hue, 0.06, 4)  : toneColor(_hue, 0.06, 100)
    readonly property color surfaceContainerLow:     isDark ? toneColor(_hue, 0.06, 10) : toneColor(_hue, 0.06, 96)
    readonly property color surfaceContainer:        isDark ? toneColor(_hue, 0.07, 12) : toneColor(_hue, 0.07, 94)
    readonly property color surfaceContainerHigh:    isDark ? toneColor(_hue, 0.07, 17) : toneColor(_hue, 0.07, 92)
    readonly property color surfaceContainerHighest: isDark ? toneColor(_hue, 0.08, 22) : toneColor(_hue, 0.08, 90)

    readonly property color onSurface:        isDark ? toneColor(_hue, 0.05, 90) : toneColor(_hue, 0.05, 10)
    readonly property color onSurfaceVariant: isDark ? toneColor(_hue, 0.12, 80) : toneColor(_hue, 0.12, 30)

    // --- Neutral Variant 邊框與分隔線 (色相 = H, 微彩度 0.14) ---
    readonly property color outline:        isDark ? toneColor(_hue, 0.14, 60) : toneColor(_hue, 0.14, 50)
    readonly property color outlineVariant: isDark ? toneColor(_hue, 0.14, 30) : toneColor(_hue, 0.14, 80)

    // --- Inverse 反轉色與 Scrim 遮罩 ---
    readonly property color inverseSurface:   isDark ? toneColor(_hue, 0.06, 90) : toneColor(_hue, 0.06, 20)
    readonly property color inverseOnSurface: isDark ? toneColor(_hue, 0.05, 20) : toneColor(_hue, 0.05, 95)
    readonly property color inversePrimary:   isDark ? toneColor(_hue, 0.75, 40) : toneColor(_hue, 0.75, 80)
    readonly property color scrim:            "#000000"
}