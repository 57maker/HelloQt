import QtQuick

Text {
    id: root

    // =========================================================================
    // 1. M3 字階與語意樣式介面
    // =========================================================================
    // 支援全部 15 種 M3 標準字階角色：
    // displayLarge  | displayMedium  | displaySmall
    // headlineLarge | headlineMedium | headlineSmall
    // titleLarge    | titleMedium    | titleSmall
    // bodyLarge     | bodyMedium     | bodySmall
    // labelLarge    | labelMedium    | labelSmall
    property string role: "bodyMedium"

    // M3 Expressive 強調字重開關（15 種 role x 2 = 完整 30 組字階）
    property bool emphasized: false

    // 等寬數字開關（需 Qt 6.7+，適合時鐘、播放進度、感測器數值防止跳動）
    property bool tabular: false

    // 語意文字色：建議一律設定 textColor，避免直接覆寫 color 破壞停用狀態綁定
    property color textColor: M3Color.onSurface

    // =========================================================================
    // 2. 內部字型與行高解析（維持對 M3Typography 的響應式綁定，支援 uiScale 即時縮放）
    // =========================================================================
    readonly property font _baseFont: {
        switch (role) {
        case "displayLarge":   return emphasized ? M3Typography.displayLargeEmphasized   : M3Typography.displayLarge
        case "displayMedium":  return emphasized ? M3Typography.displayMediumEmphasized  : M3Typography.displayMedium
        case "displaySmall":   return emphasized ? M3Typography.displaySmallEmphasized   : M3Typography.displaySmall
        case "headlineLarge":  return emphasized ? M3Typography.headlineLargeEmphasized  : M3Typography.headlineLarge
        case "headlineMedium": return emphasized ? M3Typography.headlineMediumEmphasized : M3Typography.headlineMedium
        case "headlineSmall":  return emphasized ? M3Typography.headlineSmallEmphasized  : M3Typography.headlineSmall
        case "titleLarge":     return emphasized ? M3Typography.titleLargeEmphasized     : M3Typography.titleLarge
        case "titleMedium":    return emphasized ? M3Typography.titleMediumEmphasized    : M3Typography.titleMedium
        case "titleSmall":     return emphasized ? M3Typography.titleSmallEmphasized     : M3Typography.titleSmall
        case "bodyLarge":      return emphasized ? M3Typography.bodyLargeEmphasized      : M3Typography.bodyLarge
        case "bodyMedium":     return emphasized ? M3Typography.bodyMediumEmphasized     : M3Typography.bodyMedium
        case "bodySmall":      return emphasized ? M3Typography.bodySmallEmphasized      : M3Typography.bodySmall
        case "labelLarge":     return emphasized ? M3Typography.labelLargeEmphasized     : M3Typography.labelLarge
        case "labelMedium":    return emphasized ? M3Typography.labelMediumEmphasized    : M3Typography.labelMedium
        case "labelSmall":     return emphasized ? M3Typography.labelSmallEmphasized     : M3Typography.labelSmall
        default:               return emphasized ? M3Typography.bodyMediumEmphasized     : M3Typography.bodyMedium
        }
    }

    readonly property int _resolvedLineHeight: {
        switch (role) {
        case "displayLarge":   return M3Typography.displayLargeLineHeight
        case "displayMedium":  return M3Typography.displayMediumLineHeight
        case "displaySmall":   return M3Typography.displaySmallLineHeight
        case "headlineLarge":  return M3Typography.headlineLargeLineHeight
        case "headlineMedium": return M3Typography.headlineMediumLineHeight
        case "headlineSmall":  return M3Typography.headlineSmallLineHeight
        case "titleLarge":     return M3Typography.titleLargeLineHeight
        case "titleMedium":    return M3Typography.titleMediumLineHeight
        case "titleSmall":     return M3Typography.titleSmallLineHeight
        case "bodyLarge":      return M3Typography.bodyLargeLineHeight
        case "bodyMedium":     return M3Typography.bodyMediumLineHeight
        case "bodySmall":      return M3Typography.bodySmallLineHeight
        case "labelLarge":     return M3Typography.labelLargeLineHeight
        case "labelMedium":    return M3Typography.labelMediumLineHeight
        case "labelSmall":     return M3Typography.labelSmallLineHeight
        default:               return M3Typography.bodyMediumLineHeight
        }
    }

    // =========================================================================
    // 3. 原生 Text 預設安全綁定
    // =========================================================================
    font: tabular ? M3Typography.tabular(_baseFont) : _baseFont
    lineHeight: _resolvedLineHeight
    lineHeightMode: Text.FixedHeight
    color: enabled ? textColor : M3Color.disabledContent
    textFormat: Text.PlainText
}