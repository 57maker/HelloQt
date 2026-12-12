import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import HelloApp

ApplicationWindow {
    id: window
    width: 1024
    height: 600
    visible: true
    title: "Pi Audio Player Hello World"
    color: M3Color.surface

    Component.onCompleted: {
        M3Color.isDark = true
    }

    // 實例化 C++ 後端物件
    Backend {
        id: backend
    }

    Rectangle {
        anchors.fill: parent
        color: M3Color.surface

        Behavior on color {
            ColorAnimation { duration: 150 }
        }

        // M3 主卡片容器
        Rectangle {
            id: mainCard
            anchors.centerIn: parent
            width: Math.min(parent.width - M3Spacing.screenMargin * 2, 720)
            implicitHeight: contentColumn.implicitHeight + M3Spacing.xxl * 2
            radius: M3Shape.card
            color: M3Color.surfaceContainer
            border.width: 1
            border.color: M3Color.outlineVariant

            Behavior on color {
                ColorAnimation { duration: 150 }
            }

            ColumnLayout {
                id: contentColumn
                anchors.fill: parent
                anchors.margins: M3Spacing.xxl
                spacing: M3Spacing.xl

                Text {
                    text: "Qt 6 + QML + EGLFS 啟動成功"
                    font: M3Typography.headlineLarge
                    lineHeight: M3Typography.headlineLargeLineHeight
                    lineHeightMode: Text.FixedHeight
                    color: M3Color.onSurface
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }

                // 狀態顯示區塊（Primary Container）
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: statusText.implicitHeight + M3Spacing.cardPadding * 2
                    radius: M3Shape.medium
                    color: M3Color.primaryContainer

                    Behavior on color {
                        ColorAnimation { duration: 150 }
                    }

                    Text {
                        id: statusText
                        anchors.centerIn: parent
                        width: parent.width - M3Spacing.cardPadding * 2
                        text: backend.statusText
                        font: M3Typography.titleLarge
                        lineHeight: M3Typography.titleLargeLineHeight
                        lineHeightMode: Text.FixedHeight
                        color: M3Color.onPrimaryContainer
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                    }
                }

                // 操作按鈕列
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: M3Spacing.lg

                    // M3 Filled Button（主要按鈕）
                    Button {
                        id: actionButton
                        text: "測試觸控與 C++ 呼叫"
                        implicitHeight: M3Typography.scaled(54)
                        leftPadding: M3Spacing.xl
                        rightPadding: M3Spacing.xl
                        onClicked: backend.onButtonClicked()

                        background: Rectangle {
                            radius: Math.min(height / 2, M3Shape.button)
                            color: actionButton.enabled ? M3Color.primary : M3Color.disabledContainer

                            // M3 State Layer（Hover / Pressed）
                            Rectangle {
                                anchors.fill: parent
                                radius: parent.radius
                                color: M3Color.onPrimary
                                opacity: !actionButton.enabled ? 0.0
                                       : actionButton.down     ? 0.12
                                       : actionButton.hovered  ? 0.08
                                       : 0.0
                            }
                        }

                        contentItem: Text {
                            text: actionButton.text
                            font: M3Typography.titleMedium
                            lineHeight: M3Typography.titleMediumLineHeight
                            lineHeightMode: Text.FixedHeight
                            color: actionButton.enabled ? M3Color.onPrimary : M3Color.disabledContent
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    // M3 Filled Tonal Button（切換深／淺色主題）
                    Button {
                        id: themeToggleButton
                        text: M3Color.isDark ? "切換淺色主題" : "切換深色主題"
                        implicitHeight: M3Typography.scaled(54)
                        leftPadding: M3Spacing.xl
                        rightPadding: M3Spacing.xl
                        onClicked: M3Color.isDark = !M3Color.isDark

                        background: Rectangle {
                            radius: Math.min(height / 2, M3Shape.button)
                            color: themeToggleButton.enabled ? M3Color.secondaryContainer : M3Color.disabledContainer

                            Rectangle {
                                anchors.fill: parent
                                radius: parent.radius
                                color: M3Color.onSecondaryContainer
                                opacity: !themeToggleButton.enabled ? 0.0
                                       : themeToggleButton.down     ? 0.12
                                       : themeToggleButton.hovered  ? 0.08
                                       : 0.0
                            }
                        }

                        contentItem: Text {
                            text: themeToggleButton.text
                            font: M3Typography.titleMedium
                            lineHeight: M3Typography.titleMediumLineHeight
                            lineHeightMode: Text.FixedHeight
                            color: themeToggleButton.enabled ? M3Color.onSecondaryContainer : M3Color.disabledContent
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }
    }
}
