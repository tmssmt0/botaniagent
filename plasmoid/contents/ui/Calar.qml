import QtQuick
import org.kde.plasma.private.mpris as Mpris

// Gosterilecek calari secer. Plasma'nin hazir "currentPlayer" secimi, calarlar acilip kapaninca
// eski veya bos bir kayitta takili kalabiliyor; burada secim canli listeden yapilir.
Item {
    id: pick

    property var player: null
    readonly property bool playing: !!player && player.playbackStatus === Mpris.PlaybackStatus.Playing

    Mpris.Mpris2Model { id: mpris }

    Instantiator {
        id: rows
        model: mpris
        delegate: QtObject {
            required property var model
            readonly property var source: model.container
            // Listenin basindaki "kendiliginden sec" satiri baska bir calarin kopyasidir
            readonly property bool copy: model.isMultiplexer === true
            readonly property int status: source ? source.playbackStatus : 0
            onSourceChanged: pick.later()
            onStatusChanged: pick.later()
        }
        onObjectAdded: pick.later()
        onObjectRemoved: pick.later()
    }

    function later() {
        Qt.callLater(pick.choose);
    }
    // Sira: calmaya devam eden secili calar, baska bir calan, son secili, listedeki ilk
    function choose() {
        const found = [];
        for (let i = 0; i < rows.count; i++) {
            const row = rows.objectAt(i);
            if (row && !row.copy && row.source)
                found.push(row.source);
        }
        const sounding = p => p.playbackStatus === Mpris.PlaybackStatus.Playing;
        const kept = player && found.includes(player) ? player : null;
        player = kept && sounding(kept) ? kept : found.find(sounding) || kept || found[0] || null;
    }
}
