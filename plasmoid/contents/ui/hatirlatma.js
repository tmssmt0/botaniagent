.pragma library

// "19:00 prova", "20 dk çamaşır", "yarın 10:00 diş", "25.12 18:00 hediye", "her gün 22:00 su"
// gibi yazıları zamana çevirir. Ağ ve komut kullanmaz.

var gunler = ["pazar", "pazartesi", "salı", "çarşamba", "perşembe", "cuma", "cumartesi"];
var aylar = ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim",
             "Kasım", "Aralık"];
var yardim = "Zamanı yaz: 19:00 prova · 20 dk çamaşır · yarın 10:00 diş";

// Gorunen metinler icin dil (QML Dil.qml ayarlar); yazim her iki dilde de anlasilir
var ing = false;
function dilAyarla(kod) {
    ing = kod === "en";
}
var enGunler = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"];
var enAylar = ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"];
var enAdlar = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
var enGunAdi = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
// Ingilizce kaliplarda i harfi, Turkce kucuk harfleme yuzunden (I -> ı) iki sekilde de eslesir
function e(p) {
    return p.replace(/i/g, "[iı]");
}
var enGunRe = "sunday|monday|tuesday|wednesday|thursday|friday|saturday|sun|mon|tue|wed|thu|fri|sat";
var enAyRe = "january|february|march|april|may|june|july|august|september|october|november|december|jan|feb|mar|apr|jun|jul|aug|sept?|oct|nov|dec";
function enGunNo(ad) {
    ad = ad.replace(/ı/g, "i");
    for (var i = 0; i < 7; i++)
        if (enGunler[i].indexOf(ad.slice(0, 3)) === 0)
            return i;
    return -1;
}
function enAyNo(ad) {
    return enAylar.indexOf(ad.replace(/ı/g, "i").slice(0, 3));
}
function hata(tr, en) {
    return ing ? en : tr;
}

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
function aySonu(yil, ay) {
    return new Date(yil, ay + 1, 0).getDate();
}
// Aylik tekrar: gun (1-31) ayin son gununden buyukse ayin son gunune kayar
function sonrakiAy(gun, saat, dakika, after) {
    var d = new Date(after);
    for (var i = 0; i < 14; i++) {
        var y = d.getFullYear(), a = d.getMonth() + i;
        var t = new Date(y, a, Math.min(gun, aySonu(y, a)), saat, dakika, 0, 0).getTime();
        if (t > after)
            return t;
    }
    return 0;
}
function sonraki(repeat, at, after, gun) {
    var base = new Date(at);
    if (repeat === "aylik")
        return sonrakiAy(gun > 0 ? gun : base.getDate(), base.getHours(), base.getMinutes(), after);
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
        return { error: ing ? "Add a time: 7pm call mom · in 20 min laundry · tomorrow 10:00 dentist" : yardim };

    var monthDay = -1;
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
            if (al("her ?gün", fromEnd) || al(e("every ?day|daily"), fromEnd)) { repeat = "gunluk"; return true; }
            m = al("her ay(?:ın)?(?: (\\d{1,2})(?:'?[ıiuü](?:nde|nda)?|\\.)?(?: günü)?)?", fromEnd);
            if (m) { repeat = "aylik"; monthDay = m[1] ? Number(m[1]) : 0; return true; }
            m = al(e("(?:every month|monthly)(?: on)?(?: the)?(?: (\\d{1,2})(?:st|nd|rd|th)?)?"), fromEnd);
            if (m) { repeat = "aylik"; monthDay = m[1] ? Number(m[1]) : 0; return true; }
            if (al(e("(?:every )?weekdays?"), fromEnd)) { repeat = "haftaici"; return true; }
            m = al(e("every (" + enGunRe + ")"), fromEnd);
            if (m) { repeat = "haftalik"; weekday = enGunNo(m[1]); return true; }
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
            m = al(e("(?:in )?(\\d{1,3}) ?(?:hours?|hrs?|h)(?: ?(?:and )?(\\d{1,3}) ?(?:minutes?|mins?|m))?"), fromEnd);
            if (m) { offset = Number(m[1]) * 60 + Number(m[2] || 0); return true; }
            m = al(e("(?:in )?(\\d{1,4}) ?(?:minutes?|mins?|m)"), fromEnd);
            if (m) { offset = Number(m[1]); return true; }
            m = al(e("(?:in )?(\\d{1,3}) days?(?: from now)?"), fromEnd);
            if (m) { dayShift = Number(m[1]); return true; }
            m = al("(\\d{1,3}) gün sonra", fromEnd);
            if (m) { dayShift = Number(m[1]); return true; }
        }
        if (dayShift < 0 && !date && weekday < 0) {
            if (al("bugün", fromEnd)) { dayShift = 0; return true; }
            if (al("yarın", fromEnd)) { dayShift = 1; return true; }
            if (al("today", fromEnd)) { dayShift = 0; return true; }
            if (al("tomorrow", fromEnd)) { dayShift = 1; return true; }
            m = al(e("(?:on |next )?(" + enGunRe + ")"), fromEnd);
            if (m) { weekday = enGunNo(m[1]); return true; }
            m = al(e("(?:on )?(" + enAyRe + ") (\\d{1,2})(?:st|nd|rd|th)?"), fromEnd);
            if (m) { date = { d: Number(m[2]), m: enAyNo(m[1]), y: 0 }; return true; }
            m = al(e("(?:on )?(\\d{1,2})(?:st|nd|rd|th)? (?:of )?(" + enAyRe + ")"), fromEnd);
            if (m) { date = { d: Number(m[1]), m: enAyNo(m[2]), y: 0 }; return true; }
            m = al("(pazartesi|pazar|salı|çarşamba|perşembe|cumartesi|cuma)(?: günü)?", fromEnd);
            if (m) { weekday = gunler.indexOf(m[1]); return true; }
            m = al("(\\d{1,2}) (ocak|şubat|mart|nisan|mayıs|haziran|temmuz|ağustos|eylül|ekim|kasım|aralık)(?:'?[dt][ea])?", fromEnd);
            if (m) { date = { d: Number(m[1]), m: aylar.map(kucuk).indexOf(m[2]), y: 0 }; return true; }
        }
        if (hour < 0) {
            m = al(e("(?:at )?(1[0-2]|0?[1-9])(?::([0-5]\\d))? ?(am|pm)"), fromEnd);
            if (m) { hour = Number(m[1]) % 12 + (m[3] === "pm" ? 12 : 0); minute = Number(m[2] || 0); return true; }
            m = al("(?:saat |at )?([01]?\\d|2[0-3]):([0-5]\\d)(?:'?[dt][ea])?", fromEnd);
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
        var m = al("(?:saat |at )?([01]?\\d|2[0-3]):([0-5]\\d)(?:'?[dt][ea])?", true);
        if (m) { hour = Number(m[1]); minute = Number(m[2]); }
    }
    var text = rest.replace(/^[-–:,]\s*/, "").slice(0, 120);

    var timed = offset >= 0 || hour >= 0 || dayShift >= 0 || date !== null || weekday >= 0 || repeat !== "";
    if (!timed)
        return { error: ing ? "Add a time: 7pm call mom · in 20 min laundry · tomorrow 10:00 dentist" : yardim };

    var at = 0;
    if (offset >= 0) {
        if (offset < 1 || offset > 60 * 24 * 60)
            return { error: hata("Süre 1 dakika ile 60 gün arasında olmalı", "The delay must be between 1 minute and 60 days") };
        at = now + offset * 60000;
        repeat = "";
    } else {
        var h = hour >= 0 ? hour : 9;
        if (repeat) {
            if (hour < 0)
                return { error: hata("Tekrar için saat de yaz: her gün 22:00 su", "Add a time for repeats: every day 10pm water") };
            var base = saatYap(gunBasi(now), h, minute);
            if (repeat === "haftalik") {
                var d = new Date(base);
                d.setDate(d.getDate() + (weekday - d.getDay() + 7) % 7);
                base = d.getTime();
            }
            var gun = 0;
            if (repeat === "aylik") {
                gun = monthDay > 0 ? monthDay : new Date(now).getDate();
                if (gun > 31)
                    return { error: hata("Ayın günü 1 ile 31 arasında olmalı", "The day of the month must be between 1 and 31") };
            }
            at = sonraki(repeat, base, now, gun);
        } else if (date) {
            var year = date.y || new Date(now).getFullYear();
            var day = new Date(year, date.m, date.d);
            if (day.getDate() !== date.d)
                return { error: hata("Böyle bir tarih yok", "That date doesn't exist") };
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
            return { error: hata("Bu saat geçti", "That time has already passed") };
    }
    if (!text)
        return { error: ing ? "What should I remind you about? Add something for " + zaman(at, now) : "Ne hatırlatayım? " + zaman(at, now) + " için bir şey yaz", at: at };
    return { at: at, repeat: repeat, text: text, day: repeat === "aylik" ? gun : 0 };
}

