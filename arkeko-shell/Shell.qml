//@ pragma IconTheme Papirus-Dark
import QtQuick
import Quickshell

Scope { //main app holder that stays running in the background
    id: root //identifier for quickshell

    Ipc {} //turns on the ipc listener so keybinds can call ShellState
    SkinLoader {} //loads either the validated custom skin or default/
}
