import QtQuick

// Yapilacaklar listesi ve maskotun "yaptin mi" sorulari. Cizim ve kayit main.qml'de; Claude'a istek gitmez.
QtObject {
    id: todo

    // { id, text, added, day ("" veya ileri tarih "yyyy-MM-dd"), ask (en erken sorulacak an), no }
    property var items: []
    property var doneAt: []          // biten islerin anlari (karne icin)
    property int counter: 0
    readonly property int limit: 30
    property bool asks: true         // maskot kendisi sorsun
    property bool sound: true
    property double lastAsk: 0
    property string summaryDay: ""   // ozeti en son gosterilen gun
    property string weekDay: ""      // karnesi en son gosterilen haftanin pazari
    property int asking: 0           // su an sorulan isin kimligi, yoksa 0
    property double askedAt: 0
    property string focused: ""      // calisma turu suren veya duraklamis isin adi; o is sorulmaz

    readonly property int gap: 30 * 60000        // iki soru arasi, gece gunduz
    readonly property int patience: 20 * 60000   // cevaplanmayan soru bu kadar durur

    signal changed()
    signal finished(string text, bool cleared)

    function dayKey(at) {
        return Qt.formatDate(new Date(at), "yyyy-MM-dd");
    }
    // Gun sabah 05:00'te baslar: gece oturanin ozeti uyuyup kalkinca gelir
    function summaryKey(now) {
        return dayKey(now - 5 * 3600000);
    }
    function atHour(base, plusDays, hour) {
        const d = new Date(base);
        d.setDate(d.getDate() + plusDays);
        d.setHours(hour, 0, 0, 0);
        return d.getTime();
    }
    function dateOf(key) {
        const p = key.split("-");
        return new Date(Number(p[0]), Number(p[1]) - 1, Number(p[2]), 12).getTime();
    }
    function plain(text) {
        return String(text).replace(/İ/g, "i").replace(/I/g, "ı").toLowerCase();
    }
    function find(id) {
        return items.find(i => i.id === id) || null;
    }
    // Odak sayacindaki ad ile listedeki is ayni mi (sayac adin ilk 80 harfini tutar)
    function sameTask(item, text) {
        return plain(item.text.slice(0, 80).trim()) === plain(String(text).trim());
    }
    function isFocused(item) {
        return focused !== "" && sameTask(item, focused);
    }
    // Gunu henuz gelmemis is
    function future(item, now) {
        return item.day !== "" && item.day > dayKey(now);
    }
    function pending(now) {
        return items.filter(i => !future(i, now));
    }
    function waitDays(item, now) {
        const from = item.day ? Math.max(item.added, dateOf(item.day)) : item.added;
        const a = new Date(from), b = new Date(now);
        a.setHours(12, 0, 0, 0);
        b.setHours(12, 0, 0, 0);
        return Math.max(0, Math.round((b - a) / 86400000));
    }
    // 0 sakin, 3 dramatik
    function tier(item, now) {
        return Math.min(3, Math.max(item.no, waitDays(item, now)));
    }

    function replace(list) {
        items = list;
        changed();
    }
    function update(id, values) {
        replace(items.map(i => i.id === id ? Object.assign({}, i, values) : i));
    }
    function add(text, now, day) {
        const body = String(text || "").replace(/\s+/g, " ").trim().slice(0, 100);
        if (!body)
            return { error: Dil.t("Ne yapılacak?") };
        if (items.some(i => plain(i.text) === plain(body)))
            return { error: Dil.t("Bu iş zaten listede: ") + body };
        if (items.length >= limit)
            return { error: Dil.f("Liste dolu ({n}). Birkaçını bitir veya sil.", { n: limit }) };
        const later = /^\d{4}-\d{2}-\d{2}$/.test(day || "") && day > dayKey(now) ? day : "";
        const item = { id: ++counter, text: body, added: now, day: later,
                       ask: later ? atHour(dateOf(later), 0, 10) : now + gap, no: 0 };
        replace(items.concat([item]));
        return item;
    }
    function remove(id) {
        if (asking === id)
            asking = 0;
        replace(items.filter(i => i.id !== id));
    }
    function done(id, now) {
        const item = find(id);
        if (!item)
            return false;
        doneAt = doneAt.concat([now]).slice(-200);
        remove(id);
        finished(item.text, pending(now).length === 0);
        return true;
    }
    // "Henuz degil": listede kalir, sonra yeniden durtulur
    function notYet(id, now) {
        const item = find(id);
        if (!item)
            return;
        if (asking === id)
            asking = 0;
        update(id, { no: Math.min(99, item.no + 1), ask: now + gap });
    }
    function tomorrow(id, now) {
        if (asking === id)
            asking = 0;
        update(id, { ask: atHour(now, 1, 10) });
    }

    // Sorulacak bir is varsa onu secer
    function ask(now) {
        if (!asks || asking || now - lastAsk < gap)
            return null;
        const ready = pending(now).filter(i => i.ask <= now && !isFocused(i)).sort((a, b) => a.ask - b.ask);
        if (ready.length === 0)
            return null;
        asking = ready[0].id;
        askedAt = now;
        lastAsk = now;
        changed();
        return ready[0];
    }
    // Tur kapaninca: sirayi beklemeden o isi sorar
    function askAfterFocus(text, now) {
        const item = items.find(i => sameTask(i, text));
        if (!asks || !item)
            return null;
        asking = item.id;
        askedAt = now;
        lastAsk = now;
        changed();
        return item;
    }
    // Odaga alinan isin acik sorusu geri cekilir; geri cekilen isin kimligini verir
    function holdFocused() {
        const item = find(asking);
        if (!item || !isFocused(item))
            return 0;
        asking = 0;
        changed();
        return item.id;
    }
    // Cevapsiz kalan soru geri cekilir; "henuz degil" sayilmaz
    function expire(now) {
        if (!asking || now - askedAt < patience)
            return;
        const id = asking;
        asking = 0;
        update(id, { ask: askedAt + gap });
    }

    function doneBetween(from, to) {
        return doneAt.filter(t => t >= from && t < to).length;
    }
    function doneOn(now) {
        const start = atHour(now, 0, 0);
        return doneBetween(start, atHour(now, 1, 0));
    }

    function load(text) {
        let data = {};
        try {
            data = JSON.parse(text || "{}") || {};
        } catch (e) {
            console.warn("maskot: yapilacaklar okunamadi");
        }
        const number = v => Number.isFinite(v) && v >= 0 ? v : 0;
        counter = 0;
        items = (Array.isArray(data.items) ? data.items : [])
            .filter(i => i && typeof i.text === "string" && i.text !== "").slice(0, limit)
            .map(i => ({ id: ++counter, text: i.text.slice(0, 100), added: number(i.added),
                         day: /^\d{4}-\d{2}-\d{2}$/.test(i.day) ? i.day : "", ask: number(i.ask),
                         no: Math.floor(number(i.no)) }));
        doneAt = (Array.isArray(data.done) ? data.done : []).filter(t => Number.isFinite(t)).slice(-200);
        asks = data.asks !== false;
        sound = data.sound !== false;
        lastAsk = number(data.lastAsk);
        summaryDay = typeof data.summaryDay === "string" ? data.summaryDay : "";
        weekDay = typeof data.weekDay === "string" ? data.weekDay : "";
        asking = 0;
    }
    function save() {
        return JSON.stringify({
            items: items.map(i => ({ text: i.text, added: i.added, day: i.day, ask: i.ask, no: i.no })),
            done: doneAt, asks: asks, sound: sound, lastAsk: lastAsk, summaryDay: summaryDay, weekDay: weekDay
        });
    }
}
