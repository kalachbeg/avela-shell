import QtQuick
// From 0 to 1 when something comes, back when it goes; going is quicker. "Appear on shown {}"
Behavior {
    id: it
    Glide { duration: it.targetValue > 0 ? Theme.come : Theme.go }
}
