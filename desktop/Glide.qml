import QtQuick
// How anything of ours moves: a quick start and a long soft end. "Animations" off: at once.
NumberAnimation { duration: Theme.settle; easing { type: Easing.BezierSpline; bezierCurve: Theme.glide } }
