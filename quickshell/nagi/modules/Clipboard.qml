import Quickshell
import Quickshell.Io
import QtQuick
import qs.services
import qs.widgets

Popup {
    id: root
    name: "clipboard"
    cardWidth: 460
    cardHeight: 520
    property var entries: []
    readonly property var shown: entries.filter(e => e.text.toLowerCase().includes(search.text.toLowerCase()))
    onOpened: { search.text = ""; load.running = true; search.forceActiveFocus(); }

    function paste(e) {
        if (!e) return;
        Quickshell.execDetached([Theme.bin + "nagi-clip", "copy", e.id]);
        Ui.close();
    }
    Process {
        id: load
        command: [Theme.bin + "nagi-clip", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.entries = text.split("\n").filter(l => l).map(l => {
                    const p = l.split("\t");
                    return { id: p[0], image: p[1], text: p.slice(2).join(" ") };
                });
                view.currentIndex = 0;
            }
        }
    }

    Row {
        id: head
        width: parent.width
        spacing: 8
        Card {
            width: parent.width - 108; height: 38
            TextInput {
                id: search
                anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                verticalAlignment: TextInput.AlignVCenter
                color: Theme.foreground
                font { family: Theme.font; pixelSize: 14 }
                clip: true
                onAccepted: root.paste(root.shown[view.currentIndex])
                Keys.onEscapePressed: Ui.close()
                Keys.onUpPressed: view.decrementCurrentIndex()
                Keys.onDownPressed: view.incrementCurrentIndex()
            }
        }
        TextButton { width: 100; text: "Clear all"
                     onClicked: { Quickshell.execDetached([Theme.bin + "nagi-clip", "wipe"]); root.entries = []; } }
    }
    ListView {
        id: view
        anchors { top: head.bottom; topMargin: 10; bottom: parent.bottom; left: parent.left; right: parent.right }
        clip: true
        spacing: 6
        model: root.shown
        highlightMoveDuration: 120
        delegate: Card {
            id: row
            required property var modelData
            required property int index
            width: view.width
            height: modelData.image ? 96 : 48
            radius: Math.min(Theme.radius, 16)
            color: ListView.isCurrentItem ? Theme.alpha(Theme.accent, 0.3) : Theme.card
            Image { visible: !!row.modelData.image; x: 10; y: 8; width: 140; height: 80; fillMode: Image.PreserveAspectFit
                    source: row.modelData.image ? "file://" + row.modelData.image : "" }
            Label { anchors { fill: parent; leftMargin: row.modelData.image ? 160 : 14; rightMargin: 14 }
                    verticalAlignment: Text.AlignVCenter; text: row.modelData.text }
            MouseArea { anchors.fill: parent; hoverEnabled: true; onEntered: view.currentIndex = row.index; onClicked: root.paste(row.modelData) }
        }
    }
}
