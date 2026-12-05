import QtQuick
import "cicek.js" as Cicek
import "turler.js" as Turler

// Maskotun hafizasi: beraber gecen sure, buyuyen cicek, bahce ve soyleyecekleri.
// Cizim yapmaz; kaydetmeyi main.qml ustlenir (load / save / changed).
QtObject {
    id: life

    property int minutes: 0        // beraber gecen toplam dakika
    property int growth: 0         // saksidaki cicegin buyumesi (dakika)
    property int tint: 0           // saksidaki cicegin rengi
    property string garden: ""     // toplanan cicekler: her karakter bir renk
    property double born: 0        // ilk tanisma ani (ms)
    property double lastSeen: 0
    property double lastCare: 0
    property var news: []          // fare ustune gelince bir kez soylenecekler
    property int session: 0        // bu acilistan beri gecen dakika
    property var recent: []        // yakin zamanda soylenenler tekrarlanmaz
    property string name: ""       // maskotun adi (istege bagli)
    property string owner: ""      // kullanicinin adi (istege bagli); sozlerde {sahip}
    // Her cicegin hatirasi, garden ile ayni sirada: {t: toplandigi an, s: calan sarki, p: odak turu}
    property var memories: []
    property int focusRounds: 0    // saksidaki cicek buyurken biten odak turu
    property bool festiveAllowed: true
    property bool learn: true      // sohbetten kendiliginden soz ogrensin
    property var worn: []          // takili oduller
    property var seen: []          // acilmis oduller
    property string taskDay: ""    // bugun cicege destek olan is sayisi
    property int taskCount: 0
    property bool rareNext: false  // siradaki tohum nadir renkte
    property string rareDay: ""
    property var jobs: []          // saksidaki cicek buyurken ugrasilan ve biten isler (en yeni 3)
    property double lastMuse: 0    // kendiliginden son cicek sozu (kaydedilmez)
    // Son toplanan cicegin goruldugu an (0: henuz gorulmedi). Goruldukten sonra once "yeni", sonra "taze"
    property double seenAt: 0
    readonly property int newSpan: 15 * 60000
    readonly property int recentSpan: 120 * 60000
    // Fare ustunde soylenenlerin ne kadari cicek: yeni, taze, olagan
    readonly property var shares: ({ yeni: 0.5, taze: 0.25, olagan: 0.2 })
    // Kendiliginden konusma araligi
    readonly property var gaps: ({ yeni: 20 * 60000, taze: 40 * 60000, olagan: 90 * 60000 })
    // Her toplanan cicegin turu (garden sirasiyla)
    readonly property var species: speciesOf(garden, memories, born)

    // Cicek sayisi arttikca acilir; ayni yere (slot) tek odul takilir
    readonly property var rewards: [
        { id: "fiyonk", name: Dil.t("Fiyonk"), slot: "bas", need: 1 },
        { id: "gozluk", name: Dil.t("Gözlük"), slot: "yuz", need: 5 },
        { id: "atki", name: Dil.t("Atkı"), slot: "boyun", need: 12 },
        { id: "sapka", name: Dil.t("Şapka"), slot: "bas", need: 20 },
        { id: "tac", name: Dil.t("Taç"), slot: "bas", need: 30 },
        { id: "gunes", name: Dil.t("Güneş gözlüğü"), slot: "yuz", need: 45 },
        { id: "pelerin", name: Dil.t("Pelerin"), slot: "sirt", need: 60 },
        { id: "hale", name: Dil.t("Hale"), slot: "bas", need: 80 }
    ]
    // Basarimla acilan ozel oduller (cicek sayisina bagli degil)
    readonly property var specials: [
        { id: "bant", name: Dil.t("Odak bandı"), slot: "bas", ach: "ilk-odak" },
        { id: "kalem", name: Dil.t("Kulak kalemi"), slot: "yan", ach: "ilk-is" },
        { id: "yildiz", name: Dil.t("Yanak yıldızı"), slot: "yan2", ach: "seri-3" },
        { id: "madalya", name: Dil.t("Madalya"), slot: "boyun", ach: "odak-10" },
        { id: "papyon", name: Dil.t("Papyon"), slot: "boyun", ach: "is-50" },
        { id: "elmas", name: Dil.t("Elmas"), slot: "yan3", ach: "odak-100" },
        { id: "ates", name: Dil.t("Alev tacı"), slot: "bas", ach: "seri-7" },
        { id: "mario", name: Dil.t("Mario şapkası"), slot: "bas", ach: "konami" },
        { id: "link", name: Dil.t("Link şapkası"), slot: "bas", ach: "konami" }
    ]
    function itemOf(id) {
        return rewards.find(r => r.id === id) || specials.find(r => r.id === id) || null;
    }
    // Basarim kazanildi: ona bagli ozel odul acilir ve takilir; yeni odul varsa adini dondurur
    function grantAch(achId) {
        const names = [];
        for (const item of specials.filter(r => r.ach === achId && !seen.includes(r.id))) {
            seen = seen.concat([item.id]);
            wear(item.id);
            names.push(item.name);
        }
        return names.join(" + ");
    }
    // Son odulden sonra her toneEvery cicekte siradaki odule yeni bir renk acilir
    readonly property int toneEvery: 15
    readonly property var tones: [
        { name: "", color: "" }, { name: "mavi", color: "#6fa8dc" }, { name: "mor", color: "#a97fd0" },
        { name: "pembe", color: "#ee8fb0" }, { name: "altın", color: "#ffd21f" }, { name: "turkuaz", color: "#4ff0d8" }
    ]
    readonly property int lastNeed: rewards[rewards.length - 1].need
    readonly property int toneLimit: rewards.length * (tones.length - 1)
    readonly property int toneSteps: Math.max(0, Math.min(toneLimit, Math.floor((garden.length - lastNeed) / toneEvery)))
    property var tone: ({})        // odulun secili rengi: {odul: renk sirasi}
    property int toneSeen: 0       // haber verilen renk sayisi
    readonly property string headItem: {
        const item = rewards.concat(specials).find(r => r.slot === "bas" && worn.includes(r.id));
        return item ? item.id : "";
    }
    property string song: ""       // su an calan sarki (kaydedilmez)
    property var custom: []        // kullanicinin kendi sozleri (kaydedilmez)

    signal changed()

    readonly property int colorCount: 6
    readonly property int rareCount: 2     // 6 altin, 7 turkuaz
    // Ilk cicek cabuk acar, sonrakiler 6 saatte (gunde yaklasik bir cicek)
    readonly property int goal: garden.length === 0 ? 120 : 360
    // Biriken her bedSize cicek bir agac olur; bed henuz agac olmayanlar
    readonly property int bedSize: 9
    readonly property int trees: Math.floor(garden.length / bedSize)
    readonly property string bed: garden.slice(trees * bedSize)

    // Agac sayisi arttikca arada ugramaya baslayanlar
    readonly property var visitors: [
        { id: "kus", name: Dil.t("Kuş"), trees: 1 }, { id: "salyangoz", name: Dil.t("Salyangoz"), trees: 2 },
        { id: "kedi", name: Dil.t("Kedi"), trees: 3 }
    ]
    readonly property var guests: visitors.filter(v => trees >= v.trees).map(v => v.id)

    // Saksidaki cicek nasil buyudu: n sayilan dakika; m muzikle, f odakta, g gece (22-06) gecenler
    property var mix: ({ n: 0, m: 0, f: 0, g: 0 })
    readonly property var kinds: ["nota", "odak", "gece"]
    readonly property string kind: kindOf(mix)
    // Payi esigini en cok asan tur; hicbiri asmiyorsa sade cicek
    function kindOf(grown) {
        if (grown.n < 60)
            return "";
        const scores = [["nota", grown.m / grown.n / 0.4], ["odak", grown.f / grown.n / 0.15],
                        ["gece", grown.g / grown.n / 0.4]];
        scores.sort((a, b) => b[1] - a[1]);
        return scores[0][1] >= 1 ? scores[0][0] : "";
    }
    readonly property bool ripe: growth >= goal
    // 0 tohum, 1 filiz, 2 fidan, 3 tomurcuk, 4 acmis
    readonly property int stage: {
        const part = growth / goal;
        return part < 0.1 ? 0 : part < 0.3 ? 1 : part < 0.55 ? 2 : part < 0.8 ? 3 : 4;
    }
    readonly property int flowers: garden.length

    function whole(value, fallback) {
        return Number.isFinite(value) && value >= 0 ? Math.floor(value) : fallback;
    }
    function jobList(list) {
        return (Array.isArray(list) ? list : []).filter(j => typeof j === "string" && j !== "")
            .map(j => j.slice(0, 60)).slice(-3);
    }
    function load(text, now) {
        let data = {};
        try {
            data = JSON.parse(text) || {};
        } catch (e) {
            if (text)
                console.warn("maskot: kayit okunamadi, yeni baslaniyor");
        }
        minutes = whole(data.minutes, 0);
        garden = typeof data.garden === "string" ? data.garden.replace(/[^0-7]/g, "") : "";
        growth = whole(data.growth, 0);
        tint = whole(data.tint, Math.floor(Math.random() * colorCount)) % (colorCount + rareCount);
        born = whole(data.born, 0);
        lastSeen = whole(data.lastSeen, 0);
        lastCare = whole(data.lastCare, 0);
        news = Array.isArray(data.news) ? data.news.filter(n => typeof n === "string").slice(-4) : [];
        session = 0;
        name = typeof data.name === "string" ? data.name.slice(0, 20) : "";
        owner = typeof data.owner === "string" ? data.owner.slice(0, 20) : "";
        focusRounds = whole(data.focusRounds, 0);
        festiveAllowed = data.festive !== false;
        learn = data.learn !== false;
        const known = list => (Array.isArray(list) ? list : []).filter(id => itemOf(id) !== null);
        seen = known(data.seen);
        worn = known(data.worn).filter(id => seen.includes(id));
        taskDay = typeof data.taskDay === "string" ? data.taskDay : "";
        taskCount = whole(data.taskCount, 0);
        rareNext = data.rareNext === true;
        rareDay = typeof data.rareDay === "string" ? data.rareDay : "";
        jobs = jobList(data.jobs);
        lastMuse = now;
        const kept = (Array.isArray(data.memories) ? data.memories : []).slice(-garden.length).map(m =>
            m && Number.isFinite(m.t) ? { t: m.t, s: typeof m.s === "string" ? m.s : "", p: whole(m.p, 0),
                                          k: kinds.includes(m.k) ? m.k : "", j: jobList(m.j),
                                          u: typeof m.u === "string" && Turler.bul(m.u) ? m.u : "" } : null);
        // Hatirasi kaydedilmemis eski cicekler basta bos kalir
        memories = garden.length === 0 ? [] : new Array(garden.length - kept.length).fill(null).concat(kept);
        // Turu yazilmamis eski ciceklere tur verilir ve saklanir
        const types = speciesOf(garden, memories, born);
        memories = memories.map((m, i) => m && !m.u ? Object.assign({}, m, { u: types[i].id }) : m);
        const newest = memories.length ? memories[memories.length - 1] : null;
        // Bu bilgi tutulmadan once toplanan cicek gorulmus sayilir
        seenAt = data.seenAt !== undefined ? whole(data.seenAt, 0) : newest ? newest.t : 0;
        const grown = data.mix || {}, total = whole(grown.n, 0);
        const part = v => Math.min(total, whole(v, 0));
        mix = { n: total, m: part(grown.m), f: part(grown.f), g: part(grown.g) };
        const chosen = {};
        for (const item of rewards) {
            const index = whole(data.tone ? data.tone[item.id] : 0, 0);
            if (index > 0 && index < toneCount(item.id))
                chosen[item.id] = index;
        }
        tone = chosen;
        toneSeen = Math.min(whole(data.toneSeen, 0), toneLimit);
        if (born === 0) {
            born = now;
            tell(Dil.sozler.tanisma);
        } else if (lastSeen > 0 && dayGap(lastSeen, now) >= 2) {
            tell(fill(pick(Dil.sozler.donus), now, { yokluk: dayGap(lastSeen, now) }));
        }
        lastSeen = now;
        unlock();
        changed();
    }
    function save() {
        return JSON.stringify({ minutes: minutes, growth: growth, tint: tint, garden: garden, born: born,
                                lastSeen: lastSeen, lastCare: lastCare, news: news, name: name, owner: owner,
                                focusRounds: focusRounds, festive: festiveAllowed, memories: memories,
                                learn: learn, worn: worn, seen: seen, taskDay: taskDay, taskCount: taskCount,
                                rareNext: rareNext, rareDay: rareDay, mix: mix, tone: tone,
                                toneSeen: toneSeen, jobs: jobs, seenAt: seenAt });
    }

    // Yedekte daha cok beraber gecen zaman varsa (kart silinip eklenmis, ayar dosyasi bozulmus
    // veya eskisi geri yuklenmis) yedek yuklenir
    function restore(text, now) {
        let data = null;
        try {
            data = JSON.parse(text);
        } catch (e) {
            return false;
        }
        if (!data || !(data.minutes > minutes) || typeof data.garden !== "string")
            return false;
        load(text, now);
        tell(Dil.sozler.yedek);
        return true;
    }

    // Takvim gunu farki (saat farkina degil gece yarisina bakar)
    function dayGap(from, to) {
        const a = new Date(from), b = new Date(to);
        a.setHours(12, 0, 0, 0);
        b.setHours(12, 0, 0, 0);
        return Math.round((b - a) / 86400000);
    }
    function days(now) {
        return Math.max(0, dayGap(born, now)) + 1;
    }
    function span(total) {
        const hours = Math.floor(total / 60), rest = total % 60;
        if (hours === 0)
            return Dil.f("{n} dakika", { n: rest });
        return rest === 0 || hours >= 10 ? Dil.f("{n} saat", { n: hours }) : Dil.f("{h} saat {m} dakika", { h: hours, m: rest });
    }

    // Buyuyen cicegin tanik oldugu is; acmis cicege yazilmaz
    function worked(text) {
        const job = String(text || "").replace(/\s+/g, " ").trim().slice(0, 60);
        if (job && !ripe)
            jobs = jobList(jobs.filter(j => j !== job).concat([job]));
    }
    // Beraber gecen her dakika bir kez cagrilir; doing: { music, focus, task }
    function minute(now, doing) {
        const newDay = lastSeen > 0 && dayGap(lastSeen, now) > 0;
        minutes += 1;
        session += 1;
        if (!ripe) {
            const hour = new Date(now).getHours(), what = doing || {};
            worked(what.task);
            mix = { n: mix.n + 1, m: mix.m + (what.music ? 1 : 0), f: mix.f + (what.focus ? 1 : 0),
                    g: mix.g + (hour >= 22 || hour < 6 ? 1 : 0) };
        }
        // Toplanmayi bekleyen cicek bir sonrakinin payini da biriktirir
        growth = Math.min(growth + 1, goal * 2 - 1);
        lastSeen = now;
        if (newDay && [7, 30, 50, 100, 200, 365, 500, 730].includes(days(now)))
            tell(fill(Dil.sozler.gunKutlama, now));
        if (minutes % 60 === 0 && [10, 50, 100, 250, 500, 1000, 2000].includes(minutes / 60))
            tell(Dil.sozler.saatKutlama.replace("{saat}", minutes / 60));
        changed();
    }
    // Sevmek ve sohbet etmek cicege kucuk bir destek verir; yarim saatte en fazla bir kez
    function care(now) {
        if (now - lastCare < 30 * 60000)
            return false;
        lastCare = now;
        growth = Math.min(growth + 5, goal * 2 - 1);
        changed();
        return true;
    }
    function harvest(now) {
        if (!ripe)
            return;
        const extra = growth - goal, grownAs = kind, type = potSpecies();
        memories = memories.concat([{ t: now, s: song.slice(0, 80), p: focusRounds, k: grownAs, j: jobs, u: type.id }]);
        seenAt = 0;
        jobs = [];
        lastMuse = 0;
        mix = { n: 0, m: 0, f: 0, g: 0 };
        focusRounds = 0;
        garden += String(tint);
        growth = extra;
        // Yeni tohum bir oncekinden farkli renkte; nadir tohum bulunduysa ozel renk
        tint = rareNext ? colorCount + Math.floor(Math.random() * rareCount)
                        : (tint + 1 + Math.floor(Math.random() * (colorCount - 1))) % colorCount;
        rareNext = false;
        tell(garden.length === 1 ? Dil.sozler.ilkHasat
             : fill(grownAs ? Dil.sozler.tur[grownAs] : pick(Dil.sozler.hasat), now, { tur: Dil.turOf(type).ad }));
        if (garden.length % bedSize === 0) {
            tell(Dil.sozler.agac.replace("{agac}", trees));
            const guest = visitors.find(v => v.trees === trees);
            if (guest)
                tell(Dil.sozler.yeniZiyaretci.replace("{ad}", guest.name));
        }
        unlock();
        changed();
    }

    function wear(id) {
        const item = itemOf(id);
        if (!item || !seen.includes(id))
            return;
        worn = worn.filter(w => itemOf(w).slot !== item.slot).concat([id]);
        changed();
    }
    // Rengi olan odulde her tik siradaki renge gecer, renkler bitince cikarir
    function toggleWorn(id) {
        if (!worn.includes(id)) {
            wear(id);
            return;
        }
        const next = (tone[id] || 0) + 1;
        if (next < toneCount(id)) {
            setTone(id, next);
        } else {
            setTone(id, 0);
            worn = worn.filter(w => w !== id);
        }
        changed();
    }
    // Odulun acik renk sayisi (kendi rengi dahil)
    function toneCount(id) {
        const i = rewards.findIndex(r => r.id === id);
        if (i < 0)
            return 1;
        return toneSteps > i ? Math.floor((toneSteps - 1 - i) / rewards.length) + 2 : 1;
    }
    function setTone(id, index) {
        const copy = Object.assign({}, tone);
        copy[id] = index;
        tone = copy;
    }
    function toneName(id) {
        return tones[tone[id] || 0].name;
    }
    function colorOf(id, fallback) {
        return tones[tone[id] || 0].color || fallback;
    }
    // "Siradaki: ..." satiri; her sey acildiysa bos
    function nextReward() {
        const item = rewards.find(r => garden.length < r.need);
        if (item)
            return Dil.f("{ad}, {n} çiçek sonra", { ad: item.name, n: item.need - garden.length });
        if (toneSteps >= toneLimit)
            return "";
        return Dil.f("yeni bir renk, {n} çiçek sonra", { n: lastNeed + (toneSteps + 1) * toneEvery - garden.length });
    }
    // Yeni acilan odul hemen takilir ve haber verilir
    function unlock() {
        for (const item of rewards) {
            if (flowers >= item.need && !seen.includes(item.id)) {
                seen = seen.concat([item.id]);
                wear(item.id);
                tell(Dil.sozler.odul.replace("{odul}", item.name));
            }
        }
        while (toneSeen < toneSteps) {
            const item = rewards[toneSeen % rewards.length], index = Math.floor(toneSeen / rewards.length) + 1;
            toneSeen += 1;
            setTone(item.id, index);
            tell(Dil.sozler.renk.replace("{odul}", item.name).replace("{renk}", tones[index].name));
        }
    }
    // Biten is cicege destek olur; gunde en fazla alti kez
    function taskDone(now, text) {
        worked(text);
        const day = Qt.formatDate(new Date(now), "yyyy-MM-dd");
        if (taskDay !== day) {
            taskDay = day;
            taskCount = 0;
        }
        if (taskCount < 6) {
            taskCount += 1;
            growth = Math.min(growth + 10, goal * 2 - 1);
        }
        changed();
    }
    // Liste bitti: en az iki is bitirilen gunlerde, gunde bir kez, nadir tohum sansi (roll 0..1)
    function listCleared(now, doneToday, roll) {
        const day = Qt.formatDate(new Date(now), "yyyy-MM-dd");
        if (doneToday < 2 || rareNext || rareDay === day || roll >= 0.4)
            return false;
        rareNext = true;
        rareDay = day;
        tell(Dil.sozler.nadir);
        return true;
    }

    // Biten odak turu cicege destek olur
    function focusDone() {
        focusRounds += 1;
        growth = Math.min(growth + 10, goal * 2 - 1);
        changed();
    }
    function charged() {
        tell(pick(Dil.sozler.sarj));
    }
    function rename(value) {
        name = String(value).replace(/\s+/g, " ").trim().slice(0, 20);
        changed();
    }
    function renameOwner(value) {
        owner = String(value).replace(/\s+/g, " ").trim().slice(0, 20);
        changed();
    }
    function allowLearning(value) {
        learn = value;
        changed();
    }
    function allowFestive(value) {
        festiveAllowed = value;
        changed();
    }
    // Cadilar Bayrami susu 20 Ekim - 1 Kasim
    function halloweenDay(now) {
        const d = new Date(now);
        return (d.getMonth() === 9 && d.getDate() >= 20) || (d.getMonth() === 10 && d.getDate() === 1);
    }
    // Susun adi: "yilbasi", "cadi" veya ""
    function occasion(now) {
        if (!festiveAllowed)
            return "";
        return festiveDay(now) ? "yilbasi" : halloweenDay(now) ? "cadi" : "";
    }
    // Mevsim: "bahar" (20 Mart - 20 Haziran), "yaz" (21 Haziran - 22 Eylul), "sonbahar" (23 Eylul - 30 Kasim, Cadilar Bayrami haric), "kis" (8 Ocak - 19 Mart)
    function periodic(now) {
        if (!festiveAllowed)
            return "";
        const d = new Date(now), m = d.getMonth(), g = d.getDate();
        if ((m === 2 && g >= 20) || m === 3 || m === 4 || (m === 5 && g <= 20))
            return "bahar";
        if ((m === 5 && g >= 21) || m === 6 || m === 7 || (m === 8 && g <= 22))
            return "yaz";
        if ((m === 8 && g >= 23) || (m === 9 && g < 20) || (m === 10 && g >= 2))
            return "sonbahar";
        if ((m === 0 && g >= 8) || m === 1 || (m === 2 && g <= 19))
            return "kis";
        return "";
    }
    // Sabit ozel gunler: soz listesinin adini dondurur
    function specialDay(now) {
        const d = new Date(now), m = d.getMonth() + 1, g = d.getDate();
        const days = [[2, 14, "ozelSevgililer"], [2, 21, "ozelZelda"], [3, 8, "ozelKadin"], [3, 14, "ozelPi"], [4, 1, "ozelNisan"],
                      [4, 22, "ozelDunya"], [4, 23, "ozelCocuk"], [5, 1, "ozelEmek"], [5, 4, "ozelYildiz"], [5, 19, "ozelGenclik"],
                      [6, 21, "ozelMuzik"], [8, 30, "ozelZafer"], [10, 29, "ozelCumhuriyet"]];
        const hit = days.find(x => x[0] === m && x[1] === g);
        return hit ? hit[2] : "";
    }
    // Yilbasi susu 1 Aralik - 7 Ocak
    function festiveDay(now) {
        const d = new Date(now);
        return d.getMonth() === 11 || (d.getMonth() === 0 && d.getDate() <= 7);
    }
    // Kullanicinin soz dosyasi: her satir bir soz, # ile baslayan okunmaz
    function readCustom(text) {
        custom = String(text).split("\n").map(line => line.trim())
            .filter(line => line !== "" && !line.startsWith("#")).map(line => line.slice(0, 90)).slice(0, 500);
    }
    function dayText(at, now) {
        const months = [Dil.t("Ocak"), Dil.t("Şubat"), Dil.t("Mart"), Dil.t("Nisan"), Dil.t("Mayıs"), Dil.t("Haziran"), Dil.t("Temmuz"), Dil.t("Ağustos"), Dil.t("Eylül"),
                        Dil.t("Ekim"), Dil.t("Kasım"), Dil.t("Aralık")];
        const d = new Date(at);
        const year = d.getFullYear() !== new Date(now).getFullYear();
        if (Dil.dil === "en")
            return months[d.getMonth()] + " " + d.getDate() + (year ? ", " + d.getFullYear() : "");
        return d.getDate() + " " + months[d.getMonth()] + (year ? " " + d.getFullYear() : "");
    }
    // Rengi ve buyume bicimi turun ailesini belirler
    function familyOf(color, grown) {
        return color >= colorCount ? "nadir" : grown || "sade";
    }
    // Ailede bahcede en az bulunan turlerden biri; ayni cicek icin hep ayni secim
    function chooseSpecies(family, index, used, since) {
        const pool = Turler.aile(family);
        const least = Math.min(...pool.map(t => used[t.id] || 0));
        const rare = pool.filter(t => (used[t.id] || 0) === least);
        return rare[(Math.floor(since / 1000) + index * 7919) % rare.length];
    }
    function speciesOf(beds, kept, since) {
        const used = {}, list = [];
        for (let i = 0; i < beds.length; i++) {
            const m = kept[i];
            const type = (m && m.u ? Turler.bul(m.u) : null)
                || chooseSpecies(familyOf(Number(beds.charAt(i)), m ? m.k : ""), i, used, since);
            used[type.id] = (used[type.id] || 0) + 1;
            list.push(type);
        }
        return list;
    }
    // Saksidaki cicegin turu; actiginda belli olur
    function potSpecies() {
        const used = {};
        for (const type of species)
            used[type.id] = (used[type.id] || 0) + 1;
        return chooseSpecies(familyOf(tint, kind), garden.length, used, born);
    }
    // "12. Es Çiçeği · nota çiçeği (nadir)"
    function flowerName(index) {
        const m = memories[index];
        return (index + 1) + ". " + Dil.turOf(species[index]).ad + (m && m.k ? " · " + Dil.t(Cicek.turAdi[m.k]) : "")
            + (Number(garden.charAt(index)) >= colorCount ? Dil.t(" (nadir)") : "");
    }
    // Bahcedeki bir cicegin ustune gelince
    function flowerText(index, now) {
        const m = memories[index];
        const meaning = Dil.t("\nAnlamı: ") + Dil.turOf(species[index]).anlam;
        if (!m)
            return flowerName(index) + meaning + Dil.t("\nHatırası kaydedilmemiş");
        let text = flowerName(index) + "\n" + dayText(m.t, now) + ", " + Qt.formatTime(new Date(m.t), "HH:mm") + meaning;
        if (m.s)
            text += Dil.t("\nÇalan: ") + m.s;
        if (m.p > 0)
            text += "\n" + Dil.f("{n} odak turu birlikte", { n: m.p });
        if (m.j && m.j.length)
            text += Dil.t("\nUğraştığımız: ") + m.j.slice(-2).map(j => clip(j, 30)).join(", ");
        return text;
    }
    // Bir agacin ustune gelince
    function treeText(index, now) {
        const group = memories.slice(index * bedSize, (index + 1) * bedSize).filter(m => !!m);
        let text = Dil.f("{a}. ağaç · {b} çiçekten", { a: index + 1, b: bedSize });
        if (group.length) {
            const first = dayText(group[0].t, now), last = dayText(group[group.length - 1].t, now);
            text += "\n" + (first === last ? first : first + " – " + last);
        }
        const counts = kinds.map(k => [group.filter(m => m.k === k).length, Dil.t(Cicek.turAdi[k])])
            .filter(c => c[0] > 0).map(c => c[0] + " " + c[1]);
        if (counts.length)
            text += "\n" + counts.join(", ");
        return text;
    }

    // Hatirlatma gibi eklenecekler de buradan soyletilebilir
    function tell(text) {
        news = news.concat([text]).slice(-4);
        changed();
    }
    function takeNews() {
        if (news.length === 0)
            return "";
        const first = news[0];
        news = news.slice(1);
        changed();
        return first;
    }

    function fill(text, now, extra) {
        const values = Object.assign({
            gun: days(now), sure: span(minutes), oturum: span(session), cicek: flowers,
            kalan: span(Math.max(1, goal - growth)), yokluk: 0, isim: name || Dil.t("Maskot"), sahip: owner || Dil.t("dostum")
        }, extra || {});
        return text.replace(/\{(\w+)\}/g, (whole, key) => key in values ? values[key] : whole);
    }
    function pick(list) {
        const fresh = list.filter(line => !recent.includes(line));
        const from = fresh.length ? fresh : list.filter(line => line !== recent[recent.length - 1]);
        const choice = from.length ? from[Math.floor(Math.random() * from.length)] : list[0];
        recent = recent.concat([choice]).slice(-25);
        return choice;
    }

    function clip(text, length) {
        return text.length > length ? text.slice(0, length - 1) + "…" : text;
    }
    function whenText(at, now) {
        if (now - at < 10 * 60000)
            return Dil.t("az önce");
        const gap = dayGap(at, now);
        return (gap === 0 ? Dil.t("bugün") : gap === 1 ? Dil.t("dün") : dayText(at, now)) + " " + Qt.formatTime(new Date(at), "HH:mm");
    }
    // Goruldukten sonra gecen sureye gore: "yeni", "taze", "olagan"
    function stageOf(age) {
        return age < newSpan ? "yeni" : age < newSpan + recentSpan ? "taze" : "olagan";
    }
    // Son toplanan cicegin evresi; henuz gorulmediyse "yeni" bekler
    function phase(now) {
        const last = memories.length ? memories[memories.length - 1] : null;
        if (!last)
            return "olagan";
        return seenAt === 0 ? "yeni" : stageOf(now - seenAt);
    }
    // Kullanici yeni cicekten haberdar oldu: sureler buradan baslar
    function witness(now) {
        if (seenAt === 0 && memories.length && memories[memories.length - 1]) {
            seenAt = now;
            changed();
        }
    }
    // Kendiliginden konusmada gorulmemis cicek, toplandigi andan uzaklastikca seyrelir
    function musePhase(now) {
        const last = memories.length ? memories[memories.length - 1] : null;
        if (ripe)
            return "yeni";
        return last && seenAt === 0 ? stageOf(now - last.t) : phase(now);
    }
    function museDue(now) {
        return now - lastMuse >= gaps[musePhase(now)];
    }
    // Bahcedeki bir cicek hakkinda soylenebilecek her sey: turu, hatirasi ve ikisinin bagi
    function stories(index, now) {
        const m = memories[index], color = Number(garden.charAt(index)), type = Dil.turOf(species[index]);
        const values = { no: index + 1, renk: Dil.t(Cicek.renkAdi[color]), tur: type.ad, anlam: type.anlam };
        let lines = type.sozler.concat(Dil.bag.anlam, m ? Dil.sozler.ani.sade : Dil.sozler.ani.eski);
        lines = lines.concat(m ? Dil.bag.zaman : Dil.bag.eski);
        if (m) {
            values.zaman = whenText(m.t, now);
            if (m.s) {
                values.sarki = clip(m.s, 40);
                lines = lines.concat(Dil.sozler.ani.sarki, Dil.bag.sarki);
            }
            if (m.p > 0) {
                values.odak = m.p;
                lines = lines.concat(Dil.sozler.ani.odak, Dil.bag.odak);
            }
            if (m.j && m.j.length) {
                values.is = clip(m.j[m.j.length - 1], 40);
                lines = lines.concat(Dil.sozler.ani.is, Dil.bag.is);
            }
            if (m.k)
                lines = lines.concat(Dil.sozler.ani[m.k === "odak" ? "odakTuru" : m.k]);
        }
        if (color >= colorCount)
            lines = lines.concat(Dil.sozler.ani.nadir);
        return lines.map(line => fill(line, now, values));
    }
    // Saksidaki cicek hakkinda: acmis (list) veya buyuyen
    function potLine(now, list, jobLines) {
        const values = { renk: Dil.t(Cicek.renkAdi[tint]), no: flowers + 1 };
        let lines = list;
        if (jobs.length) {
            values.is = clip(jobs[jobs.length - 1], 40);
            lines = lines.concat(jobLines);
        }
        if (ripe) {
            const type = Dil.turOf(potSpecies());
            values.tur = type.ad;
            values.anlam = type.anlam;
            lines = lines.concat(Dil.acilis);
        }
        return fill(pick(lines), now, values);
    }
    function harvestLine(now) {
        return potLine(now, Dil.sozler.toplarken, Dil.sozler.acanIs);
    }
    function loveLine(now) {
        return fill(pick(flowers > 0 ? Dil.sozler.ask.concat(Dil.sozler.askBahce) : Dil.sozler.ask), now);
    }
    // Son toplanan cicek
    function newestLine(now) {
        return pick(stories(flowers - 1, now));
    }
    // Herhangi bir cicek konusu: eski bir hatira, ask veya saksida buyuyen
    function anyFlowerLine(now) {
        const roll = Math.random();
        if (flowers > 0 && roll < 0.5)
            return pick(stories(Math.floor(Math.random() * flowers), now));
        if (roll < 0.8)
            return loveLine(now);
        return potLine(now, ripe ? Dil.sozler.toplarken : Dil.sozler.buyuyen.concat(Dil.sozler.evre[stage]),
                       ripe ? Dil.sozler.acanIs : Dil.sozler.buyuyenIs);
    }
    // Kendiliginden soylenen soz hep ciceklerle ilgilidir
    function musing(now) {
        if (ripe)
            return harvestLine(now);
        const current = flowers > 0 ? musePhase(now) : "olagan";
        if (current === "yeni")
            return newestLine(now);
        if (current === "taze" && Math.random() < 0.5)
            return newestLine(now);
        return anyFlowerLine(now);
    }
    // Cicek konusu olmayan satirlar (paylar tutsun diye genel listelerden ayiklanir)
    function withoutFlowers(list) {
        const rest = list.filter(line => !/çiçe|saksı|bahçe|tohum|filiz|yaprak|fidan|tomurcuk/i.test(line));
        return rest.length ? rest : list;
    }

    // Fare ustune gelince soylenecek soz. context: unread, thinking, music, asleep,
    // focus ("calisma", "mola", "duraklat"), clock, battery (dusukse yuzde), next (hatirlatma)
    function greet(context, now) {
        if (context.unread)
            return pick(Dil.sozler.cevap);
        if (context.thinking)
            return pick(Dil.sozler.mesgul);
        if (context.focus === "calisma" && ripe)
            return potLine(now, Dil.sozler.acanOdakta, Dil.sozler.acanIs);
        if (context.harvesting)
            return harvestLine(now);
        if (context.focus !== "calisma")
            witness(now);
        const waiting = takeNews();
        if (waiting)
            return waiting;
        const task = context.task || null;
        const short = task ? (task.text.length > 40 ? task.text.slice(0, 39) + "…" : task.text) : "";
        const values = { sayac: context.clock || "", pil: context.battery, siradaki: context.next || "",
                         is: short, bekleme: task ? task.days : 0, sanatci: context.artist || "" };
        const favorite = context.music && (/kepler/i.test(context.artist || "") || Tema.sanatciMi(context.artist));
        if (context.focus === "calisma")
            return fill(pick(Dil.sozler.odak), now, values);
        // Yeni toplanan cicek: once iki sozden biri, sonra dortte biri onunla ilgili
        const current = phase(now);
        const special = context.visitor || context.asleep || context.battery >= 0;
        if (current !== "olagan" && !special && Math.random() < shares[current])
            return newestLine(now);
        if (context.focus === "mola")
            return fill(pick(Dil.sozler.mola), now, values);
        if (context.focus === "duraklat")
            return fill(pick(Dil.sozler.odakDuraklat), now, values);
        if (context.visitor)
            return pick(Dil.sozler.ziyaretci[context.visitor]);
        if (context.asleep)
            return pick(Dil.sozler.uyandirma);
        if (context.battery >= 0 && context.battery !== undefined)
            return fill(pick(Dil.sozler.pil), now, values);
        if (current === "olagan" && Math.random() < shares.olagan)
            return anyFlowerLine(now);

        const date = new Date(now), hour = date.getHours(), weekday = date.getDay();
        const time = hour >= 5 && hour < 11 ? Dil.sozler.sabah : hour >= 11 && hour < 18 ? Dil.sozler.gunduz
            : hour >= 18 ? Dil.sozler.aksam : Dil.sozler.gece;
        const day = weekday === 1 ? Dil.sozler.pazartesi : weekday === 5 ? Dil.sozler.cuma
            : weekday === 0 || weekday === 6 ? Dil.sozler.haftasonu : null;
        // [agirlik, liste]
        const groups = [[18, Dil.sozler.genel], [22, Dil.sozler.mizah], [18, time], [10, Dil.sozler.beraber], [1, Dil.sozler.kepler], [4, Dil.sozler.gybe]];
        if (day)
            groups.push([8, day]);
        if (context.music)
            groups.push([18, Dil.sozler.muzik]);
        if (favorite)
            groups.push([90, /kepler/i.test(context.artist) ? Dil.sozler.keplerCalar : Dil.sozler.sevilenCalar]);
        if (session >= 120)
            groups.push([12, Dil.sozler.uzun]);
        if (custom.length > 0)
            groups.push([26, custom]);
        if (name)
            groups.push([8, Dil.sozler.adli]);
        if (Tema.dogumGunu(now))
            groups.push([70, Dil.sozler.dogumGunu]);
        if (festiveAllowed && festiveDay(now))
            groups.push([14, Dil.sozler.yilbasi]);
        else if (festiveAllowed && halloweenDay(now))
            groups.push([14, Dil.sozler.cadi]);
        else if (periodic(now))
            groups.push([8, Dil.sozler[periodic(now)]]);
        groups.push([2, Dil.sozler.gizli]);
        if (specialDay(now))
            groups.push([60, Dil.sozler[specialDay(now)]]);
        if (hour === 3)
            groups.push([30, Dil.sozler.gece3]);
        groups.push([0.5, Dil.sozler.epona]);
        if (context.music && /epona/i.test(song))
            groups.push([95, Dil.sozler.eponaCalar]);
        if (context.next)
            groups.push([9, Dil.sozler.siradaki]);
        if (task)
            groups.push([task.days > 0 ? 34 : 18, task.days > 0 ? Dil.sozler.durtmeEski : Dil.sozler.durtme]);
        let roll = Math.random() * groups.reduce((sum, g) => sum + g[0], 0);
        const group = groups.find(g => (roll -= g[0]) < 0) || groups[0];
        // Kullanicinin kendi sozleri ve is hatirlatmalari oldugu gibi kalir
        const own = group[1] === custom || group[1] === Dil.sozler.durtme || group[1] === Dil.sozler.durtmeEski;
        return fill(pick(own ? group[1] : withoutFlowers(group[1])), now, values);
    }
    function petted() {
        return pick(Dil.sozler.sevme);
    }
    // Bahcenin ustune gelince
    function summary(now) {
        return Dil.f("{n} çiçek · ", { n: flowers }) + (trees ? Dil.f("{n} ağaç · ", { n: trees }) : "") + Dil.f("{gun}. gün · {sure}", { gun: days(now), sure: span(minutes) });
    }
}
