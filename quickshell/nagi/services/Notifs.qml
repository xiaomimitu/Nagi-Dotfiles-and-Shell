pragma Singleton
import Quickshell
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root
    property bool dnd: false
    property var popups: []
    readonly property var all: server.trackedNotifications.values

    function hidePopup(n) { popups = popups.filter(p => p && p !== n); }
    function clear() { popups = []; all.slice().forEach(n => n.dismiss()); }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: n => {
            n.tracked = true;
            n.closed.connect(() => root.hidePopup(n));
            if (!root.dnd && !n.lastGeneration && !Ui.locked)
                root.popups = [n, ...root.popups].slice(0, 4);
        }
    }
}
