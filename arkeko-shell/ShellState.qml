pragma Singleton //this is so everything can see the functions and variables from ShellState
import QtQuick
import Quickshell //needed for DesktopEntries and Quickshell.env
import Quickshell.Io //needed for FileView
import Quickshell.Hyprland //needed for Hyprland.dispatch and Hyprland.toplevels

QtObject { //main brain and function holder (zero visual ui here)
    id: root //identifier for Quickshell

    // menu open/close states
    readonly property bool homeOpen: Hyprland.focusedWorkspace?.name === "home" //true whenever you are on the home desktop
    readonly property bool fullscreen: Hyprland.focusedWorkspace?.hasFullscreen ?? false //a fullscreen app or game is in front
    readonly property bool hideForFullscreen: fullscreen && cfg.qol.autoHideOnFullscreen //skins hide their panels with this
    property string lastWorkspace: "1" //where to go back to when leaving home
    property bool launcherOpen: false
    property bool overviewOpen: false
    property double menuToggledAt: 0 //when a Super combo last opened or closed a menu

    // skin and command states
    property string currentSkin: cfg.skin //active skin name ("default" or a user folder in ~/.config/arkeko/skins/)
    property string searchQuery: "" //whatever the user is currently typing in the launcher
    property bool otdRunning: false //tracks if opentabletdriver is active
    property var minimizedStack: [] //addresses in the order they were minimized

    // live lists that skins can bind straight to a Repeater or ListView
    readonly property var allApps: DesktopEntries.applications.values.filter(app => !app.noDisplay) //all installed .desktop apps
    readonly property var openWindows: Hyprland.toplevels.values //every open window in hyprland

    // reads ~/.config/arkeko/settings.json if it exists (null values fall back to defaults)
    property FileView _settingsFile: FileView {
        path: Quickshell.env("HOME") + "/.config/arkeko/settings.json"
        watchChanges: true
        onFileChanged: reload()
    }

    readonly property var rawSettings: {
        try {
            return _settingsFile.loaded ? JSON.parse(_settingsFile.text()) : {}
        } catch (e) {
            return {} //ignores syntax errors while editing settings.json
        }
    }

    // merged settings object where every null automatically falls back to your default
    readonly property var cfg: ({
        skin: rawSettings.skin ?? "default",
        home: {
            enabled: rawSettings.home?.enabled ?? true,
            columns: rawSettings.home?.columns ?? 6,
            showClock: rawSettings.home?.showClock ?? true,
            showSpotify: rawSettings.home?.showSpotify ?? true,
            showTabletWidget: rawSettings.home?.showTabletWidget ?? true
        },
        launcher: {
            enabled: rawSettings.launcher?.enabled ?? true,
            width: rawSettings.launcher?.width ?? 540,
            height: rawSettings.launcher?.height ?? 380,
            maxResults: rawSettings.launcher?.maxResults ?? 20
        },
        overview: {
            enabled: rawSettings.overview?.enabled ?? true,
            side: rawSettings.overview?.side ?? "left",
            width: rawSettings.overview?.width ?? 270,
            cardHeight: rawSettings.overview?.cardHeight ?? 140
        },
        dock: {
            enabled: rawSettings.dock?.enabled ?? true,
            pinnedApps: rawSettings.dock?.pinnedApps ?? ["kitty", "firefox", "dolphin", "spotify", "osu-lazer"],
            iconSize: rawSettings.dock?.iconSize ?? 26,
            onlyShowWhenMinimized: rawSettings.dock?.onlyShowWhenMinimized ?? false
        },
        qol: {
            autoHideOnFullscreen: rawSettings.qol?.autoHideOnFullscreen ?? true,
            smartUnhide: rawSettings.qol?.smartUnhide ?? true,
            otdAutoStart: rawSettings.qol?.otdAutoStart ?? false
        }
    })

    // reads skin.json ONLY when a user skin (not "default") is active
    property FileView _skinJsonFile: FileView {
        path: root.currentSkin !== "default"
            ? Quickshell.env("HOME") + "/.config/arkeko/skins/" + root.currentSkin + "/skin.json"
            : ""
        watchChanges: true
        onFileChanged: reload()
    }

    // the default skin's colors, shipped with the shell
    property FileView _defaultSkinFile: FileView {
        path: Quickshell.shellPath("default/skin.json")
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
    }

    function readJson(file: var): var {
        try {
            return JSON.parse(file.text())
        } catch (e) {
            return {} //missing file or a typo while editing
        }
    }

    // default skin first, then whatever the active skin changes
    readonly property var theme: Object.assign({},
        root.readJson(_defaultSkinFile),
        root.currentSkin !== "default" && _skinJsonFile.loaded ? root.readJson(_skinJsonFile) : {})

    // filtered results for the launcher (handles /skin commands or normal app search)
    readonly property var launcherResults: {
        let q = root.searchQuery.trim()
        if (q.startsWith("/skin")) {
            return ["default", "liquid-glass", "minimal"] //quick skin options when typing /skin
        }
        if (q === "") return root.allApps //shows all apps if search bar is empty
        let lower = q.toLowerCase()
        return root.allApps.filter(app => app.name.toLowerCase().includes(lower))
    }

    // --- MENU TOGGLES (called by Ipc.qml) ---

    function home(): void { //switches between your desktop and an empty "home" workspace, so no window is moved
        if (root.hideForFullscreen) return //an accidental Super tap will not pull you out of a game
        //letting go of Super after a combo also fires the Super tap, so ignore that one
        if (Date.now() - root.menuToggledAt < 500) return
        root.closeAll()
        if (root.homeOpen) {
            root.leaveHome()
            return
        }
        let ws = Hyprland.focusedWorkspace
        if (ws) root.lastWorkspace = ws.id > 0 ? String(ws.id) : "name:" + ws.name
        Hyprland.dispatch("hl.dsp.focus({ workspace = 'name:home' })")
    }

    function leaveHome(): void {
        if (root.homeOpen) Hyprland.dispatch("hl.dsp.focus({ workspace = '" + root.lastWorkspace + "' })")
    }

    function launcher(): void {
        root.menuToggledAt = Date.now()
        root.launcherOpen = !root.launcherOpen
        if (root.launcherOpen) {
            root.searchQuery = "" //clears old search text every time launcher opens
            root.overviewOpen = false
        }
    }

    function overview(): void {
        root.menuToggledAt = Date.now()
        root.overviewOpen = !root.overviewOpen
        if (root.overviewOpen) root.launcherOpen = false
    }

    function closeAll(): void { //closes the launcher and overview (home is a workspace, so it stays)
        root.launcherOpen = false
        root.overviewOpen = false
    }

    // --- WINDOW ACTIONS ---

    function hide(): void { //minimizes the focused window into the bottom dock
        let win = Hyprland.activeToplevel
        if (win) root.minimizedStack = root.minimizedStack.filter(a => a !== win.address).concat(win.address)
        Hyprland.dispatch("hl.dsp.window.move({ workspace = 'special:minimized', follow = false })")
    }

    function unhide(): void { //smart unhide: restores focused minimized window if inside special:minimized, otherwise restores last minimized window
        let active = Hyprland.activeToplevel
        if (active && active.workspace && active.workspace.name === "special:minimized") {
            root.restoreWindow(active.address) //moves focused window back to your normal desktop
            Hyprland.dispatch("hl.dsp.workspace.toggle_special('minimized')") //closes the special:minimized overlay
            return
        }

        let minimized = root.openWindows.filter(w => w.workspace && w.workspace.name === "special:minimized")
        if (minimized.length > 0) {
            let order = root.minimizedStack
            minimized.sort((a, b) => order.indexOf(a.address) - order.indexOf(b.address))
            let lastWin = minimized[minimized.length - 1] //grabs the most recently minimized window
            root.restoreWindow(lastWin.address)
        }
    }

    function minimize(): void { //shows all minimized windows at once in the special:minimized overlay
        Hyprland.dispatch("hl.dsp.workspace.toggle_special('minimized')")
    }

    function restoreWindow(address: string): void { //pulls a single minimized window from the dock back to current desktop
        Hyprland.dispatch("hl.dsp.window.move({ workspace = '" + (root.homeOpen ? root.lastWorkspace : "+0") + "', window = 'address:0x" + address + "' })")
        Hyprland.dispatch("hl.dsp.focus({ window = 'address:0x" + address + "' })")
        root.closeAll()
    }

    function focusWindow(address: string): void { //jumps straight to a window from stage manager
        Hyprland.dispatch("hl.dsp.focus({ window = 'address:0x" + address + "' })")
        root.closeAll()
    }


    // --- LAUNCHER & SLASH COMMANDS ---

    function submitSearch(): void { //runs when pressing Enter in the launcher
        let q = root.searchQuery.trim()
        if (q.startsWith("/skin ")) {
            let name = q.replace("/skin ", "").replace(/"/g, "").trim() //strips /skin and quotes
            if (name !== "") root.setSkin(name)
            root.closeAll()
            return
        }
        if (q === "/otd") {
            root.toggleOtd()
            root.closeAll()
            return
        }
        if (root.launcherResults.length > 0 && !q.startsWith("/")) {
            root.launchApp(root.launcherResults[0]) //launches top matching app
        }
    }

    function launchApp(app: var): void { //launches an app entry and closes menus
        root.leaveHome() //apps open on your normal desktop, not on home
        if (app && app.execute) app.execute()
        root.closeAll()
    }

    // --- SKINS & QOL ---

    function setSkin(name: string): void { //returns nothing but requires name
        root.currentSkin = name //swaps active skin live
    }

    function skinAction(): void { //quick toggle between default and custom skin (SUPER + G)
        root.currentSkin = (root.currentSkin === "default") ? "liquid-glass" : "default"
    }

    function toggleOtd(): void { //starts or stops opentabletdriver daemon
        root.otdRunning = !root.otdRunning
        let action = root.otdRunning ? "start" : "stop"
        Hyprland.dispatch("hl.dsp.exec_cmd('systemctl --user " + action + " opentabletdriver')")
    }
}
