import QtQuick
import QtTest
import "sozler.js" as Sozler

Rectangle {
    id: base
    width: 384; height: 464
    color: "#26241d"
    readonly property double t0: new Date(2026, 10, 29, 14, 0).getTime()
    MascotLife { id: l }
    MascotReminders { id: r }
    MascotFocus { id: f }
    ReminderTab { id: rt; anchors.fill: parent; anchors.margins: 12; reminders: r; visible: false }
    FocusTab { id: ft; anchors.fill: parent; anchors.margins: 12; timer: f; visible: false }
    MascotTab { id: mt; anchors.fill: parent; anchors.margins: 12; life: l; visible: false }
    Rectangle {
        id: stage; width: 384; height: 330; color: "#7d6d4a"; visible: false
        FocusPill { id: pill; timer: f; anchors.right: parent.right; visible: false }
        MascotScene { id: s; life: l; anchors.right: parent.right; y: 46; paused: true }
        AlertCard { id: card; anchors.right: parent.right; y: s.y + s.contentHeight + 6; visible: !!info }
    }
    SignalSpy { id: escaped; target: rt; signalName: "escaped" }
    SignalSpy { id: opened; target: pill; signalName: "opened" }
    SignalSpy { id: acted; target: pill; signalName: "acted" }
    SignalSpy { id: chosen; target: card; signalName: "chosen" }
    SignalSpy { id: edit; target: mt; signalName: "editLines" }
    TestCase {
        name: "arayuz"; when: windowShown
        function shot(name) { wait(200); grabImage(base).save("/tmp/botanigochi-birim/" + name + ".png"); }
        function find(item, test) {
            if (test(item)) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; i++) { const x = find(kids[i], test); if (x) return x; }
            return null;
        }
        function button(root, label) { return find(root, i => i.label === label && i.visible && i.clicked !== undefined); }
        function press(item) { verify(!!item, "oge yok"); mouseMove(item, item.width / 2, item.height / 2); mouseClick(item); }

        function test_1_hatirlatma() {
            rt.visible = true; r.load(""); shot("a1-bos");
            rt.focusField(); for (const c of "20 dk cay") keyClick(c);
            verify(!!rt.preview && !rt.preview.error); shot("a2-onizleme");
            keyClick(Qt.Key_Return); compare(r.items.length, 1); compare(r.items[0].text, "cay");
            for (const c of "prova") keyClick(c); keyClick(Qt.Key_Return); compare(r.items.length, 1); verify(rt.error !== ""); shot("a3-hata");
            press(button(rt, "30 dk")); keyClick(Qt.Key_Return); compare(r.items.length, 2); compare(r.items[1].text, "prova");
            r.add("her gün 22:00 su iç", Date.now()); r.add("25.12 18:00 Baran'a yılbaşı hediyesi almayı kesinlikle unutma, mağaza erken kapanıyor", Date.now());
            wait(100); shot("a4-liste");
            const del = find(rt, i => i.text === "✕"); verify(!!del); const n = r.items.length; press(del.parent); compare(r.items.length, n - 1);
            keyClick(Qt.Key_Escape); compare(escaped.count, 1);
            rt.visible = false;
        }
        function test_2_odak() {
            ft.visible = true; f.load("", Date.now()); f.load('{"days":{"2026-11-26":[2,50],"2026-11-28":[5,125]}}', Date.now()); shot("b1-bosta");
            press(button(ft.contentItem, "Başlat")); verify(f.working); f.tick(Date.now() + 5 * 60000); shot("b2-calisiyor");
            press(button(ft.contentItem, "Duraklat")); verify(!f.running);
            press(button(ft.contentItem, "Devam et")); verify(f.running);
            press(button(ft.contentItem, "Molaya geç")); compare(f.phase, "kisa");
            press(button(ft.contentItem, "Bitir")); compare(f.phase, "");
            ft.contentY = ft.contentHeight - ft.height; shot("b3-ayarlar");
            const sw = find(ft.contentItem, i => i.label === "Çalışırken bildirimleri sustur"); press(sw); compare(f.quiet, true); press(sw); compare(f.quiet, false);
            const step = find(ft.contentItem, i => i.label === "Çalışma" && i.step !== undefined); step.step(1); compare(f.work, 30);
            for (let i = 0; i < 12; i++) step.step(-1); compare(f.work, 1); step.step(1); compare(f.work, 2); f.setValue("work", 5); step.step(1); compare(f.work, 10);
            ft.visible = false;
        }
        function test_3_maskot_sekmesi() {
            mt.visible = true; l.load("", Date.now()); l.readCustom("# yorum\n\n Ah be Baran... \nSanatçı favori grubum!\n"); compare(l.custom.length, 2);
            l.minutes = 300; l.growth = 66;
            const field = find(mt, i => i.placeholder === "Bir isim ver, Enter'a bas"); field.focusField();
            for (const c of "Pikse") keyClick(c); keyClick(Qt.Key_Return); compare(l.name, "Pikse"); shot("c1-maskot");
            const k0 = find(mt, i => i.contentY !== undefined && i.positionViewAtEnd === undefined && i.visible); const eb = button(mt, "Sözlerimi düzenle"); k0.contentY = Math.max(0, eb.mapToItem(k0.contentItem, 0, 0).y - 40); wait(100); press(eb); compare(edit.count, 1); k0.contentY = 0; verify(!!button(mt, "Öğrendiklerini düzenle"));
            const og = find(mt, i => i.label === "Sohbetten kendiliğinden söz öğrensin"); compare(l.learn, true); const kaydir = find(mt, i => i.contentY !== undefined && i.positionViewAtEnd === undefined && i.visible); kaydir.contentY = kaydir.contentHeight - kaydir.height; wait(100); press(og); compare(l.learn, false); shot("c2-alt"); kaydir.contentY = 0;
            const kapali = l.save(); l.learn = true; l.load(kapali, Date.now()); compare(l.learn, false); l.allowLearning(true);
            l.load('{"born":1}', Date.now()); compare(l.learn, true); l.load(kayitIsim(), Date.now());
            const kayit = l.save(); l.name = ""; l.load(kayit, Date.now()); compare(l.name, "Pikse");
            mt.visible = false;
        }
        function kayitIsim() { return '{"born":' + Date.now() + ',"name":"Pikse","minutes":300,"growth":66}'; }
        function test_4_sahne_durumlari() {
            stage.visible = true; l.load("", t0); l.news = []; l.garden = ""; l.growth = 100; l.name = "";
            mouseMove(base, 3, 400); f.load("", t0);
            f.start(Date.now()); pill.visible = true; s.focusMode = "calisma"; compare(s.mood, "odak");
            for (let i = 0; i < 6; i++) s.tick(); shot("d1-odak");
            s.sleepy = true; compare(s.mood, "odak");
            mouseMove(s, 150, 90); tryCompare(s, "hovered", true); console.log("odak sozu:", s.greeting); shot("d2-odak-fare"); mouseMove(base, 3, 400);
            press(pill.children.length ? pill : null); compare(opened.count, 1);
            s.focusMode = "mola"; compare(s.mood, "bekle");
            for (let i = 0; i < 200; i++) verify(["kahve", "esne", "yuru", "zipla", "sula"].includes(s.choose()));
            s.focusMode = ""; pill.visible = false; f.stop();
            s.batteryLevel = 14; compare(s.mood, "yorgun"); s.tick(); shot("d3-pil");
            mouseMove(s, 150, 90); tryCompare(s, "hovered", true); verify(s.greeting.indexOf("14") >= 0 || s.greeting.indexOf("Enerji") >= 0, s.greeting); mouseMove(base, 3, 400);
            s.batteryLevel = -1;
            s.alarm = true; compare(s.mood, "alarm"); l.news = ["haber"]; s.tick();
            card.info = { title: "Hatırlatma", body: "Provaya çık, kablo almayı unutma", buttons: [{ id: "tamam", label: "Tamam" }, { id: "10", label: "10 dk sonra" }, { id: "60", label: "1 saat sonra" }] };
            shot("d4-alarm");
            mouseMove(s, 150, 90); tryCompare(s, "hovered", true); compare(s.greeting, ""); compare(l.news.length, 1); mouseMove(base, 3, 400);
            press(button(card, "10 dk sonra")); compare(chosen.signalArguments[0][0], "10");
            card.info = null; s.alarm = false; l.news = [];
        }
        function test_5_yilbasi_ve_hatira() {
            stage.visible = true; mouseMove(base, 3, 400); l.load("", t0); l.news = []; l.garden = ""; l.name = "";
            const aralik = new Date(2026, 11, 20, 14, 0).getTime();
            verify(!l.festiveDay(t0)); verify(l.festiveDay(aralik)); verify(l.festiveDay(new Date(2027, 0, 7).getTime())); verify(!l.festiveDay(new Date(2027, 0, 8).getTime()));
            s.today = aralik; compare(s.festive, true); l.growth = 70;
            s.begin("bekle"); shot("e1-bere");
            s.focusMode = "calisma"; shot("e2-bere-odak"); s.focusMode = "";
            s.music = true; shot("e3-bere-dans"); s.music = false;
            s.sleepy = true; s.tick(); s.sleepy = true; shot("e4-bere-uyku"); s.sleepy = false;
            mouseMove(s, 150, 90); tryCompare(s, "hovered", true); s.today = aralik; shot("e5-bere-selam"); mouseMove(base, 3, 400);
            l.allowFestive(false); compare(s.festive, false); l.allowFestive(true); s.today = t0; compare(s.festive, false);
            // Cicek hatirasi: sarki ve odak turu kaydedilir
            l.song = "Sanatçı – Şarkı"; l.focusDone(); l.focusDone(); compare(l.growth, 90); l.growth = 120; l.harvest(t0);
            l.song = ""; l.growth = 360; l.harvest(t0 + 86400000);
            compare(l.memories.length, 2); compare(l.memories[0].p, 2); compare(l.memories[1].p, 0);
            const kayit = l.save(); l.load(kayit, t0 + 86400000); compare(l.memories.length, 2); compare(l.memories[0].s, "Sanatçı – Şarkı");
            l.load('{"born":1,"garden":"012","memories":[{"t":' + t0 + ',"s":"x","p":1}]}', t0); compare(l.memories.length, 3); compare(l.memories[0], null); compare(l.memories[2].s, "x");
            verify(l.flowerText(0, t0).indexOf("kaydedilmemiş") > 0);
            l.load(kayit, t0 + 86400000); l.news = [];
            // En yeni cicek ikinci siradadir (sagdan sola)
            mouseMove(s, 183, 124); tryCompare(s, "flowerIndex", 0); verify(s.greeting.indexOf("Sanatçı") > 0, s.greeting); console.log(JSON.stringify(s.greeting)); shot("e6-hatira");
            mouseMove(s, 160, 124); tryCompare(s, "flowerIndex", 1); verify(s.greeting.startsWith("2. " + l.species[1].ad), s.greeting);
            mouseMove(s, 60, 124); tryCompare(s, "flowerIndex", -1); compare(s.greeting, l.summary(Date.now())); mouseMove(base, 3, 400);
        }
        function test_6_sozler() {
            l.load("", t0); l.news = []; l.garden = "012"; l.name = "Pikse"; l.minutes = 700; l.session = 150;
            l.readCustom("Ah be Baran...\nBen {isim}, {gun}. gün");
            const ctx = { unread: false, thinking: false, music: true, asleep: false, focus: "", clock: "12:00", battery: -1, next: "yarın 10:00 diş" };
            const seen = {}; let custom = 0;
            const aralik = new Date(2026, 11, 20, 14, 0).getTime();
            for (let i = 0; i < 2000; i++) {
                const line = l.greet(ctx, aralik + i * 3600000);
                verify(line.length > 0 && line.indexOf("{") < 0 && line.indexOf("undefined") < 0, line);
                seen[line] = true; if (line === "Ah be Baran..." || line.startsWith("Ben Pikse, ")) custom++;
            }
            console.log("farkli:", Object.keys(seen).length, "kendi sozlerin orani %", Math.round(custom / 20));
            verify(custom > 40); verify(!!seen["Sıradaki: yarın 10:00 diş"]); verify(!!seen["Beremi beğendin mi?"]); verify(!!seen["Pikse hizmetinde!"]);
            for (const odak of ["calisma", "mola", "duraklat"]) for (let i = 0; i < 40; i++) { const line = l.greet(Object.assign({}, ctx, { focus: odak }), t0); verify(line.indexOf("{") < 0, line); }
            for (let i = 0; i < 20; i++) { const line = l.greet(Object.assign({}, ctx, { battery: 7 }), t0); verify(line.indexOf("{") < 0 && line.indexOf("-1") < 0, line); }
            l.charged(); compare(l.news.length, 1);
        }
    }
}
