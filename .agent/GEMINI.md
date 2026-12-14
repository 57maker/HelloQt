# UI 開發與設計規範（AppTheme / Material Design 3 Expressive）

本專案所有 QML 使用者介面與互動元件，**必須嚴格基於 `qml/AppTheme/` 元件庫進行設計與實作**，完全對齊 Google Material Design 3（Spec 2025 / Expressive）規範。
目標執行環境為 **Qt 6.7+（開發與部署環境為 Qt 6.8+）**，原生支援可變字型軸（`font.variableAxes`）、等寬數字（`font.features`）與四角獨立圓角（`topLeftRadius` 等）。

---

## 1. 核心鐵則（Hard Rules）

在撰寫或修改任何 QML 介面時，必須遵守以下規範：

1. **禁止硬編碼樣式數值：**
   * 禁止寫死十六進位色碼（如 `"#FFFFFF"`、`"#333333"`）或系統色名（透明 `"transparent"` 除外），一律使用 `M3Color` 語意角色。
   * 禁止寫死字體大小、字重與行高，一律使用 `M3Text` 或 `M3Typography`。
   * 禁止寫死圓角半徑與任意間距，一律使用 `M3Shape` 與 `M3Spacing`；特殊固定尺寸必須包覆 `M3Spacing.scaled(px)` 以支援全域 `uiScale`。
   * 禁止寫死動畫時間（如 `duration: 150`）或隨意指定 `Easing.InOutQuad`，一律使用 `M3Motion` 的時間與貝茲曲線。
2. **優先使用現有 `M3*` 元件：**
   * 禁止直接使用裸 `Text`、`Button`、`Switch`、`Slider`、`TextField`、`Dialog` 或 Qt Quick Controls 預設樣式，一律優先使用 `qml/AppTheme/` 內封裝好的 `M3*` 元件。
   * 禁止引入已淘汰的 Qt 5 `QtGraphicalEffects`（如 `DropShadow`）；若確有必要繪製陰影，僅限使用 Qt 6 的 `QtQuick.Effects.MultiEffect`。
3. **強制遵守語意成對配色（Color Pairing）：**
   * 背景與前景文字／圖示必須成對使用：`primary` 配 `onPrimary`、`primaryContainer` 配 `onPrimaryContainer`、`surface*` 配 `onSurface` / `onSurfaceVariant`、`inverseSurface` 配 `inverseOnSurface`、`error` 配 `onError`、`successContainer` 配 `onSuccessContainer`。
   * 頁面層次優先透過 5 階表面色差（`surface` → `surfaceContainerLow` → `surfaceContainer` → `surfaceContainerHigh` → `surfaceContainerHighest`）建立，減少非必要的即時高斯模糊陰影以維持嵌入式裝置流暢度。
4. **嚴格遵守 ES2016 語法（`qmlcachegen` / QV4 相容）：**
   * 所有 `.qml` 內嵌腳本與 `.mjs` 模組不得使用 ES2018 物件展開（`{ ...obj }`）、可選 `catch {}` 或 Class Fields，避免 `qmlcachegen` 預編譯失敗。
5. **無障礙與觸控體驗：**
   * 所有可互動元素須維持最小 `48×48 dp` 觸控熱區（`M3Spacing.minTouchTarget`）。
   * 所有即時跳動數值（時鐘、播放進度、儀表數值、計數器）一律開啟 `M3Text { tabular: true }` 防止排版抖動。
6. **Qt 6 QML 防呆鐵則（避開實測地雷）：**
   * **禁止同物件 `foo` 與 `onFoo` 命名衝突：** 在同一 QML 物件上同時宣告 `property ... foo` 與 `property ... onFoo: fn()` 時，QML 會將 `onFoo:` 靜默視為 `foo` 的訊號處理器，導致 `onFoo` 永遠為無效值。必須將 `on*` 放進內部子 `QtObject` 再透過 `readonly property alias` 對外暴露（參考 `M3Color.qml` 的 `_onRoles`）。
   * **繼承 `QtQuick.Templates`（`T.*`）必寫隱含尺寸：** 無樣式模板（如 `T.Pane`、`T.Control`、`T.AbstractButton`）不會自動將 `contentWidth` / `contentHeight` 回填至 `implicitWidth` / `implicitHeight`，必須明確綁定，否則在 Layout 內高度會變成 `0`。
   * **`import QtQuick.Templates as T` 命名空間與 `FINAL` 屬性：** 附加屬性必須寫 `T.Overlay.overlay` / `T.Overlay.modal`（不可漏寫 `T.`）；`T.Popup` 已內建 `FINAL` 屬性（如 `topMargin`、`bottomMargin`、`leftMargin`、`rightMargin`、`margins`），僅能直接賦值，禁止用 `property int bottomMargin:` 重複宣告。

