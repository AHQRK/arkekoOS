import QtQuick
import Quickshell

Rectangle { //the white ipados app icon tile, shared by home and launcher
    id: root
    property string icon
    signal tapped()

    width: 88
    height: 88
    radius: 21
    scale: tap.pressed ? 0.9 : 1
    Behavior on scale { NumberAnimation { duration: 90 } }
    gradient: Gradient {
        GradientStop { position: 0; color: "#ffffff" }
        GradientStop { position: 1; color: "#dfe1e8" }
    }

    Image {
        anchors.centerIn: parent
        width: 68
        height: 68
        sourceSize: Qt.size(136, 136)
        source: Quickshell.iconPath(root.icon, "application-x-executable")
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: root.tapped()
    }
}
