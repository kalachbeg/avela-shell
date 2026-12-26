import QtQuick
// How a colour changes, in the same rhythm.
ColorAnimation { duration: Theme.quick; easing { type: Easing.BezierSpline; bezierCurve: Theme.glide } }
