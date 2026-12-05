import QtQuick
import org.kde.plasma.private.mpris as Mpris
import org.kde.plasma.plasma5support as P5Support
import "muzik.js" as Muzik

// Gosterilecek calari secer. Plasma'nin hazir "currentPlayer" secimi, calarlar acilip kapaninca
// eski veya bos bir kayitta takili kalabiliyor; burada secim canli listeden yapilir.
Item {
    id: pick

    property var player: null
    // Calan herhangi bir sey (gosterilecek calar); muzik ise yalnizca muzik calarlar sayilir
    readonly property bool playing: !!player && player.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property bool music: oynatici || akis
    property bool oynatici: false          // medya oynatici olarak bildirilen muzik
    property bool akis: false              // ses akisindan secilen bir uygulama calıyor
    property string browserUrl: ""         // tarayicida calanin adresi (plasma-browser-integration)
    property var musicPlayer: null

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
            readonly property string title: source ? String(source.track) : ""
            onSourceChanged: pick.later()
            onStatusChanged: pick.later()
            onTitleChanged: pick.later()
        }
        onObjectAdded: pick.later()
        onObjectRemoved: pick.later()
    }

    Connections {
        target: Tema
        function onChanged() { pick.later(); }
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
        const live = found.filter(sounding);
        const browserLive = live.some(p => Muzik.tarayiciMi(info(p)));
        if (!browserLive && browserUrl !== "")
            browserUrl = "";
        found.forEach(p => Tema.gor(p.identity));
        const musical = live.find(p => {
            const mode = Tema.kip(String(p.identity));
            return mode === "hep" || (mode === "auto" && Muzik.muzikMu(info(p)));
        });
        musicPlayer = musical || null;
        oynatici = !!musical;
        // Sarki bilgisi icin once muzik calar secilir
        player = musical || (kept && sounding(kept) ? kept : live[0] || kept || found[0] || null);
        // Tarayici calarken adres sorulur: parca degisince hemen, sonra birkac saniyede bir
        if (browserLive) {
            const key = live.map(p => p.track).join("|");
            if (key !== asked) {
                asked = key;
                askUrl();
            }
            if (!lookup.running)
                lookup.start();
        } else {
            asked = "";
            lookup.stop();
        }
    }
    property string asked: ""
    function askUrl() {
        reader.connectSource("busctl --user get-property org.mpris.MediaPlayer2.plasma-browser-integration /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player Metadata 2>/dev/null # " + Date.now());
    }
    function info(p) {
        return { desk: p.desktopEntry, ident: p.identity, track: p.track, artist: p.artist, length: p.length,
                 url: Muzik.tarayiciMi({ desk: p.desktopEntry, ident: p.identity }) ? browserUrl : "" };
    }

    // Tarayicida calanin adresini sormak icin: yalnizca tarayici calarken, birkac saniyede bir
    Timer {
        id: lookup
        interval: 4000
        repeat: true
        onTriggered: pick.askUrl()
    }
    P5Support.DataSource {
        id: reader
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source);
            const m = /"xesam:url"\s+s\s+"([^"]*)"/.exec(String(data.stdout));
            const url = m ? m[1] : "";
            if (url !== pick.browserUrl) {
                pick.browserUrl = url;
                pick.later();
            }
        }
    }

    // Ayardan secilen uygulamalar: ses akisi (PipeWire/PulseAudio) duraklatilmamissa dans
    Timer {
        id: streams
        interval: 3000
        repeat: true
        running: Tema.secili.length > 0
        triggeredOnStart: true
        onTriggered: akisOku.connectSource("pactl list sink-inputs 2>/dev/null # " + Date.now())
    }
    P5Support.DataSource {
        id: akisOku
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source);
            pick.akis = Muzik.akislar(data.stdout).some(a => a.calan && Tema.seciliMi(a.ad));
        }
    }
    Connections {
        target: Tema
        function onChanged() { if (Tema.secili.length === 0) pick.akis = false; }
    }
}
