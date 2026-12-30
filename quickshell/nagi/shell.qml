//@ pragma UseQApplication
//@ pragma IconTheme Papirus
import Quickshell
import QtQuick
import qs.modules
import qs.services

ShellRoot {
    Variants {
        model: Quickshell.screens
        Scope {
            id: perScreen
            required property var modelData
            Wallpaper { screen: perScreen.modelData }
            Bar { screen: perScreen.modelData }
        }
    }
    MediaPanel {}
    Launcher {}
    Overview {}
    CheatSheet {}
    ThemeSwitcher {}
    ControlCenter {}
    Clipboard {}
    NotificationCenter {}
    Popups {}
    Osd {}
    Lock {}
    Polkit {}
    Screenshot {}
    Logout {}
    Welcome {}
    Intro {}
}
