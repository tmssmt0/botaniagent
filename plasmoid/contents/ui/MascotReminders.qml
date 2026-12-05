import QtQuick
import "hatirlatma.js" as Zaman

// Hatirlatma listesi. Kaydetmeyi ve bildirim gostermeyi main.qml ustlenir.
QtObject {
    id: reminders

    // { id, text, at, repeat, snooze, ringing }
    property var items: []
    property int counter: 0
    readonly property int limit: 50

    signal changed()
    signal fired(var item, bool late)
    signal nagged(var list)

    readonly property int nagGap: 5 * 60000   // cevaplanmayan hatirlatma bu aralikla yeniden calar

    readonly property var ringing: items.filter(r => r.ringing)

    function dueAt(item) {
        return item.snooze || item.at;
    }
    function sorted(list) {
        return list.slice().sort((a, b) => dueAt(a) - dueAt(b));
    }
    function load(text) {
        let data = [];
        try {
            data = JSON.parse(text || "[]");
        } catch (e) {
            console.warn("maskot: hatirlatmalar okunamadi");
        }
        if (!Array.isArray(data))
            data = [];
        const ok = data.filter(r => r && typeof r.text === "string" && Number.isFinite(r.at) && r.at > 0);
        counter = 0;
        // Calarken kapanan hatirlatma yeniden calsin diye "ringing" saklanmaz
        items = sorted(ok.slice(0, limit).map(r => ({
            id: ++counter, text: r.text.slice(0, 120), at: r.at,
            repeat: ["gunluk", "haftaici", "haftalik", "aylik"].includes(r.repeat) ? r.repeat : "",
            day: r.repeat === "aylik" ? (Number.isInteger(r.day) && r.day >= 1 && r.day <= 31 ? r.day : new Date(r.at).getDate()) : 0,
            snooze: Number.isFinite(r.snooze) && r.snooze > 0 ? r.snooze : 0, ringing: false
        })));
    }
    function save() {
        return JSON.stringify(items.map(r => ({ text: r.text, at: r.at, repeat: r.repeat, day: r.day || 0, snooze: r.snooze })));
    }
    function replace(list) {
        items = sorted(list);
        changed();
    }

    // Yaziyi ayristirip ekler; sonuc {error} veya eklenen kayit
    function add(input, now) {
        const parsed = Dil.ayristir(input, now);
        if (parsed.error)
            return parsed;
        if (items.length >= limit)
            return { error: Dil.f("Liste dolu ({n}). Birkaçını sil.", { n: limit }) };
        const item = { id: ++counter, text: parsed.text, at: parsed.at, repeat: parsed.repeat, day: parsed.day || 0,
                       snooze: 0, ringing: false };
        replace(items.concat([item]));
        return item;
    }
    // Sohbetten gelen, zamani arka ucta dogrulanmis kayit
    function addAt(at, repeat, text, now) {
        const kind = ["gunluk", "haftaici", "haftalik"].includes(repeat) ? repeat : "";   // sohbet aylik tekrar istemez
        const body = String(text || "").trim().slice(0, 120);
        // Tekrarli kayit kurala uyan ilk ileri zamana alinir
        const when = !kind ? at : (at > now && Zaman.uygun(kind, new Date(at).getDay(), new Date(at))
                                   ? at : Zaman.sonraki(kind, at, Math.max(now, at)));
        if (!body || !Number.isFinite(when) || when <= now - 60000)
            return { error: Dil.t("Hatırlatma eklenemedi: zaman geçmiş veya metin boş") };
        if (items.length >= limit)
            return { error: Dil.f("Liste dolu ({n}). Birkaçını sil.", { n: limit }) };
        const item = { id: ++counter, text: body, at: when, repeat: kind, day: 0, snooze: 0, ringing: false };
        replace(items.concat([item]));
        return item;
    }
    function remove(id) {
        replace(items.filter(r => r.id !== id));
    }
    // Zamani gelenleri calar durumuna alir; cevaplanmayanlari yeniden calar
    function check(now) {
        const again = items.filter(r => r.ringing && now - r.rang >= nagGap);
        for (const r of again)
            r.rang = now;
        if (again.length > 0)
            nagged(again);
        const due = items.filter(r => !r.ringing && dueAt(r) <= now);
        if (due.length === 0)
            return 0;
        replace(items.map(r => due.includes(r) ? Object.assign({}, r, { ringing: true, rang: now }) : r));
        for (const r of due)
            fired(r, now - dueAt(r) > 5 * 60000);
        return due.length;
    }
    // "Tamam": tekrarliysa sonraki zamana gecer, degilse silinir
    function done(id, now) {
        const item = items.find(r => r.id === id);
        if (!item)
            return;
        if (!item.repeat) {
            remove(id);
            return;
        }
        const next = Zaman.sonraki(item.repeat, item.at, Math.max(now, item.at), item.day || 0);
        replace(items.map(r => r.id === id ? Object.assign({}, r, { at: next, snooze: 0, ringing: false }) : r));
    }
    function snooze(id, minutes, now) {
        replace(items.map(r => r.id === id
            ? Object.assign({}, r, { snooze: now + minutes * 60000, ringing: false }) : r));
    }
    // Maskotun soz arasinda andigi en yakin hatirlatma
    function nextText(now) {
        const item = items.find(r => !r.ringing && dueAt(r) > now);
        return item ? Dil.zaman(dueAt(item), now) + " " + item.text : "";
    }
}