// "bugün 19:00", "yarın 10:00", "cuma 18:00", "25 Aralık 18:00"
function zaman(at, now) {
    var d = new Date(at);
    var saat = iki(d.getHours()) + ":" + iki(d.getMinutes());
    var fark = gunFarki(now, at);
    if (ing) {
        if (fark === 0) return "today " + saat;
        if (fark === 1) return "tomorrow " + saat;
        if (fark === -1) return "yesterday " + saat;
        if (fark > 1 && fark < 7) return enGunAdi[d.getDay()] + " " + saat;
        var enYil = d.getFullYear() !== new Date(now).getFullYear() ? ", " + d.getFullYear() : "";
        return enAdlar[d.getMonth()] + " " + d.getDate() + enYil + " " + saat;
    }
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
function siraliGun(n) {
    var son = n % 100 >= 11 && n % 100 <= 13 ? "th" : ["th", "st", "nd", "rd"][n % 10 < 4 ? n % 10 : 0];
    return n + son;
}
function tekrarAdi(repeat, at, gun) {
    var ayGunu = gun > 0 ? gun : new Date(at).getDate();
    if (repeat === "aylik")
        return ing ? "every month on the " + siraliGun(ayGunu) : "her ayın " + ayGunu + ". günü";
    if (ing)
        return repeat === "gunluk" ? "every day" : repeat === "haftaici" ? "weekdays"
            : repeat === "haftalik" ? "every " + enGunAdi[new Date(at).getDay()] : "";
    if (repeat === "gunluk")
        return "her gün";
    if (repeat === "haftaici")
        return "hafta içi";
    if (repeat === "haftalik")
        return "her " + gunler[new Date(at).getDay()];
    return "";
}
