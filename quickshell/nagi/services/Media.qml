pragma Singleton
import Quickshell
import Quickshell.Services.Mpris
import QtQuick

Singleton {
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    function time(s) {
        const t = Math.max(0, Math.floor(s || 0));
        return Math.floor(t / 60) + ":" + String(t % 60).padStart(2, "0");
    }
}