---

## 2. QML 模組結構、匯入與字型初始化

### 模組匯入方式
目前 `CMakeLists.txt` 將所有頁面與 `qml/AppTheme/*.qml` 統一註冊於單一 QML 模組 **`AppModule`**（`URI AppModule`）：
* **位於 `AppModule` 內的檔案**（如 `qml/Main.qml`、`qml/M3PreviewPage.qml`、`qml/AppTheme/*.qml`）可直接使用所有 `M3*` Singleton 與元件，**切勿**寫無效的 `import AppTheme`：
  ```qml
  import QtQuick
  import QtQuick.Layouts
  ```
* 若未來另建獨立 QML 模組引用此主題庫，再改以 `import AppModule`（或拆分後的模組 URI）匯入。

### 模組檔案清冊（CMake 註冊區分）
* **Singleton 設計權杖（5 支，CMake 須設 `QT_QML_SINGLETON_TYPE TRUE`）：**
  * `M3Color.qml`（底層依賴同目錄的 `m3_engine.mjs`，由 `@material/material-color-utilities` 以 `--target=es2016` 打包）
  * `M3Spacing.qml`
  * `M3Shape.qml`
  * `M3Typography.qml`
  * `M3Motion.qml`
* **可實例化標準元件（現有 11 支，一般 `QML_FILES`，禁止設為 Singleton）：**
  * 基礎元件：`M3Text.qml`、`M3Icon.qml`、`M3StateLayer.qml`
  * 互動與表單：`M3Button.qml`、`M3Card.qml`、`M3Switch.qml`、`M3Slider.qml`、`M3TextField.qml`
  * 彈窗與導覽：`M3Dialog.qml`、`M3NavigationRail.qml`、`M3Snackbar.qml`
* **規劃中（尚未實作，目前不可引用）：** `M3Menu.qml`、`M3MenuItem.qml`

### C++ 字型初始化（`src/main.cpp`）
內嵌兩支可變字型資源（`:/fonts/NotoSansTC-VariableFont_wght.ttf` 與 `:/fonts/MaterialSymbolsRounded.ttf`）：
* `NotoSansTC-VariableFont_wght.ttf` 載入後設為全域預設字型（`app.setFont(...)`）。
* `MaterialSymbolsRounded.ttf` **僅呼叫 `QFontDatabase::addApplicationFont(...)` 註冊即可，嚴禁再呼叫 `app.setFont(...)` 覆蓋全域預設字型**。

### 主視窗必備綁定
主視窗（`Window` / `ApplicationWindow`）必須將視窗寬度同步至 `M3Spacing`，讓響應式斷點與 `screenMargin` 自動生效：

```qml
Binding {
    target: M3Spacing
    property: "windowWidth"
    value: mainWindow.width
}
```

---

## 3. Design Tokens（Singletons）使用速查

### `M3Color`（CAM16 / HCT Spec 2025 動態色彩引擎）
* **全域主題控制：** `seedColor`、`isDark`、`contrastLevel`（`0.0` / `0.5` / `1.0`）、`variant`（`"tonalSpot"` | `"expressive"` | `"vibrant"` | `"neutral"` | `"monochrome"` | `"fidelity"` | `"content"` | `"rainbow"` | `"fruitSalad"`）、`specVersion`（`"2025"` | `"2021"`）、`platform`（`"phone"` | `"watch"`）、`harmonizeStatusColors`、`successSeedColor`、`warningSeedColor`、`infoSeedColor`。
* **核心色票：**
  * `primary` / `onPrimary` / `primaryContainer` / `onPrimaryContainer` / `primaryDim` / `primaryFixed` / `primaryFixedDim` / `onPrimaryFixed` / `onPrimaryFixedVariant`（`secondary*`、`tertiary*` 結構相同）
  * `error` / `onError` / `errorContainer` / `onErrorContainer` / `errorDim`
  * 擴充狀態色：`success*`、`warning*`、`info*`（各含主色、`on*`、`*Container`、`on*Container`）
