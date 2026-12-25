import QtQuick //needed so qml registers this file as a valid component type
import Quickshell.Io //needed for IpcHandler

IpcHandler {
    target: "arkeko" //just the apps
    //these are triggered by the keybinds in hyprland.lua through ipc calls
    function home(): void { ShellState.home() }
    function hide(): void { ShellState.hide() }
    function unhide(): void { ShellState.unhide() }
    function minimizedwindow(): void { ShellState.minimize() }
    function launcher(): void { ShellState.launcher() }
    function skinAction(): void { ShellState.skinAction() }
    function overview(): void { ShellState.overview() }
    function setSkin(name: string): void { ShellState.setSkin(name) }
}
