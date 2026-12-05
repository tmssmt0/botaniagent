import QtQuick

// Gunun ozeti ve haftalik karne. Yalnizca karttaki kayitlardan hazirlanir; Claude'a istek gitmez.
QtObject {
    id: report

    required property MascotTodo todo
    required property MascotReminders reminders
    required property MascotFocus timer
    required property MascotLife life

    function spent(minutes) {
        const h = Math.floor(minutes / 60), m = minutes % 60;
        return h === 0 ? m + Dil.t(" dk") : h + Dil.t(" sa") + (m ? " " + m + Dil.t(" dk") : "");
    }
    function pickOne(list) {
        return list[Math.floor(Math.random() * list.length)];
    }

    // Soylenecek bir sey yoksa null
    function daily(now) {
        const lines = [];
        const yesterday = todo.atHour(now, -1, 12);
        const focus = timer.today(yesterday), finished = todo.doneOn(yesterday);
        const past = [];
        if (focus.count > 0)
            past.push(Dil.f("{n} odak turu ({sure})", { n: focus.count, sure: spent(focus.minutes) }));
        if (finished > 0)
            past.push(Dil.f("{n} iş bitti", { n: finished }));
        if (past.length)
            lines.push(Dil.t("Dün: ") + past.join(", "));
        const end = todo.atHour(now, 1, 0);
        const due = reminders.items.filter(r => !r.ringing && reminders.dueAt(r) >= now && reminders.dueAt(r) < end);
        for (const r of due.slice(0, 3))
            lines.push("⏰ " + Qt.formatTime(new Date(reminders.dueAt(r)), "HH:mm") + " " + r.text);
        if (due.length > 3)
            lines.push(Dil.f("… ve {n} hatırlatma daha", { n: due.length - 3 }));
        const open = todo.pending(now).slice().sort((a, b) => a.added - b.added);
        if (open.length > 5)
            lines.push(Dil.f("Listede {n} iş var, en eski 5'i:", { n: open.length }));
        else if (open.length > 0)
            lines.push(Dil.t("Bekleyen işler:"));
        if (lines.length === 0)
            return null;
        return { kind: "gun", title: Dil.t("Günün özeti"), lines: lines, ids: open.slice(0, 5).map(i => i.id) };
    }

    // Karnesi gosterilmesi gereken haftanin pazar gunu ("yyyy-MM-dd"), yoksa ""
    function weekDue(now, shown) {
        const date = new Date(now), weekday = date.getDay();
        let back;
        if (weekday === 0 && date.getHours() >= 19)
            back = 0;
        else if (weekday >= 1 && weekday <= 3 && date.getHours() >= 5)
            back = -weekday;     // pazar kacirildiysa carsambaya kadar
        else
            return "";
        const key = todo.dayKey(todo.atHour(now, back, 12));
        return key === shown ? "" : key;
    }
    function weekly(sunday) {
        const last = todo.dateOf(sunday);
        const from = todo.atHour(last, -6, 0), to = todo.atHour(last, 1, 0);
        const names = [Dil.t("Pazar"), Dil.t("Pazartesi"), Dil.t("Salı"), Dil.t("Çarşamba"), Dil.t("Perşembe"), Dil.t("Cuma"), Dil.t("Cumartesi")];
        let rounds = 0, minutes = 0, best = "", bestCount = 0;
        for (let i = 6; i >= 0; i--) {
            const at = todo.atHour(last, -i, 12), day = timer.today(at);
            rounds += day.count;
            minutes += day.minutes;
            if (day.count > bestCount) {
                bestCount = day.count;
                best = names[new Date(at).getDay()];
            }
        }
        const finished = todo.doneBetween(from, to);
        const flowers = life.memories.filter(m => m && m.t >= from && m.t < to).length;
        if (rounds === 0 && finished === 0 && flowers === 0)
            return null;
        const lines = [Dil.t("✓ Biten iş: ") + finished,
                       Dil.f("◎ Odak: {n} tur", { n: rounds }) + (rounds ? " (" + spent(minutes) + ")" : "")];
        if (best)
            lines.push(Dil.f("★ En iyi gün: {gun} ({n} tur)", { gun: best, n: bestCount }));
        lines.push(Dil.t("✿ Açan çiçek: ") + flowers);
        const left = todo.pending(to - 1).length;
        if (left > 0)
            lines.push(Dil.t("… Bekleyen iş: ") + left);
        const score = finished + rounds;
        lines.push(pickOne(score >= 15 ? Dil.sozler.karneIyi : score >= 5 ? Dil.sozler.karneOrta : Dil.sozler.karneAz));
        return { kind: "hafta", title: Dil.t("Haftalık karne"), lines: lines, ids: [] };
    }
}
