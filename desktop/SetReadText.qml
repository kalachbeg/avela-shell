import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T

// The way to copying text from the screen, and what is missing for it.
SetCard {
    Component.onCompleted: ReadText.look()
    SetLine {
        icon: "document-scan"; text: T.tr("Copy text from the screen"); sub: T.tr("Draw a frame around the words and choose Extract Text, the small sign beside Copy. Then you can paste them.")
        SetPill { text: T.tr("Start"); Accessible.name: T.tr("Start") + ": " + T.tr("Copy text from the screen"); usable: ReadText.here; onHit: Quickshell.execDetached(ReadText.start) }
    }
    SetLine {
        visible: ReadText.asked && !ReadText.ready
        text: !ReadText.here ? T.tr("Spectacle or tesseract is missing") : !ReadText.knows ? T.tr("%1 cannot be read yet").replace("%1", ReadText.language) : T.tr("Only other languages are read now")
        sub: !ReadText.here ? T.tr("The packages spectacle and tesseract bring it.") : !ReadText.knows ? T.tr("Other languages work already. The package %1 adds yours.").replace("%1", "tesseract-data-" + ReadText.mine) : T.tr("Letters of your language would come out wrong.")
        SetPill { visible: ReadText.here && ReadText.knows; text: T.tr("Read %1 too").replace("%1", ReadText.language); onHit: ReadText.add() }
    }
}
