//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
import QtQuick
import Quickshell
import qs.core
import qs.bar
import qs.overview
import qs.launcher
import qs.dock
import qs.hints
import qs.switcher
import qs.corners
import qs.shot
import qs.clipboard

ShellRoot {
    Variants {
        model: Quickshell.screens
        Scope {
            id: scope
            required property var modelData
            Wallpaper { screen: scope.modelData }
            Bar { screen: scope.modelData }
            Dock { screen: scope.modelData }
            Hints { screen: scope.modelData }
            Overview { screen: scope.modelData }
            Launcher { screen: scope.modelData }
            AppWindows { screen: scope.modelData }
            Switcher { screen: scope.modelData }
            ShotTool { screen: scope.modelData }
            ClipboardView { screen: scope.modelData }
            Corners { screen: scope.modelData }
        }
    }
}
