pragma Singleton
import QtQuick

// Ortak gorunum ve ses ayarlari: renkler, saydamlik, kose, ses, bildirim
QtObject {
    id: tema

    readonly property var paletler: ({
        sicak: { ad: "Sıcak",  bronze: "#d3ae78", cream: "#e8dfc4", muted: "#a69e89", ink: "#1d1b16", panel: "#51462f" },
        gece:  { ad: "Gece",   bronze: "#7fa6d9", cream: "#e3ecf7", muted: "#8a9bb3", ink: "#12161f", panel: "#26324a" },
        orman: { ad: "Orman",  bronze: "#8fb573", cream: "#e4efd9", muted: "#9aab8c", ink: "#141b14", panel: "#2c3f2a" },
        gul:   { ad: "Gül",    bronze: "#e58fae", cream: "#f7e3ea", muted: "#b79aa6", ink: "#1f1519", panel: "#4a2a38" },
        cadi:  { ad: "Cadı",   bronze: "#f0913a", cream: "#f1e3cf", muted: "#b09a86", ink: "#17101c", panel: "#3b2347" },
        mono:  { ad: "Mono",   bronze: "#c9c9c9", cream: "#f2f2f2", muted: "#9a9a9a", ink: "#161616", panel: "#3a3a3a" }
    })
    readonly property var sira: ["sicak", "gece", "orman", "gul", "cadi", "mono"]

    // Kayitli ayarlar
    property string palet: "sicak"
    property int opaklik: 82      // kart saydamsizligi, %
    property int kose: 0          // kose yuvarlakligi, px
    property bool ses: true       // tum sesler
    property bool molaOneri: true    // mola basinda su / gerinme gibi kucuk oneriler
    property bool konusmaSesi: false // maskot konusurken kisa tik sesi
    property bool guncelleme: true     // GitHub'da yeni surum var mi diye bak
    property string guncelGorulen: ""  // haberi verilen en son surum
    property int seviye: 100      // ses seviyesi, %
    property bool bildirim: true  // sistem bildirimleri (hatirlatmalar haric)
    property string dil: "tr"      // tr | en
    property var muzik: ({})         // oynatici adi -> "auto" | "hep" | "hic" (maskot dans etsin mi)
    property var secili: []          // ses akisindan secilen uygulamalar: sesleri gelince hep dans
    property var sayac: ({ odak: 0, is: 0 })   // bitirilen odak turlari ve isler
    property var basarimlar: ({})              // kazanilan basarim -> zaman
    property var odakGunleri: ({})            // gun -> o gun biten odak turu (son 30 gun)
    property string seriGun: ""                // son odak gunu "YYYY-MM-DD"
    property int seri: 0                       // ust uste odak gunu
    readonly property var basarimListesi: [
        { id: "ilk-odak", ad: "İlk odak", ipucu: "Bir odak turu bitir." },
        { id: "odak-10", ad: "On tur", ipucu: "10 odak turu bitir." },
        { id: "odak-100", ad: "Yüz tur", ipucu: "100 odak turu bitir." },
        { id: "ilk-is", ad: "İlk iş", ipucu: "Bir işi bitir." },
        { id: "is-50", ad: "Elli iş", ipucu: "50 iş bitir." },
        { id: "seri-3", ad: "Üç gün", ipucu: "3 gün üst üste odaklan." },
        { id: "seri-7", ad: "Bir hafta", ipucu: "7 gün üst üste odaklan." },
        { id: "konami", ad: "Gizli kod", ipucu: "Bir tuş kombosu bul.", gizli: true }
    ]
    property string dogum: ""        // "GG.AA" (bos: yok); o gun maskot kutlar
    property var sanatcilar: []      // sevilen sanatcilar: calinca maskot ozel soz soyler
    property string ozelSes: ""      // kendi ses dosyan (bos: sistem sesleri)
    property var gorulen: []         // simdiye kadar gorulen oynaticilar (ayar listesi icin)
    property bool kalici: true    // hatirlatmalar acil (kapanmayan) bildirim olsun

    property bool mevsimTema: true   // Cadilar Bayrami doneminde (20 Ekim - 1 Kasim) kendiliginden cadi paleti
    readonly property bool cadiDonemi: {
        const d = new Date();
        return (d.getMonth() === 9 && d.getDate() >= 20) || (d.getMonth() === 10 && d.getDate() === 1);
    }
    readonly property string etkinPalet: mevsimTema && cadiDonemi ? "cadi" : palet
    readonly property var renk: paletler[etkinPalet] || paletler.sicak
    readonly property color bronze: renk.bronze
    readonly property color cream: renk.cream
    readonly property color muted: renk.muted
    readonly property color ink: renk.ink
    readonly property color panel: renk.panel
    readonly property color danger: "#d78f79"
    readonly property real kartOpaklik: opaklik / 100

    signal changed()

    function clamp(v, a, b, yedek) {
        const n = Number(v);
        return isNaN(n) ? yedek : Math.max(a, Math.min(b, Math.round(n)));
    }
    function yukle(json) {
        let d = {};
        try { d = JSON.parse(json || "{}") || {}; } catch (e) { d = {}; }
        palet = paletler[d.palet] ? d.palet : "sicak";
        mevsimTema = d.mevsimTema !== false;
        konusmaSesi = d.konusmaSesi === true;
        molaOneri = d.molaOneri !== false;
        guncelleme = d.guncelleme !== false;
        guncelGorulen = typeof d.guncelGorulen === "string" && d.guncelGorulen.length <= 20 ? d.guncelGorulen : "";
        // Kayit varsa ve dil yoksa eski kullanici: Turkce. Hic kayit yoksa sistem diline gore.
        dil = d.dil === "tr" || d.dil === "en" ? d.dil
            : (Object.keys(d).length === 0 && Qt.locale().name.indexOf("tr") !== 0 ? "en" : "tr");
        opaklik = clamp(d.opaklik, 40, 100, 82);
        kose = clamp(d.kose, 0, 24, 0);
        ses = d.ses !== false;
        seviye = clamp(d.seviye, 0, 100, 100);
        bildirim = d.bildirim !== false;
        kalici = d.kalici !== false;
        const temiz = {};
        if (d.muzik && typeof d.muzik === "object")
            for (const k of Object.keys(d.muzik).slice(0, 40))
                if (k.length <= 40 && (d.muzik[k] === "hep" || d.muzik[k] === "hic"))
                    temiz[k] = d.muzik[k];
        muzik = temiz;
        secili = Array.isArray(d.secili) ? d.secili.filter(x => typeof x === "string" && x && x.length <= 40).slice(0, 20) : [];
        const bsay = d.sayac && typeof d.sayac === "object" ? d.sayac : {};
        sayac = { odak: Math.max(0, Math.min(1e6, Math.floor(Number(bsay.odak) || 0))), is: Math.max(0, Math.min(1e6, Math.floor(Number(bsay.is) || 0))) };
        const bas = {};
        for (const b of basarimListesi)
            if (d.basarimlar && Number(d.basarimlar[b.id]) > 0)
                bas[b.id] = Number(d.basarimlar[b.id]);
        basarimlar = bas;
        const og = {};
        if (d.odakGunleri && typeof d.odakGunleri === "object")
            for (const k of Object.keys(d.odakGunleri).filter(x => /^\d{4}-\d{2}-\d{2}$/.test(x)).sort().slice(-30))
                og[k] = Math.max(0, Math.min(1000, Math.floor(Number(d.odakGunleri[k]) || 0)));
        odakGunleri = og;
        seriGun = typeof d.seriGun === "string" && /^\d{4}-\d{2}-\d{2}$/.test(d.seriGun) ? d.seriGun : "";
        seri = seriGun ? Math.max(1, Math.min(10000, Math.floor(Number(d.seri) || 1))) : 0;
        dogum = "";
        const dm = /^(\d{1,2})\.(\d{1,2})$/.exec(typeof d.dogum === "string" ? d.dogum.trim() : "");
        if (dm && Number(dm[1]) >= 1 && Number(dm[1]) <= 31 && Number(dm[2]) >= 1 && Number(dm[2]) <= 12)
            dogum = Number(dm[1]) + "." + Number(dm[2]);
        sanatcilar = Array.isArray(d.sanatcilar) ? d.sanatcilar.filter(x => typeof x === "string" && x.trim() && x.length <= 40).slice(0, 12) : [];
        ozelSes = typeof d.ozelSes === "string" && d.ozelSes.length <= 300 && /^\/[^\n\r]*\.(ogg|oga|wav|mp3|flac|opus)$/i.test(d.ozelSes) ? d.ozelSes : "";
        gorulen = Array.isArray(d.gorulen) ? d.gorulen.filter(x => typeof x === "string" && x && x.length <= 40).slice(-30) : [];
    }
    function kaydet() {
        return JSON.stringify({ palet: palet, mevsimTema: mevsimTema, konusmaSesi: konusmaSesi, molaOneri: molaOneri, guncelleme: guncelleme, guncelGorulen: guncelGorulen, opaklik: opaklik, kose: kose, ses: ses,
                                seviye: seviye, bildirim: bildirim, kalici: kalici, dil: dil, muzik: muzik, secili: secili, sanatcilar: sanatcilar, dogum: dogum, sayac: sayac, basarimlar: basarimlar, seriGun: seriGun, seri: seri, odakGunleri: odakGunleri, ozelSes: ozelSes, gorulen: gorulen });
    }
    function degistir(anahtar, deger) {
        tema[anahtar] = deger;
        yukle(kaydet());     // sinirlari uygula
        changed();
    }
    // Maskot hangi oynaticidan gelen sese dans etsin: "auto" akilli secim, "hep" her zaman, "hic" hicbir zaman
    function kip(ad) {
        if (muzik[ad])
            return muzik[ad];
        const k = String(ad).toLowerCase();
        for (const a in muzik)
            if (a.toLowerCase() === k)
                return muzik[a];
        return "auto";
    }
    function kipDegistir(ad) {
        const sira = ["auto", "hep", "hic"];
        const yeni = sira[(sira.indexOf(kip(ad)) + 1) % 3];
        const kopya = Object.assign({}, muzik);
        if (yeni === "auto")
            delete kopya[ad];
        else
            kopya[ad] = yeni;
        muzik = kopya;
        changed();
    }
    // Calarlar listesine yeni oynatici ekler
    function gunAnahtari(ms) {
        const d = new Date(ms);
        return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
    }
    // Bir odak turu ("odak") veya is ("is") bitti; yeni kazanilan basarimlarin listesini dondurur
    function ilerle(tur, simdi) {
        const s = Object.assign({}, sayac);
        s[tur] = (s[tur] || 0) + 1;
        sayac = s;
        if (tur === "odak") {
            const bugun = gunAnahtari(simdi);
            const og = Object.assign({}, odakGunleri);
            og[bugun] = (og[bugun] || 0) + 1;
            const son = {};
            for (const k of Object.keys(og).sort().slice(-30))
                son[k] = og[k];
            odakGunleri = son;
            if (seriGun !== bugun) {
                const dun = gunAnahtari(simdi - 86400000);
                seri = seriGun === dun ? seri + 1 : 1;
                seriGun = bugun;
            }
        }
        const sart = { "ilk-odak": s.odak >= 1, "odak-10": s.odak >= 10, "odak-100": s.odak >= 100,
                       "ilk-is": s.is >= 1, "is-50": s.is >= 50, "seri-3": seri >= 3, "seri-7": seri >= 7, "konami": tur === "konami" };
        const yeni = [], bas = Object.assign({}, basarimlar);
        for (const b of basarimListesi)
            if (sart[b.id] && !bas[b.id]) {
                bas[b.id] = simdi;
                yeni.push(b);
            }
        basarimlar = bas;
        changed();
        return yeni;
    }
    function dogumYaz(metin) {
        const d = JSON.parse(kaydet());
        d.dogum = String(metin || "");
        const eski = dogum;
        yukle(JSON.stringify(d));
        if (dogum !== eski)
            changed();
    }
    function dogumGunu(simdi) {      // bugun dogum gunu mu
        if (!dogum)
            return false;
        const p = dogum.split("."), t = new Date(simdi);
        return t.getDate() === Number(p[0]) && t.getMonth() + 1 === Number(p[1]);
    }
    function sanatciMi(ad) {         // calan sanatci listedekilerden birini iceriyor mu
        const k = String(ad || "").toLowerCase();
        return k !== "" && sanatcilar.some(a => k.indexOf(a.toLowerCase()) >= 0);
    }
    function sanatciEkle(ad) {
        const temiz = String(ad || "").replace(/\s+/g, " ").trim().slice(0, 40);
        if (!temiz || sanatcilar.some(a => a.toLowerCase() === temiz.toLowerCase()) || sanatcilar.length >= 12)
            return;
        sanatcilar = sanatcilar.concat([temiz]);
        changed();
    }
    function sanatciSil(ad) {
        sanatcilar = sanatcilar.filter(a => a !== ad);
        changed();
    }
    function guncelGoruldu(v) {
        guncelGorulen = String(v).slice(0, 20);
        changed();
    }
    function seciliMi(ad) {
        const k = String(ad).toLowerCase();
        return secili.some(a => a.toLowerCase() === k);
    }
    function seciliDegistir(ad) {
        const k = String(ad || "").trim().toLowerCase();
        if (!k)
            return;
        secili = seciliMi(k) ? secili.filter(a => a.toLowerCase() !== k) : secili.concat([String(ad).trim().slice(0, 40)]).slice(0, 20);
        changed();
    }
    function gor(ad) {
        const temiz = String(ad || "").trim();
        if (!temiz || temiz.length > 40 || gorulen.indexOf(temiz) >= 0)
            return;
        gorulen = gorulen.concat([temiz]).slice(-30);
        changed();
    }
    function ozelSesSec(yol) {
        const eski = ozelSes;
        const d = JSON.parse(kaydet());
        d.ozelSes = String(yol || "");
        yukle(JSON.stringify(d));
        if (ozelSes !== eski)
            changed();
    }
    // Calinacak dosya: ozel ses secildiyse o, degilse sistem sesi
    function sesYolu(ad) {
        return ozelSes || "/usr/share/sounds/ocean/stereo/" + ad + ".oga";
    }
    function sesKomutu(dosya) {
        return "pw-play --volume=" + (seviye / 100).toFixed(2) + " '" + String(dosya).replace(/'/g, "'\\''") + "'";
    }
}
