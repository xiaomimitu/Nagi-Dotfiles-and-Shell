import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.services
import qs.widgets

Popup {
    id: root
    name: "launcher"
    cardWidth: 760
    cardHeight: 520

    readonly property var apps: {
        const q = search.text.toLowerCase();
        return DesktopEntries.applications.values
            .filter(a => !a.noDisplay && (a.name + " " + a.genericName + " " + a.keywords.join(" ")).toLowerCase().includes(q))
            .sort((a, b) => (b.name.toLowerCase().startsWith(q) - a.name.toLowerCase().startsWith(q)) || a.name.localeCompare(b.name));
    }
    // "12*(3+4)" shows the answer, ">command" runs it in the shell
    readonly property string answer: {
        const q = search.text.trim();
        if (!/^[\d\s.+\-*\/()%^]+$/.test(q) || !/\d\s*[+\-*\/%^]/.test(q)) return "";
        try {
            const v = Function("return (" + q.replace(/\^/g, "**") + ")")();
            return Number.isFinite(v) ? String(Math.round(v * 1e10) / 1e10) : "";
        } catch (e) { return ""; }
    }
    function launch(app) {
        if (search.text.startsWith(">")) {
            Quickshell.execDetached(["sh", "-c", search.text.slice(1)]);
            Ui.close();
            return;
        }
        if (answer !== "") {
            Quickshell.execDetached(["wl-copy", answer]);
            Ui.close();
            return;
        }
        if (!app) return;
        if (app.runInTerminal) Quickshell.execDetached(["kitty", "-e", ...app.command]);
        else app.execute();
        Ui.close();
    }
    onOpened: { search.text = ""; grid.currentIndex = 0; search.forceActiveFocus(); }

    Card {
        id: box
        width: parent.width; height: 42
        Icon { x: 16; anchors.verticalCenter: parent.verticalCenter; text: "\uf002"; color: Theme.accent }
        TextInput {
            id: search
            anchors { fill: parent; leftMargin: 44; rightMargin: 12 }
            verticalAlignment: TextInput.AlignVCenter
            color: Theme.foreground
            font { family: Theme.font; pixelSize: 15 }
            clip: true
            onTextChanged: grid.currentIndex = 0
            onAccepted: root.launch(root.apps[grid.currentIndex])
            Keys.onEscapePressed: Ui.close()
            Keys.onLeftPressed: grid.moveCurrentIndexLeft()
            Keys.onRightPressed: grid.moveCurrentIndexRight()
            Keys.onUpPressed: grid.moveCurrentIndexUp()
            Keys.onDownPressed: grid.moveCurrentIndexDown()
        }
    }
    Label {
        anchors.centerIn: grid
        z: 2
        visible: root.answer !== "" || search.text.startsWith(">")
        text: root.answer !== "" ? "= " + root.answer + "   (enter copies)" : "enter runs the command"
        font { pixelSize: 28; bold: true }
        color: Theme.accent
    }
    GridView {
        id: grid
        anchors { top: box.bottom; topMargin: 12; left: parent.left; right: parent.right; bottom: parent.bottom }
        clip: true
        cellWidth: width / 7
        cellHeight: 96
        model: root.apps
        highlightMoveDuration: 150
        highlight: Rectangle { radius: Math.min(Theme.radius, 20); color: Theme.alpha(Theme.accent, 0.28) }
        delegate: Item {
            id: cell
            required property var modelData
            required property int index
            width: grid.cellWidth; height: grid.cellHeight
            SequentialAnimation on scale {
                PropertyAction { value: 0 }
                PauseAnimation { duration: Math.min(cell.index, 34) * 12 }
                NumberAnimation { to: 1; duration: 260; easing.type: Easing.OutBack }
            }
            Column {
                anchors.centerIn: parent
                spacing: 6
                scale: hit.containsMouse ? 1.12 : 1
                Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
                IconImage { anchors.horizontalCenter: parent.horizontalCenter; implicitSize: 46
                            source: Quickshell.iconPath(cell.modelData.icon, "application-x-executable") }
                Label { width: cell.width - 8; horizontalAlignment: Text.AlignHCenter; text: cell.modelData.name; font.pixelSize: 11 }
            }
            MouseArea { id: hit; anchors.fill: parent; hoverEnabled: true; onEntered: grid.currentIndex = cell.index; onClicked: root.launch(cell.modelData) }
        }
    }
}
