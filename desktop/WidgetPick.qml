import QtQuick
import QtQuick.Dialogs
import "I18n.js" as T
// Loaded only when a picture is chosen.
FileDialog { signal picked(url file); title: T.tr("Choose a picture"); nameFilters: [T.tr("Pictures") + " (*.png *.jpg *.jpeg *.webp *.jxl *.avif)"]; onAccepted: picked(selectedFile) }
