import QtQuick

Window {
    id: mainWindow
    width: 1024
    height: 600
    visible: true
    title: "Material Design 3 Preview"

    Binding {
        target: M3Spacing
        property: "windowWidth"
        value: mainWindow.width
    }

    M3PreviewPage {
        anchors.fill: parent
    }
}