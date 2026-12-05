.pragma library

// Surum karsilastirma ve GitHub etiket (tag) cevabi ayristirma. Saf mantik, test edilebilir.

// "v1.2.3" -> [1, 2, 3]; gecersizse null
function parcala(metin) {
    var m = /^v?(\d+)(?:\.(\d+))?(?:\.(\d+))?$/.exec(String(metin || "").trim());
    return m ? [Number(m[1]), Number(m[2] || 0), Number(m[3] || 0)] : null;
}

// uzak surum yerelden buyukse true
function yeniMi(yerel, uzak) {
    var a = parcala(yerel), b = parcala(uzak);
    if (!a || !b)
        return false;
    for (var i = 0; i < 3; i++) {
        if (b[i] !== a[i])
            return b[i] > a[i];
    }
    return false;
}

// "https://github.com/sahip/depo(.git)(/...)" -> "sahip/depo"; degilse ""
function depoAdi(adres) {
    var m = /^https:\/\/github\.com\/([A-Za-z0-9_.-]+)\/([A-Za-z0-9_.-]+?)(?:\.git)?\/?$/.exec(String(adres || "").trim());
    return m ? m[1] + "/" + m[2] : "";
}

// GitHub "tags" cevabindan (dizi) en yuksek surum adi; yoksa ""
function enYeni(cevap) {
    var liste;
    try {
        liste = JSON.parse(cevap);
    } catch (e) {
        return "";
    }
    if (!Array.isArray(liste))
        return "";
    var en = "";
    for (var i = 0; i < liste.length; i++) {
        var ad = liste[i] && typeof liste[i].name === "string" ? liste[i].name : "";
        if (parcala(ad) && (en === "" || yeniMi(en, ad)))
            en = ad;
    }
    return en;
}