* **表面與系統色：** `surface`、`surfaceDim`、`surfaceBright`、`surfaceContainerLowest`、`surfaceContainerLow`、`surfaceContainer`、`surfaceContainerHigh`、`surfaceContainerHighest`、`surfaceTint`、`onSurface`、`onSurfaceVariant`、`outline`、`outlineVariant`、`inverseSurface`、`inverseOnSurface`、`inversePrimary`、`scrim`、`shadow`（相容別名：`background`、`onBackground`、`surfaceVariant`）。
* **停用、狀態層常數與工具函式：** `disabledContainer`、`disabledContent`、`disabledOutline`、`stateHoverOpacity (0.08)`、`stateFocusOpacity (0.10)`、`statePressedOpacity (0.10)`、`stateDraggedOpacity (0.16)`、`withAlpha(c, alpha)`、`stateLayer(contentColor, state)`、`blendState(containerColor, contentColor, state)`、`paletteTone(paletteName, tone)`。

### `M3Spacing`（縮放基準、斷點與間距）
* **全域縮放與斷點：** `uiScale`、`scaled(px)`、`isCompact`（<600）、`isMedium`（600–839）、`isExpanded`（840–1199）、`isLarge`（1200–1599）、`isExtraLarge`（≥1600）、`windowSizeClass`。
* **基礎階梯：** `none (0)`、`xxs (2)`、`xs (4)`、`sm (8)`、`md (12)`、`lg (16)`、`xl (24)`、`xxl (32)`、`xxxl (48)`。
* **語意留白與尺寸：** `screenMargin`（Compact 16 / Medium+ 24）、`paneGap (24)`、`cardPadding (16)`、`dialogPadding (24)`、`sectionGap (24)`、`listItemHorizontal (16)`、`listItemVertical (8)`、`minTouchTarget (48)`、`focusRingWidth (3)`、`focusRingOffset (2)`、`iconSmall (18)`、`iconMedium (24)`、`iconLarge (32)`、`dividerThickness (1)`。

### `M3Shape`（Expressive 10 階圓角與幾何工具）
* **10 階權杖：** `none (0)`、`extraSmall (4)`、`small (8)`、`medium (12)`、`large (16)`、`largeIncreased (20)`、`extraLarge (28)`、`extraLargeIncreased (32)`、`extraExtraLarge (48)`、`full (999)`。
* **元件別名：** `button`、`buttonPressed`、`buttonSmallPressed`、`chip`、`card (12)`、`cardLarge (16)`、`fab (16)`、`fabLarge (28)`、`dialog (28)`、`bottomSheet (28)`、`drawer (16)`、`textField (4)`、`menu (4)`。
* **必用幾何工具：**
  * **動態膠囊圓角動畫：** 必須使用 `M3Shape.fullFor(height)`（回傳 `height * 0.5`），**禁止**對 `M3Shape.full (999)` 做 `Behavior on radius` 動畫。
  * **巢狀圓角容器：** 內層圓角一律使用 `M3Shape.concentric(outerRadius, padding)` 計算同心圓。
  * **非對稱四角：** `cornersTop(r)` / `cornersBottom(r)` / `cornersStart(r)` / `cornersEnd(r)`、`textFieldCorners`、`bottomSheetCorners`、`drawerStartCorners`。

### `M3Typography`（30 組字階）
* 提供 15 種字階角色（`displayLarge/Medium/Small`、`headlineLarge/Medium/Small`、`titleLarge/Medium/Small`、`bodyLarge/Medium/Small`、`labelLarge/Medium/Small`），每組皆含 Baseline、Expressive `*Emphasized` 與 `*LineHeight`。
* 字型槽位與調整：`fontFamily`（預設 `"Noto Sans TC"`）、`brandFontFamily`、`plainFontFamily`、`emphasizedNormalWeight`、`emphasizedMediumWeight`、`cjkLineHeightBoost`（繁體中文預設開啟 +2px 行高補償）、`uiScale`、`scaled(px)`、`tabular(baseFont)`。

### `M3Motion`（Expressive 物理動效權杖）
* 全域開關：`scheme`（`"expressive"` | `"standard"`）、`reducedMotion`。
* **Spatial（位移、縮放、圓角形變，帶微回彈）：** `fastSpatialDuration` / `fastSpatialCurve`、`defaultSpatial*`、`slowSpatial*`。
* **Effects（顏色、透明度、圖示 FILL 切換，零回彈）：** `fastEffectsDuration` / `fastEffectsCurve`、`defaultEffects*`、`slowEffects*`。
* **互動快捷時間：** `stateLayerDuration`、`rippleExpandDuration`、`rippleFadeDuration`。
* **用法範本：**
  ```qml
  Behavior on radius {
      NumberAnimation {
          duration: M3Motion.fastSpatialDuration
          easing.type: Easing.BezierSpline
          easing.bezierCurve: M3Motion.fastSpatialCurve
      }
  }
  ```

---

## 4. 標準元件庫使用指南與避坑重點

