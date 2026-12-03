.pragma library

// "19:00 prova", "20 dk çamaşır", "yarın 10:00 diş", "25.12 18:00 hediye", "her gün 22:00 su"
// gibi yazıları zamana çevirir. Ağ ve komut kullanmaz.

var gunler = ["pazar", "pazartesi", "salı", "çarşamba", "perşembe", "cuma", "cumartesi"];
var aylar = ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim",
             "Kasım", "Aralık"];
var yardim = "Zamanı yaz: 19:00 prova · 20 dk çamaşır · yarın 10:00 diş";

// Harf uzunlugu degismeden Turkce kucuk harf
function kucuk(text) {
    return text.replace(/İ/g, "i").replace(/I/g, "ı").toLowerCase();
}
function iki(n) {
    return (n < 10 ? "0" : "") + n;
}
function gunBasi(t) {
    var d = new Date(t);
    d.setHours(0, 0, 0, 0);
    return d;
}
function gunFarki(from, to) {
    return Math.round((gunBasi(to) - gunBasi(from)) / 86400000);
}
function saatYap(day, hour, minute) {
    var d = new Date(day);
    d.setHours(hour, minute, 0, 0);
    return d.getTime();
}
function gunEkle(day, n) {
    var d = new Date(day);
    d.setDate(d.getDate() + n);
    return d;
}

// Tekrar kuralina gore bu gun uygun mu
function uygun(repeat, weekday, d) {
    if (repeat === "haftaici")
        return d.getDay() >= 1 && d.getDay() <= 5;
    if (repeat === "haftalik")
        return d.getDay() === weekday;
    return true;
}
// Tekrarlayan hatirlatmanin "after" anindan sonraki ilk zamani
function sonraki(repeat, at, after) {
    var base = new Date(at);
    var day = gunBasi(after);
    for (var i = 0; i < 16; i++) {
        var d = gunEkle(day, i);
        var t = saatYap(d, base.getHours(), base.getMinutes());
        if (t > after && uygun(repeat, base.getDay(), d))
            return t;
    }
    return 0;
}

