pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool connected: false
    property string currentSsid: ""
    property var networks: [] // Array of { ssid: string, signal: int, active: bool }

    function refresh() {
        if (!wifiProc.running) {
            wifiProc.buffer = []
            wifiProc.running = true
        }
    }

    // Runs automatically on startup and every 5 seconds
    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: wifiProc
        // -t = terse (colon-separated), -f = fields
        command: ["nmcli", "-t", "-f", "ACTIVE,SSID,SIGNAL", "dev", "wifi", "list"]

        property var buffer: []

        stdout: SplitParser {
            onRead: data => {
                // Split from the first and last colon so SSIDs with colons don't break
                let firstColon = data.indexOf(":")
                let lastColon = data.lastIndexOf(":")
                if (firstColon === -1 || lastColon === firstColon) return

                let isActive = data.substring(0, firstColon) === "yes"
                let ssid = data.substring(firstColon + 1, lastColon).trim()
                let signal = parseInt(data.substring(lastColon + 1)) || 0

                // Skip hidden networks with empty SSIDs
                if (ssid === "") return

                wifiProc.buffer.push({
                    active: isActive,
                    ssid: ssid,
                    signal: signal
                })
            }
        }

        onExited: {
            let foundActive = false
            let activeName = ""
            let list = []

            for (let i = 0; i < wifiProc.buffer.length; i++) {
                let net = wifiProc.buffer[i]
                if (net.active) {
                    foundActive = true
                    activeName = net.ssid
                }
                list.push(net)
            }

            root.connected = foundActive
            root.currentSsid = activeName
            root.networks = list
        }
    }
}