| 元件 | 用途與核心屬性 | 開發注意事項（避坑重點） |
|---|---|---|
| **`M3Text`** | 取代所有 `Text`。支援 `role`（15 字階）、`emphasized`、`tabular`、`textColor`。 | 變更文字顏色**一律改 `textColor`**，切勿直接覆寫 `color`（否則會破壞 `enabled: false` 自動降灰）。預設 `Text.PlainText` 與 `FixedHeight`。 |
| **`M3Icon`** | Material Symbols Rounded 可變字型圖示。屬性：`iconName`、`size`、`color`、`filled`、`weight`、`grade`、`opticalSize`、`animateFill`。 | `iconName` 填入官方小寫底線連字名（如 `"play_arrow"`、`"settings"`）。深色模式預設自動套用 `grade: -25` 防止發光膨脹；切換選中態改 `filled: true` 即可平滑填滿。 |
| **`M3StateLayer`** | 自製互動元件專用的 Hover / Pressed / Focus / Dragged 疊層、水波紋與 Focus Ring。屬性：`stateColor`、`radius`、`hovered`、`pressed`、`focused`、`showFocusRing`、`dragged`、`focusRingColor`、`enableRipple`。 | 純視覺不攔截滑鼠事件；須放在背景層並同步父層 `radius`。只綁 `pressed` 會自動由中心擴散水波紋，精準點擊座標則呼叫 `triggerRipple(x, y)`。 |
| **`M3Button`** | `variant`: `"filled"` \| `"tonal"` \| `"elevated"` \| `"outlined"` \| `"text"`；`size`: `"xs"` \| `"sm"` \| `"md"`；`shapeStyle`: `"round"` \| `"square"`；`checkable`（Expressive Toggle）；`iconName` / `trailingIconName` / `iconFilled`；`enableRipple` / `enableElevationShadow` / `enforceTouchTarget`。 | **勿強制寫死 `height: 40`**（會壓壞內建 48dp 觸控熱區 inset）；確實不需 48dp 熱區時請設 `enforceTouchTarget: false`。 |
| **`M3Card`** | `variant`: `"filled"` \| `"elevated"` \| `"outlined"`；`interactive`、`dragged`、`cardRadius`、`enableRipple`、`enableElevationShadow`；訊號：`clicked()`、`pressAndHold()`。 | 內部排版**優先放入 `contentItem: ColumnLayout { ... }`**，以確保自動撐高與 16dp `padding` 生效；滿版封面圖再覆寫 `padding: 0`。背景層 `MouseArea` 不會搶奪卡片內子按鈕的點擊事件。 |
| **`M3Switch`** | `text`（選配）、`checked`、`showIcons`、`checkedIconName`、`uncheckedIconName`、`enableRipple`、`enforceTouchTarget`。 | 不設 `text` 即為純開關；若需未勾選顯示叉號 24dp 圓球，設 `uncheckedIconName: "close"`。 |
| **`M3Slider`** | `size`: `"xs"` (16dp) \| `"sm"` (24dp) \| `"md"` (40dp)；`from`/`to`/`value`/`stepSize`、`showValueLabel`、`showStopIndicator`、`showTicks`、`valueFormatter`、`enforceTouchTarget`。 | 按壓或鍵盤聚焦時上方會浮出約 `40dp` 高的數值膠囊，**緊鄰的父容器避免開啟 `clip: true`** 或須預留上方間距。 |
| **`M3TextField`** | `variant`: `"filled"` \| `"outlined"`；`label`、`placeholderText`、`prefixText`/`suffixText`、`supportingText`、`error`/`errorText`、`leadingIconName`/`trailingIconName`、`leadingIconClickable`/`trailingIconClickable`、`clearable`、`showErrorIcon`、`alwaysFloatLabel`、`showCounter`、`maximumLength`、`reserveSupportingSpace`、`readOnly`、`echoMode`、`validator`；方法：`clear()`、`selectAll()`。 | `outlined` 內建真透明缺口，可直接放在任何 `M3Card` 或彩色表面上；表單驗證頻繁切換錯誤訊息時建議開啟 `reserveSupportingSpace: true` 防止版面跳動。 |
| **`M3Dialog`** | `iconName`、`iconColor`、`title`、`message`、`confirmText`、`cancelText`、`confirmVariant`、`confirmEnabled`、`closeOnAccept`、`showDividers`、`enableElevationShadow`、`extraActions`；預設插槽 `bodyData`；訊號：`accepted()`、`rejected()`。 | **應宣告於頁面根節點（`Flickable` 之外）**。直接寫在 `M3Dialog { ... }` 內的子元件會自動排入可捲動表單區；表單驗證未過可綁定 `confirmEnabled` 或設 `closeOnAccept: false` 手動驗證後 `close()`。 |
| **`M3NavigationRail`** | `items`（`{ label, icon, badge, badgeText, showDot, enabled }`）、`currentIndex`、`expanded`、`showExpandButton`、`collapsedWidth (80)`、`expandedWidth (220)`、`fabIconName`/`fabText`/`fabColor`/`fabContentColor`/`enableFabShadow`、`labelBehavior`、`groupAlignment`、`containerColor`、`showDivider`、`footerData`；訊號：`itemClicked(index)`、`fabClicked()`。 | 直接置於 `RowLayout` 左側並設 `Layout.fillHeight: true`，展開／收合寬度會自動動畫伸縮；`badge > 99` 自動顯示 `"99+"`。 |
| **`M3Snackbar`** | `horizontalAlignment`（`"center"` \| `"left"` \| `"right"`）、`bottomMargin`、`horizontalMargin`、`defaultDuration`、`enableRipple`、`enableElevationShadow`；方法：`show(msg, actionText, options)`、`dismiss()`、`clearQueue()`；訊號：`actionTriggered(actionText)`、`dismissed(byUser)`。 | **掛載於頁面根節點（`Flickable` 之外）**；滑鼠懸停會自動暫停倒數。`options` 支援 `duration`（`0` 表常駐）、`showCloseIcon`、`longerAction`、`iconName`、`iconColor`、`actionCallback`、`replace`；高頻切換提示請傳 `{ replace: true }`，重要通知維持預設 FIFO 排隊。 |

