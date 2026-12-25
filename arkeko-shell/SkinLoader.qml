import QtQuick
import Quickshell
import Quickshell.Io //needed for FileView to check if user skin files exist

Scope { //holds the skin validation checks and dynamic loaders
    id: root //identifier for quickshell

    // only points to ~/.config/arkeko/skins/ when a custom user skin is active
    property string customFolder: ShellState.currentSkin !== "default"
        ? Quickshell.env("HOME") + "/.config/arkeko/skins/" + ShellState.currentSkin
        : ""

    // checks every required panel file ONLY when a user skin is selected
    FileView { id: checkHome; path: root.customFolder !== "" ? root.customFolder + "/Home.qml" : "" }
    FileView { id: checkLauncher; path: root.customFolder !== "" ? root.customFolder + "/Launcher.qml" : "" }
    FileView { id: checkOverview; path: root.customFolder !== "" ? root.customFolder + "/Overview.qml" : "" }
    FileView { id: checkDock; path: root.customFolder !== "" ? root.customFolder + "/Dock.qml" : "" }

    // each panel falls back to the default on its own when the user skin does not have it
    function panel(check: var, name: string): url {
        if (root.customFolder !== "" && check.loaded) return "file://" + root.customFolder + "/" + name
        return Qt.resolvedUrl("default/" + name) //stays inside the shell so panels share ShellState with Ipc
    }

    // optional skin.json check for user skins (used to load any "extra" QML files)
    FileView {
        id: checkSkinJson
        path: root.customFolder !== "" ? root.customFolder + "/skin.json" : ""
    }

    // parses optional "extra": ["TopBar.qml", ...] list from skin.json
    readonly property var extraFiles: {
        try {
            if (!checkSkinJson.loaded) return []
            let data = JSON.parse(checkSkinJson.text())
            return Array.isArray(data.extra) ? data.extra : []
        } catch (e) {
            return []
        }
    }

    // dynamic loaders for the 4 core panels
    Loader { source: root.panel(checkHome, "Home.qml") }
    Loader { source: root.panel(checkLauncher, "Launcher.qml") }
    Loader { source: root.panel(checkOverview, "Overview.qml") }
    Loader { source: root.panel(checkDock, "Dock.qml") }

    // dynamic loaders for any extra QML files listed in the user skin's skin.json
    Repeater {
        model: root.extraFiles
        delegate: Loader {
            required property string modelData
            source: "file://" + root.customFolder + "/" + modelData
        }
    }
}