function ayristir(input, now) {
    var rest = String(input).replace(/\s+/g, " ").trim();
    if (!rest)
        return { error: yardim };

    var repeat = "", offset = -1, hour = -1, minute = 0, weekday = -1, dayShift = -1, date = null;
    var son = "(?=\\s|$)";

    function al(pattern, fromEnd) {
        var re = new RegExp(fromEnd ? "(?:^|\\s)(?:" + pattern + ")$" : "^(?:" + pattern + ")" + son);
        var m = re.exec(kucuk(rest));
        if (!m)
            return null;
        rest = (fromEnd ? rest.slice(0, m.index) : rest.slice(m[0].length)).trim();
        return m;
    }
    // Basta veya sonda duran zaman sozlerinden birini okur
    function oku(fromEnd) {
        var m;
        if (!repeat) {
            if (al("her ?gün", fromEnd)) { repeat = "gunluk"; return true; }
            if (al("(?:her )?hafta ?içi(?: her gün)?", fromEnd)) { repeat = "haftaici"; return true; }
            m = al("her (pazartesi|pazar|salı|çarşamba|perşembe|cumartesi|cuma)(?: günü)?", fromEnd);
            if (m) { repeat = "haftalik"; weekday = gunler.indexOf(m[1]); return true; }
        }
        if (offset < 0) {
            // 20 dk, 2 saat, 1 sa 30 dk, 3 gün sonra
            m = al("(\\d{1,3}) ?(?:saat|sa)(?: ?(\\d{1,3}) ?(?:dakika|dak|dk))?(?: sonra)?", fromEnd);
            if (m) { offset = Number(m[1]) * 60 + Number(m[2] || 0); return true; }
            m = al("(\\d{1,4}) ?(?:dakika|dak|dk)(?: sonra)?", fromEnd);
            if (m) { offset = Number(m[1]); return true; }
            m = al("(\\d{1,3}) gün sonra", fromEnd);
            if (m) { dayShift = Number(m[1]); return true; }
        }
        if (dayShift < 0 && !date && weekday < 0) {
            if (al("bugün", fromEnd)) { dayShift = 0; return true; }
            if (al("yarın", fromEnd)) { dayShift = 1; return true; }
            m = al("(pazartesi|pazar|salı|çarşamba|perşembe|cumartesi|cuma)(?: günü)?", fromEnd);
            if (m) { weekday = gunler.indexOf(m[1]); return true; }
            m = al("(\\d{1,2}) (ocak|şubat|mart|nisan|mayıs|haziran|temmuz|ağustos|eylül|ekim|kasım|aralık)(?:'?[dt][ea])?", fromEnd);
            if (m) { date = { d: Number(m[1]), m: aylar.map(kucuk).indexOf(m[2]), y: 0 }; return true; }
        }
        if (hour < 0) {
            m = al("(?:saat )?([01]?\\d|2[0-3]):([0-5]\\d)(?:'?[dt][ea])?", fromEnd);
            if (m) { hour = Number(m[1]); minute = Number(m[2]); return true; }
            m = al("saat ([01]?\\d|2[0-3])(?:\\.([0-5]\\d))?(?:'?[dt][ea])?", fromEnd);
            if (m) { hour = Number(m[1]); minute = Number(m[2] || 0); return true; }
        }
        // 25.12 tarih, 19.30 saat sayilir
        var re = new RegExp(fromEnd ? "(?:^|\\s)(\\d{1,2})\\.(\\d{1,2})(?:\\.(\\d{4}))?(?:'?[dt][ea])?$"
                                    : "^(\\d{1,2})\\.(\\d{1,2})(?:\\.(\\d{4}))?(?:'?[dt][ea])?" + son);
        m = re.exec(kucuk(rest));
        if (m) {
            var a = Number(m[1]), b = Number(m[2]);
            if (!date && dayShift < 0 && weekday < 0 && a >= 1 && a <= 31 && b >= 1 && b <= 12) {
                date = { d: a, m: b - 1, y: Number(m[3] || 0) };
            } else if (hour < 0 && !m[3] && a < 24 && m[2].length === 2 && b < 60) {
                hour = a;
                minute = b;
            } else {
                return false;
            }
            rest = (fromEnd ? rest.slice(0, m.index) : rest.slice(m[0].length)).trim();
            return true;
        }
        return false;
    }

    while (oku(false)) {}
    // Sondaki zaman: "prova 19:00". Basta zaman bulunduysa metne dokunulmaz
    if (offset < 0 && hour < 0 && dayShift < 0 && !date && weekday < 0 && !repeat) {
        while (oku(true)) {}
    } else if (offset < 0 && hour < 0) {
        var m = al("(?:saat )?([01]?\\d|2[0-3]):([0-5]\\d)(?:'?[dt][ea])?", true);
        if (m) { hour = Number(m[1]); minute = Number(m[2]); }
    }
    var text = rest.replace(/^[-–:,]\s*/, "").slice(0, 120);

    var timed = offset >= 0 || hour >= 0 || dayShift >= 0 || date !== null || weekday >= 0 || repeat !== "";
    if (!timed)
        return { error: yardim };

    var at = 0;
    if (offset >= 0) {
        if (offset < 1 || offset > 60 * 24 * 60)
            return { error: "Süre 1 dakika ile 60 gün arasında olmalı" };
        at = now + offset * 60000;
        repeat = "";
    } else {
        var h = hour >= 0 ? hour : 9;
        if (repeat) {
            if (hour < 0)
                return { error: "Tekrar için saat de yaz: her gün 22:00 su" };
            var base = saatYap(gunBasi(now), h, minute);
            if (repeat === "haftalik") {
                var d = new Date(base);
                d.setDate(d.getDate() + (weekday - d.getDay() + 7) % 7);
                base = d.getTime();
            }
            at = sonraki(repeat, base, now);
        } else if (date) {
            var year = date.y || new Date(now).getFullYear();
            var day = new Date(year, date.m, date.d);
            if (day.getDate() !== date.d)
                return { error: "Böyle bir tarih yok" };
            at = saatYap(day, h, minute);
            if (at <= now && !date.y)
                at = saatYap(new Date(year + 1, date.m, date.d), h, minute);
        } else if (weekday >= 0) {
            var ahead = (weekday - new Date(now).getDay() + 7) % 7;
            at = saatYap(gunEkle(gunBasi(now), ahead), h, minute);
            if (at <= now)
                at = saatYap(gunEkle(gunBasi(now), ahead + 7), h, minute);
        } else if (dayShift >= 0) {
            at = saatYap(gunEkle(gunBasi(now), dayShift), h, minute);
        } else {
            at = saatYap(gunBasi(now), h, minute);
            if (at <= now)
                at = saatYap(gunEkle(gunBasi(now), 1), h, minute);
        }
        if (at <= now)
            return { error: "Bu saat geçti" };
    }
    if (!text)
        return { error: "Ne hatırlatayım? " + zaman(at, now) + " için bir şey yaz", at: at };
    return { at: at, repeat: repeat, text: text };
}

// "bugün 19:00", "yarın 10:00", "cuma 18:00", "25 Aralık 18:00"
function zaman(at, now) {
    var d = new Date(at);
    var saat = iki(d.getHours()) + ":" + iki(d.getMinutes());
    var fark = gunFarki(now, at);
    if (fark === 0)
        return "bugün " + saat;
    if (fark === 1)
        return "yarın " + saat;
    if (fark === -1)
        return "dün " + saat;
    if (fark > 1 && fark < 7)
        return gunler[d.getDay()] + " " + saat;
    var yil = d.getFullYear() !== new Date(now).getFullYear() ? " " + d.getFullYear() : "";
    return d.getDate() + " " + aylar[d.getMonth()] + yil + " " + saat;
}
function tekrarAdi(repeat, at) {
    if (repeat === "gunluk")
        return "her gün";
    if (repeat === "haftaici")
        return "hafta içi";
    if (repeat === "haftalik")
        return "her " + gunler[new Date(at).getDay()];
    return "";
}
