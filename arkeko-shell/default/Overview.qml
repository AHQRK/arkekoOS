import QtQuick
import Quickshell
import Quickshell.Wayland //needed for PanelWindow and ScreencopyView
import Quickshell.Hyprland //needed for Hyprland.toplevels
import ".."

PanelWindow { //full screen app switcher with live window cards
    id: root

    visible: ShellState.overviewOpen && ShellState.cfg.overview.enabled
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "arkeko-overview"

    onVisibleChanged: {
        if (!root.visible) return
        Hyprland.refreshToplevels() //makes sure every window has a capture handle
        background.forceActiveFocus()
    }

    Rectangle {
        id: background
        anchors.fill: parent
        color: ShellState.theme.surfaceDim
        Keys.onEscapePressed: ShellState.closeAll()

        MouseArea { //clicking empty space closes
            anchors.fill: parent
            onClicked: ShellState.closeAll()
        }

        Text {
            anchors.centerIn: parent
            visible: cards.count === 0
            text: "No open windows"
            color: ShellState.theme.textMuted
            font.pixelSize: 16
        }

        GridView {
            id: cards
            anchors {
                fill: parent
                topMargin: 48
                bottomMargin: 32
                leftMargin: parent.width * 0.07
                rightMargin: parent.width * 0.07
            }
            clip: true
            cellWidth: width / 3
            cellHeight: cellWidth * 0.6 + 36
            boundsBehavior: Flickable.StopAtBounds
            model: Hyprland.toplevels

            delegate: Item {
                id: card
                required property var modelData
                readonly property string appId: modelData.wayland?.appId ?? ""
                readonly property string icon: DesktopEntries.heuristicLookup(appId)?.icon || appId
                width: cards.cellWidth
                height: cards.cellHeight

                Rectangle { //glass card
                    id: glass
                    anchors { top: parent.top; left: parent.left; right: parent.right; margins: 14 }
                    height: parent.height - 56
                    radius: 28
                    color: ShellState.theme.glass
                    border.color: card.modelData.activated ? ShellState.theme.accent : ShellState.theme.glassBorder
                    border.width: card.modelData.activated ? 2 : 1
                    scale: tap.pressed ? 0.96 : 1
                    Behavior on scale { NumberAnimation { duration: 90 } }

                    ScreencopyView { //live thumbnail, only captures while overview is open
                        id: preview
                        anchors.centerIn: parent
                        constraintSize: Qt.size(glass.width - 24, glass.height - 24)
                        captureSource: root.visible ? card.modelData.wayland : null
                        live: true
                    }
                    Image { //shown until the first frame arrives
                        anchors.centerIn: parent
                        visible: !preview.hasContent
                        width: 68
                        height: 68
                        sourceSize: Qt.size(136, 136)
                        source: Quickshell.iconPath(card.icon, "application-x-executable")
                    }
                }

                Text {
                    anchors { top: glass.bottom; topMargin: 8; left: glass.left; right: glass.right }
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: card.modelData.title
                    color: ShellState.theme.text
                    style: Text.Raised
                    styleColor: "#80000000"
                    font.pixelSize: 13
                }

                MouseArea {
                    id: tap
                    anchors.fill: glass
                    onClicked: {
                        if (card.modelData.workspace?.name === "special:minimized") ShellState.restoreWindow(card.modelData.address)
                        else ShellState.focusWindow(card.modelData.address)
                    }
                }
            }
        }
    }
}
