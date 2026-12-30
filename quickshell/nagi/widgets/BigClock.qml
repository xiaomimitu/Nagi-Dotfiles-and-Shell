import Quickshell
import QtQuick
import qs.services

// Huge hours, small minutes, date card underneath them.
Row {
    id: root
    property int size: 220
    spacing: size * 0.06
    SystemClock { id: clock; precision: SystemClock.Minutes }

    Text {
        text: Qt.formatDateTime(clock.date, Config.clock24 ? "HH" : "h ap").split(" ")[0]
        color: Theme.accent
        style: Text.Raised
        styleColor: Theme.alpha(Theme.background, 0.5)
        font { family: Theme.font; pixelSize: root.size; weight: Font.Black }
    }
    Column {
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.size * 0.04
        Text {
            text: Qt.formatDateTime(clock.date, "mm")
            color: Theme.accent
            font { family: Theme.font; pixelSize: root.size * 0.46; weight: Font.Bold }
        }
        Card {
            width: root.size * 0.52
            height: root.size * 0.34
            Column {
                anchors.centerIn: parent
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clock.date, "ddd").toUpperCase(); font { pixelSize: root.size * 0.11; bold: true } }
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clock.date, "d MMM").toUpperCase(); font.pixelSize: root.size * 0.07 }
            }
        }
    }
}
