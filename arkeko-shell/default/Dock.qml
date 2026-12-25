import QtQuick
import ".." //needed so default/Dock.qml can see ShellState
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

Scope {
    PanelWindow { //floating ipados glass dock
        id: root
        Component.onCompleted: Hyprland.refreshToplevels() //learns where already open windows are
        readonly property bool atHome: ShellState.homeOpen || !Hyprland.toplevels.values.some(w => w.workspace?.id === Hyprland.focusedWorkspace?.id) //also true when everything is closed or minimized
        anchors.bottom: true
        margins.bottom: 12
        implicitWidth: dockRow.implicitWidth + 28
        implicitHeight: 92
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "arkeko-dock"
        visible: ShellState.cfg.dock.enabled && !ShellState.hideForFullscreen && (atHome || minRepeater.count > 0)

        //turns pinned names into real installed apps so icons and launching match
        readonly property var pinned: ShellState.cfg.dock.pinnedApps
            .map(n => (ShellState.allApps.length, DesktopEntries.heuristicLookup(n)
                ?? ShellState.allApps.find(a => a.name.toLowerCase().startsWith(n.split("-")[0]))))
            .filter(e => e)

        component Tile: Rectangle {
            property string icon
            signal tapped()
            width: 68
            height: 68
            radius: 16
            scale: area.pressed ? 0.9 : 1
            gradient: Gradient {
                GradientStop { position: 0; color: "#ffffff" }
                GradientStop { position: 1; color: "#dfe1e8" }
            }
            Image {
                anchors.centerIn: parent
                width: 52
                height: 52
                sourceSize: Qt.size(104, 104)
                source: Quickshell.iconPath(icon, "application-x-executable")
            }
            MouseArea {
                id: area
                anchors.fill: parent
                onClicked: parent.tapped()
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: 30
            color: ShellState.theme.glass
            border.color: ShellState.theme.glassBorder

            Row {
                id: dockRow
                anchors.centerIn: parent
                spacing: 14

                Repeater {
                    model: root.atHome ? root.pinned : []
                    delegate: Tile {
                        required property var modelData
                        icon: modelData.icon
                        onTapped: ShellState.launchApp(modelData)
                    }
                }

                Rectangle { //divider between pinned and minimized
                    visible: root.atHome && minRepeater.count > 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 48
                    color: ShellState.theme.glassBorder
                }

                Repeater {
                    id: minRepeater
                    model: Hyprland.toplevels.values.filter(w => w.workspace && w.workspace.name === "special:minimized")
                    delegate: Tile {
                        required property var modelData
                        readonly property string appId: modelData.wayland?.appId ?? ""
                        icon: DesktopEntries.heuristicLookup(appId)?.icon || appId
                        onTapped: ShellState.restoreWindow(modelData.address)
                    }
                }
            }
        }
    }
}
