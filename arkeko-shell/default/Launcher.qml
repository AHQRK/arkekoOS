import QtQuick
import Quickshell
import Quickshell.Wayland //needed for PanelWindow and keyboard focus
import ".."

PanelWindow { //full screen search, same look as the home screen
    id: root

    visible: ShellState.launcherOpen && ShellState.cfg.launcher.enabled
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore //covers the whole screen
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "arkeko-launcher"

    onVisibleChanged: {
        if (!root.visible) return
        searchInput.text = "" //clears the old search
        apps.positionViewAtBeginning()
        searchInput.forceActiveFocus()
    }

    component AppTile: Rectangle { //the same white icon tile as home
        id: tile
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
            source: Quickshell.iconPath(tile.icon, "application-x-executable")
        }
        MouseArea {
            id: tap
            anchors.fill: parent
            onClicked: tile.tapped()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: ShellState.theme.surfaceDim
        Keys.onEscapePressed: ShellState.closeAll()

        MouseArea { //clicking empty space closes
            anchors.fill: parent
            onClicked: ShellState.closeAll()
        }

        Rectangle { //glass search pill
            id: searchBox
            anchors { top: parent.top; topMargin: 48; horizontalCenter: parent.horizontalCenter }
            width: 420
            height: 46
            radius: 23
            color: ShellState.theme.glass
            border.color: ShellState.theme.glassBorder

            TextInput {
                id: searchInput
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                color: ShellState.theme.text
                font.pixelSize: 16
                onTextChanged: ShellState.searchQuery = text
                onAccepted: ShellState.submitSearch()
            }
            Text {
                anchors.centerIn: parent
                visible: searchInput.text === ""
                text: "Search"
                color: ShellState.theme.textMuted
                font.pixelSize: 16
            }
        }

        GridView { //same icon grid as home
            id: apps
            anchors {
                top: searchBox.bottom
                topMargin: 32
                bottom: parent.bottom
                bottomMargin: 32
                left: parent.left
                right: parent.right
                leftMargin: parent.width * 0.07
                rightMargin: parent.width * 0.07
            }
            clip: true
            cellWidth: width / ShellState.cfg.home.columns
            cellHeight: 140
            boundsBehavior: Flickable.StopAtBounds
            model: ShellState.launcherResults //apps, or skin names after /skin

            delegate: Item {
                required property var modelData
                readonly property bool isSkin: typeof modelData === "string"
                width: apps.cellWidth
                height: apps.cellHeight

                Column {
                    anchors.centerIn: parent
                    width: parent.width - 16
                    spacing: 8

                    AppTile {
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon: isSkin ? "preferences-desktop-theme" : modelData.icon
                        onTapped: {
                            if (isSkin) {
                                ShellState.setSkin(modelData)
                                ShellState.closeAll()
                            } else {
                                ShellState.launchApp(modelData)
                            }
                        }
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: isSkin ? modelData : modelData.name
                        color: ShellState.theme.text
                        style: Text.Raised
                        styleColor: "#80000000"
                        font.pixelSize: 13
                    }
                }
            }
        }
    }
}
