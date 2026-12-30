import Quickshell.Widgets
import QtQuick
import qs.services
import qs.widgets

Popup {
    id: root
    name: "themes"
    cardWidth: 720
    cardHeight: 190
    onOpened: {
        list.currentIndex = Math.max(0, Theme.list.findIndex(t => t.name === Theme.name));
        list.forceActiveFocus();
    }
    function pick(i) { list.currentIndex = i; Theme.apply(Theme.list[i].name); }

    ListView {
        id: list
        anchors.fill: parent
        orientation: ListView.Horizontal
        spacing: 12
        clip: true
        model: Theme.list
        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: width / 2 - 110
        preferredHighlightEnd: width / 2 + 110
        highlightMoveDuration: Theme.duration
        Keys.onEscapePressed: Ui.close()
        Keys.onLeftPressed: decrementCurrentIndex()
        Keys.onRightPressed: incrementCurrentIndex()
        Keys.onReturnPressed: { root.pick(currentIndex); Ui.close(); }
        delegate: Item {
            id: item
            required property var modelData
            required property int index
            readonly property bool current: ListView.isCurrentItem
            width: 220; height: list.height
            ClippingRectangle {
                anchors.centerIn: parent
                width: item.current ? 220 : 180
                height: item.current ? 130 : 102
                radius: Theme.radius
                color: Theme.surface
                border { color: item.current ? Theme.accent : "transparent"; width: 3 }
                Behavior on width { NumberAnimation { duration: Theme.duration; easing.type: Theme.easing } }
                Behavior on height { NumberAnimation { duration: Theme.duration; easing.type: Theme.easing } }
                Image { id: thumb; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true
                        sourceSize: Qt.size(440, 260)
                        source: "file://" + Theme.stateDir + "/thumbs/" + item.modelData.name + ".jpg" }
                Icon { anchors.centerIn: parent; text: "\uf03e"; visible: thumb.status !== Image.Ready }
            }
            Label { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
                    text: item.modelData.title; font.bold: item.current; color: item.current ? Theme.accent : Theme.muted }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.pick(item.index) }
        }
    }
}
