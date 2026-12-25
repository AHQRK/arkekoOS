import QtQuick
import Quickshell
import Quickshell.Hyprland //needed to see if the desktop is empty
import Quickshell.Wayland //needed for the desktop-layer PanelWindow
import Quickshell.Io //needed to ask systemd about the tablet driver
import Quickshell.Services.Mpris //needed for live Spotify now-playing widget
import Quickshell.Services.UPower //needed for the battery readout
import ".."

Scope { //needed so Loader inside SkinLoader can mount PanelWindow cleanly on Wayland
    PanelWindow { //ipados home screen that sits on the desktop, above the wallpaper and below windows
        id: root
        Component.onCompleted: Hyprland.refreshToplevels() //learns where already open windows are

        readonly property bool atHome: ShellState.homeOpen || !Hyprland.toplevels.values.some(w => w.workspace?.id === Hyprland.focusedWorkspace?.id) //also true when everything is closed or minimized
        visible: atHome && ShellState.cfg.home.enabled
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "arkeko-home"

        property var player: Mpris.players.values.find(p => p.identity.toLowerCase().includes("spotify")) ?? Mpris.players.values[0] ?? null
        property date now: new Date()

        Timer {
            interval: 1000
            running: root.visible
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                root.now = new Date()
                otdCheck.running = true
            }
        }

        Process { //reads the real tablet driver state instead of guessing
            id: otdCheck
            command: ["systemctl", "--user", "is-active", "--quiet", "opentabletdriver"]
            onExited: code => ShellState.otdRunning = code === 0
        }

        component Widget: Rectangle { //glass widget, two app columns wide
            property string title
            property string subtitle
            property bool active: false
            signal tapped()
            width: (widgets.width - 2 * widgets.spacing) / 3
            height: 160
            radius: 28
            color: ShellState.theme.glass
            border.color: ShellState.theme.glassBorder

            Rectangle {
                width: 10
                height: 10
                radius: width/2
                color: !active ? "grey" : ShellState.theme.accent
                anchors.top:parent.top
                anchors.right:parent.right
                anchors.margins: 20

            }

            Column {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 20 }
                spacing: 2
                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: title
                    color: ShellState.theme.text
                    font.pixelSize: 30
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: subtitle
                    color: ShellState.theme.text
                    opacity: 0.75
                    font.pixelSize: 14
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: parent.tapped()
            }
        }

        component StatusText: Text { //small status bar text
            color: ShellState.theme.text
            style: Text.Raised
            styleColor: "#60000000"
            font.pixelSize: 15
            font.weight: Font.DemiBold
        }

        StatusText {
            anchors { top: parent.top; left: parent.left; margins: 8; leftMargin: 24 }
            text: Qt.formatDateTime(root.now, "h:mm   ddd MMM d")
        }
        StatusText {
            anchors { top: parent.top; right: parent.right; margins: 8; rightMargin: 24 }
            visible: UPower.displayDevice.isLaptopBattery
            text: Math.round(UPower.displayDevice.percentage * 100) + "%"
        }

        Row {
            id: widgets
            anchors { top: parent.top; topMargin: 48; left: pages.left; right: pages.right }
            spacing: 28

            Widget {
                visible: ShellState.cfg.home.showClock
                title: Qt.formatDate(root.now, "d")
                subtitle: Qt.formatDate(root.now, "dddd, MMMM")
            }
            Widget {
                visible: ShellState.cfg.home.showSpotify
                title: root.player ? root.player.trackTitle : "Not Playing"
                subtitle: root.player ? root.player.trackArtist : "Music"
                onTapped: if (root.player) root.player.togglePlaying()
            }
            Widget {
                visible: ShellState.cfg.home.showTabletWidget
                active: ShellState.otdRunning
                title: ShellState.otdRunning ? "On" : "Off"
                subtitle: "Tablet driver"
                onTapped: ShellState.toggleOtd()
            }
        }

        ListView { //swipeable pages of apps, like ipados
            id: pages
            anchors {
                top: widgets.bottom
                topMargin: 32
                bottom: dots.top
                bottomMargin: 8
                left: parent.left
                right: parent.right
                leftMargin: parent.width * 0.07
                rightMargin: parent.width * 0.07
            }
            readonly property int columns: ShellState.cfg.home.columns
            readonly property int rows: Math.max(1, Math.floor(height / 140))
            readonly property int perPage: columns * rows

            orientation: ListView.Horizontal
            snapMode: ListView.SnapOneItem
            highlightRangeMode: ListView.StrictlyEnforceRange
            highlightMoveDuration: 250
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            model: Math.ceil(ShellState.allApps.length / perPage)

            WheelHandler { //mouse wheel flips pages
                onWheel: event => event.angleDelta.y < 0 ? pages.incrementCurrentIndex() : pages.decrementCurrentIndex()
            }

            delegate: Grid {
                id: page
                required property int index
                width: pages.width
                height: pages.height
                columns: pages.columns

                Repeater {
                    model: ShellState.allApps.slice(page.index * pages.perPage, (page.index + 1) * pages.perPage)

                    delegate: Item {
                        required property var modelData
                        width: page.width / pages.columns
                        height: page.height / pages.rows

                        Column {
                            anchors.centerIn: parent
                            width: parent.width - 16
                            spacing: 8

                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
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
                                    source: Quickshell.iconPath(modelData.icon, "application-x-executable")
                                }
                                MouseArea {
                                    id: tap
                                    anchors.fill: parent
                                    onClicked: ShellState.launchApp(modelData)
                                }
                            }
                            Text {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: modelData.name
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

        Row { //page dots
            id: dots
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 160 //leaves room for search and the dock
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10
            height: 8

            Repeater {
                model: pages.count
                delegate: Rectangle {
                    required property int index
                    width: 8
                    height: 8
                    radius: 4
                    color: index === pages.currentIndex ? ShellState.theme.text : ShellState.theme.textMuted
                }
            }
        }

        Rectangle { //search pill above the dock
            anchors { bottom: parent.bottom; bottomMargin: 118; horizontalCenter: parent.horizontalCenter }
            width: 110
            height: 30
            radius: 15
            color: ShellState.theme.glass
            Text {
                anchors.centerIn: parent
                text: "Search"
                color: ShellState.theme.text
                font.pixelSize: 13
            }
            MouseArea {
                anchors.fill: parent
                onClicked: ShellState.launcher()
            }
        }
    }
}
