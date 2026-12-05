pragma Singleton
import QtQuick
import "sozler.js" as Tr
import "sozler_en.js" as En
import "dil_en.js" as Ceviri
import "hatirlatma.js" as Zaman
import "turler.js" as TurTr
import "turler_en.js" as TurEn

// Dil: arayuz metinleri (t) ve maskotun sozleri (sozler)
QtObject {
    id: dilim
    readonly property string dil: Tema.dil
    readonly property var diller: [{ kod: "tr", ad: "Türkçe" }, { kod: "en", ad: "English" }]

    // Ingilizce sozler eksik olan listelerde Turkceye duser
    readonly property var birlesik: {
        const hepsi = {};
        for (const k in Tr)
            hepsi[k] = Tr[k];
        for (const k in En)
            hepsi[k] = En[k];
        return hepsi;
    }
    readonly property var sozler: dil === "en" ? birlesik : Tr

    // Sablon: {ad} deger, {ad|tekil|cogul} cogul eki (Ingilizce icin); Turkcede sadece {ad} kullanilir
    function f(sablon, v) {
        return t(sablon).replace(/\{(\w+)(?:\|([^|}]*)\|([^}]*))?\}/g, (m, ad, bir, cok) =>
            bir === undefined ? String(v[ad]) : (Number(v[ad]) === 1 ? bir : cok));
    }
    // Cicek turu: Ingilizcede ad, anlam ve sozler turler_en.js'ten
    function turOf(tur) {
        if (dil !== "en" || !tur || !TurEn.liste[tur.id])
            return tur;
        const e = TurEn.liste[tur.id];
        return { id: tur.id, aile: tur.aile, ad: e.ad, anlam: e.anlam, sozler: e.sozler };
    }
    readonly property var bag: dil === "en" ? TurEn.bag : TurTr.bag
    readonly property var acilis: dil === "en" ? TurEn.acilis : TurTr.acilis

    // Hatirlatma yazisi ve zamani; modul degiskeni her cagrida dile gore ayarlanir
    function zaman(at, now) {
        Zaman.dilAyarla(dil);
        return Zaman.zaman(at, now);
    }
    function tekrarAdi(tekrar, at, gun) {
        Zaman.dilAyarla(dil);
        return Zaman.tekrarAdi(tekrar, at, gun || 0);
    }
    function ayristir(yazi, simdi) {
        Zaman.dilAyarla(dil);
        return Zaman.ayristir(yazi, simdi);
    }

    // "Metin#baglam": ayni Turkce metin farkli yerde farkli Ingilizce istiyorsa; baglam gorunmez
    function t(metin) {
        const temiz = metin.replace(/#.*$/, "");
        if (dil !== "en")
            return temiz;
        const c = Ceviri.ceviri[metin];
        return c === undefined ? temiz : c;
    }
}
