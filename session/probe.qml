import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import org.kde.taskmanager

// Loads what the shell is made of and ends. session/shell.sh reads from the messages what the window manager offers this program.
ShellRoot { Timer { running: true; interval: 100; onTriggered: Qt.quit() } }
