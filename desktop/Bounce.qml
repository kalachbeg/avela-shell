import QtQuick
// A light spring, only for small things: switches, pressed buttons, chosen dots.
NumberAnimation { duration: Theme.settle; easing { type: Easing.OutBack; overshoot: 1.1 } }
