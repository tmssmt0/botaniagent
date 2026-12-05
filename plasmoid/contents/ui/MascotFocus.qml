import QtQuick

// Pomodoro: calisma ve mola turlari, ayarlar ve gunluk istatistik.
// Zaman bitis anina gore hesaplanir; yeniden baslatmada sayac kaldigi yerden surer.
QtObject {
    id: focus

    // Ayarlar (dakika ve tur)
    property int work: 25
    property int shortBreak: 5
    property int longBreak: 15
    property int rounds: 4
    property bool autoBreak: true    // mola kendiliginden baslar
    property bool autoWork: false    // sonraki calisma kendiliginden baslar
    property bool sound: true
    property bool quiet: false       // calisirken bildirimleri sustur

    // Durum
    property string phase: ""        // "" bosta, calisma, kisa, uzun
    property bool running: false
    property double endsAt: 0
    property double left: 0          // duraklamisken kalan ms
    property int done: 0             // bu donguda biten calisma turu
    property string task: ""
    property var days: ({})          // "2026-11-29": [tur, dakika]
    // Susturmayi biz actiysak: koydugumuz bitis ve onceki deger
    property double quietSet: 0
    property double quietBefore: 0

    property double now: Date.now()

    signal changed()
    signal workDone(int minutes)
    // biten tur, siradaki tur, siradaki kendiliginden basladi mi
    signal phaseEnded(string finished, string next, bool started)
    // Bir isin calisma turu kapandi: suresi doldu, gecildi veya bitirildi
    signal roundClosed(string task)

    readonly property bool active: phase !== ""
    readonly property bool working: phase === "calisma" && running
    readonly property bool resting: (phase === "kisa" || phase === "uzun") && running
    // Henuz baslamamis (sira bekleyen) tur
    readonly property bool waiting: active && !running && left >= duration(phase)
    readonly property double remaining: !active ? work * 60000
        : running ? Math.max(0, endsAt - now) : left
    readonly property double fraction: active ? 1 - Math.min(1, remaining / Math.max(1, duration(phase))) : 0
    readonly property string clock: format(remaining)

    function name(of) {
        return of === "calisma" ? Dil.t("Odak") : of === "kisa" ? Dil.t("Kısa mola") : of === "uzun" ? Dil.t("Uzun mola") : Dil.t("Hazır");
    }
    function minutesOf(of) {
        return of === "kisa" ? shortBreak : of === "uzun" ? longBreak : work;
    }
    function duration(of) {
        return minutesOf(of) * 60000;
    }
    function format(ms) {
        const total = Math.ceil(ms / 1000), m = Math.floor(total / 60), s = total % 60;
        return (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s;
    }

    function enter(next, start, at) {
        now = at;
        phase = next;
        running = start;
        left = duration(next);
        endsAt = start ? at + left : 0;
    }
    function start(at) {
        now = at;
        if (!active) {
            enter("calisma", true, at);
        } else if (!running) {
            endsAt = at + (left > 0 ? left : duration(phase));
            running = true;
        }
        changed();
    }
    function pause(at) {
        if (!running)
            return;
        now = at;
        left = Math.max(1000, endsAt - at);
        running = false;
        changed();
    }
    function toggle(at) {
        if (running)
            pause(at);
        else
            start(at);
    }
    // Listedeki isin adiyla odak: bosta veya duraklamis turda sayac baslar, suren tur bozulmaz
    function focusOn(text, at) {
        task = String(text).slice(0, 80);
        if (!active || (phase === "calisma" && !running))
            start(at);
        else
            changed();
    }
    // Turu saymadan gecer
    function skip(at) {
        if (!active)
            return;
        const closed = phase === "calisma" && !waiting;
        enter(phase === "calisma" ? "kisa" : "calisma", true, at);
        changed();
        if (closed && task !== "")
            roundClosed(task);
    }
    function stop() {
        const closed = phase === "calisma" && !waiting;
        phase = "";
        running = false;
        left = 0;
        endsAt = 0;
        done = 0;
        changed();
        if (closed && task !== "")
            roundClosed(task);
    }
    function tick(at) {
        now = at;
        if (!running || at < endsAt)
            return;
        const finished = phase;
        // Bilgisayar uyurken suresi cok gecmis tur sayilmaz
        if (at - endsAt > 5 * 60000) {
            stop();
            phaseEnded(finished, "", false);
            return;
        }
        let next = "calisma";
        if (finished === "calisma") {
            const key = dayKey(at), today = days[key] || [0, 0];
            const copy = Object.assign({}, days);
            copy[key] = [today[0] + 1, today[1] + work];
            days = trim(copy);
            done += 1;
            next = done >= rounds ? "uzun" : "kisa";
            workDone(work);
        } else if (finished === "uzun") {
            done = 0;
        }
        const auto = finished === "calisma" ? autoBreak : autoWork;
        enter(next, auto, at);
        changed();
        phaseEnded(finished, next, auto);
        if (finished === "calisma" && task !== "")
            roundClosed(task);
    }

    function setValue(key, value) {
        const limits = { work: [1, 180], shortBreak: [1, 60], longBreak: [1, 90], rounds: [1, 12] };
        if (key in limits) {
            const untouched = waiting;
            focus[key] = Math.max(limits[key][0], Math.min(limits[key][1], Math.round(value)));
            if (untouched)
                left = duration(phase);
        } else {
            focus[key] = !!value;
        }
        changed();
    }

    function dayKey(at) {
        return Qt.formatDate(new Date(at), "yyyy-MM-dd");
    }
    // En yeni 60 gun saklanir
    function trim(map) {
        const keys = Object.keys(map).sort();
        for (const key of keys.slice(0, Math.max(0, keys.length - 60)))
            delete map[key];
        return map;
    }
    function today(at) {
        const t = days[dayKey(at)] || [0, 0];
        return { count: t[0], minutes: t[1] };
    }
    // Son 7 gun, eskiden yeniye
    function week(at) {
        const names = [Dil.t("Pz"), Dil.t("Pt"), Dil.t("Sa"), Dil.t("Ça"), Dil.t("Pe"), Dil.t("Cu"), Dil.t("Ct")];
        const list = [];
        for (let i = 6; i >= 0; i--) {
            const d = new Date(at);
            d.setHours(12, 0, 0, 0);
            d.setDate(d.getDate() - i);
            const t = days[dayKey(d.getTime())] || [0, 0];
            list.push({ label: names[d.getDay()], count: t[0], minutes: t[1] });
        }
        return list;
    }
    // Ust uste kac gundur en az bir tur bitirildi (bugun henuz yoksa dunden sayilir)
    function streak(at) {
        const d = new Date(at);
        d.setHours(12, 0, 0, 0);
        if (!days[dayKey(d.getTime())])
            d.setDate(d.getDate() - 1);
        let count = 0;
        while (days[dayKey(d.getTime())]) {
            count++;
            d.setDate(d.getDate() - 1);
        }
        return count;
    }

    function load(text, at) {
        let data = {};
        try {
            data = JSON.parse(text || "{}") || {};
        } catch (e) {
            console.warn("maskot: odak kaydi okunamadi");
        }
        const number = (v, fallback, low, high) => Number.isFinite(v) && v >= low && v <= high ? v : fallback;
        work = number(data.work, 25, 1, 180);
        shortBreak = number(data.shortBreak, 5, 1, 60);
        longBreak = number(data.longBreak, 15, 1, 90);
        rounds = number(data.rounds, 4, 1, 12);
        autoBreak = data.autoBreak !== false;
        autoWork = data.autoWork === true;
        sound = data.sound !== false;
        quiet = data.quiet === true;
        phase = ["calisma", "kisa", "uzun"].includes(data.phase) ? data.phase : "";
        running = phase !== "" && data.running === true;
        endsAt = number(data.endsAt, 0, 0, Number.MAX_SAFE_INTEGER);
        left = number(data.left, 0, 0, 180 * 60000);
        done = number(data.done, 0, 0, 12);
        task = typeof data.task === "string" ? data.task.slice(0, 80) : "";
        const clean = {};
        for (const key in data.days || {}) {
            const v = data.days[key];
            if (/^\d{4}-\d{2}-\d{2}$/.test(key) && Array.isArray(v) && v[0] > 0)
                clean[key] = [v[0], v[1] || 0];
        }
        days = trim(clean);
        quietSet = number(data.quietSet, 0, 0, Number.MAX_SAFE_INTEGER);
        quietBefore = number(data.quietBefore, 0, 0, Number.MAX_SAFE_INTEGER);
        now = at;
    }
    function save() {
        return JSON.stringify({ work: work, shortBreak: shortBreak, longBreak: longBreak, rounds: rounds,
                                autoBreak: autoBreak, autoWork: autoWork, sound: sound, quiet: quiet,
                                phase: phase, running: running, endsAt: endsAt, left: left, done: done,
                                task: task, days: days, quietSet: quietSet, quietBefore: quietBefore });
    }
}
