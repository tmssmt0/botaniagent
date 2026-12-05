.pragma library

// Calan sey muzik mi, yoksa video/podcast/konusma mi? Maskot yalnizca muzige dans etsin.
// Girdi: { desk, ident, track, artist, length (mikrosaniye), url (tarayicilarda, bilinmiyorsa "") }

var MUZIK_UYGULAMALARI = ["spotify", "elisa", "strawberry", "amarok", "rhythmbox", "clementine", "audacious", "deadbeef",
    "cantata", "mpd", "lollypop", "gnome-music", "qmmp", "juk", "tauon", "youtube-music", "ytmdesktop", "spotube",
    "feishin", "cider", "tidal", "deezer", "navidrome", "musikcube", "cmus", "quodlibet", "gmusicbrowser", "nuclear"];
var VIDEO_UYGULAMALARI = ["mpv", "celluloid", "smplayer", "haruna", "totem", "dragon", "parole", "kodi", "netflix",
    "plex", "jellyfin", "stremio", "freetube", "obs"];
var TARAYICILAR = ["brave", "firefox", "chrom", "vivaldi", "opera", "edge", "zen", "librewolf", "floorp", "waterfox",
    "falkon", "epiphany", "tor"];
var MUZIK_SITELERI = ["music.youtube.com", "open.spotify.com", "soundcloud.com", "bandcamp.com", "deezer.com",
    "tidal.com", "music.apple.com", "music.amazon.", "last.fm", "mixcloud.com", "audiomack.com", "jamendo.com",
    "pandora.com", "radioparadise.com", "somafm.com", "di.fm", "napster.com", "qobuz.com", "anghami.com", "fizy.com",
    "muud.com.tr", "radyo", "radio"];
var UZUN_SURE = 20 * 60 * 1000000;       // 20 dk uzeri: podcast, konferans, film
var KISA_SURE = 20 * 1000000;            // 20 sn alti: reklam, ses efekti

function icerir(liste, metin) {
    for (var i = 0; i < liste.length; i++)
        if (metin.indexOf(liste[i]) >= 0)
            return true;
    return false;
}
function alanAdi(url) {
    var m = /^[a-z][a-z0-9+.-]*:\/\/([^\/?#:]+)/i.exec(String(url || ""));
    return m ? m[1].toLowerCase() : "";
}
function tarayiciMi(p) {
    return icerir(TARAYICILAR, String(p.desk || "").toLowerCase() + " " + String(p.ident || "").toLowerCase());
}
function muzikMu(p) {
    var ad = (String(p.desk || "") + " " + String(p.ident || "")).toLowerCase();
    var sure = Number(p.length) || 0;
    var baslik = String(p.track || "").toLowerCase();
    if (baslik === "advertisement" || baslik === "reklam")
        return false;
    if (sure > UZUN_SURE)
        return false;
    if (sure > 0 && sure < KISA_SURE)
        return false;
    if (icerir(VIDEO_UYGULAMALARI, ad))
        return false;
    if (icerir(MUZIK_UYGULAMALARI, ad))
        return true;
    if (tarayiciMi(p)) {
        var alan = alanAdi(p.url);
        if (!alan)
            return false;               // adres henuz bilinmiyor: once emin ol
        return icerir(MUZIK_SITELERI, alan);
    }
    if (ad.indexOf("vlc") >= 0)
        return !/\.(mkv|mp4|avi|webm|mov|wmv|flv)\b/.test(baslik);
    return true;                        // taninmayan oynatici: eskisi gibi muzik sayilir
}

// `pactl list sink-inputs` ciktisi -> [{ ad, calan }] (her uygulama bir kez; calan: akislardan biri duraklatilmamis)
function akislar(metin) {
    const sonuc = [];
    const bloklar = String(metin).split(/Sink Input #\d+/).slice(1);
    for (const b of bloklar) {
        const m = /application\.name = "([^"]*)"/.exec(b);
        if (!m || !m[1])
            continue;
        const calan = !/Corked:\s*yes/.test(b);
        const var_ = sonuc.find(x => x.ad === m[1]);
        if (var_)
            var_.calan = var_.calan || calan;
        else
            sonuc.push({ ad: m[1], calan: calan });
    }
    return sonuc;
}