---

## 5. 新增自訂元件的實作準則

當現有 `M3*` 元件無法滿足特定業務需求（例如自訂播放器進度條、列表項、分頁列、標籤頁、選單）時，建立新元件必須遵循：

1. **基底選擇與隱含尺寸：** 可點擊元件繼承 `QtQuick.Templates.AbstractButton` 或 `T.Control`；容器面板繼承 `T.Pane`；複合輸入容器使用 `FocusScope`；不重複手刻鍵盤焦點與無障礙基礎邏輯。**凡繼承 `T.*` 模板皆須明確綁定 `implicitWidth` 與 `implicitHeight`**。
2. **模板命名空間與屬性安全：** 以 `import QtQuick.Templates as T` 匯入時，Overlay 附加屬性一律寫 `T.Overlay.*`；切勿重複宣告 `T.Popup` 等基底的 `FINAL` 屬性（如 `bottomMargin`），亦勿在同一物件同時宣告 `foo` 與 `onFoo: fn()`。
3. **掛載 `M3StateLayer`：** 所有自訂可點擊卡片／清單列／圖示鈕皆須內嵌 `M3StateLayer` 提供一致的 Hover (8%) / Focus (10%) / Pressed (10%) / Dragged (16%) / Ripple 與 Focus Ring。
4. **停用態與深淺模式自適應：** 所有背景、框線、前景綁定皆須處理 `!enabled`（對應 `M3Color.disabled*`），並在切換 `M3Color.isDark` 時即時更新無殘留色。
5. **效能與開關：** 若自訂元件包含陰影或水波紋，應暴露 `enableElevationShadow` / `enableRipple` 屬性，並在 `M3Motion.reducedMotion` 為 `true` 時停用非必要動畫。

---

## 6. UI 變更交付前自檢清單

完成任何 QML 介面開發後，請逐項核對：
- [ ] 全檔無任何硬編碼 Hex 色碼、裸 `Text` 字型設定、寫死圓角或寫死動畫毫秒數。
- [ ] `M3Text` 皆使用 `textColor`（未覆寫 `color`），數字／計時顯示已開啟 `tabular: true`。
- [ ] `M3Color.isDark` 淺色與深色模式切換皆具備清晰對比，無隱形文字、純黑失效 `on*` 角色或錯誤背景層次。
- [ ] 程式碼未包含 ES2018 物件展開（`...`）或其他導致 `qmlcachegen` 失敗的語法。
- [ ] 新增的 `.qml` 元件檔案已同步註冊至 `CMakeLists.txt` 的 `qt_add_qml_module`（且未誤設為 Singleton，亦未誤寫無效的 `import AppTheme`）。
- [ ] 繼承 `T.*` 模板的自訂元件已正確綁定 `implicitWidth` / `implicitHeight`，未覆寫 `FINAL` 屬性，且使用 `T.Overlay`。
- [ ] 多欄 `GridLayout` 內的換行文字與表單欄位已搭配 `Layout.preferredWidth: 0` + `Layout.fillWidth: true`，窄視窗不撐破容器。
