import QtQuick
import QtTest
import "sozler.js" as Sozler

Rectangle {
    id: base
    width: 384; height: 464
    color: "#26241d"
    MascotLife { id: l }
    MascotReminders { id: r }
    MascotFocus { id: f }
    MascotTodo { id: t }
    MascotReport { id: rep; todo: t; reminders: r; timer: f; life: l }
    TodoTab { id: tt; anchors.fill: parent; anchors.margins: 12; todo: t; visible: false }
    MascotTab { id: mt; anchors.fill: parent; anchors.margins: 12; life: l; visible: false }
    Rectangle {
        id: stage; width: 384; height: 464; color: "#7d6d4a"; visible: false
        MascotScene { id: s; life: l; anchors.right: parent.right; paused: true }
        AlertCard { id: card; anchors.right: parent.right; y: s.y + s.contentHeight + 6; width: 300; visible: !!info }
        SummaryCard { id: sum; todo: t; anchors.right: parent.right; y: s.y + s.contentHeight + 6; width: 300; maxHeight: 464 - y - 4; visible: !!report }
    }
    SignalSpy { id: bitti; target: t; signalName: "finished" }
    SignalSpy { id: odak; target: tt; signalName: "focusOn" }
    SignalSpy { id: tamam; target: sum; signalName: "done" }
    SignalSpy { id: degil; target: sum; signalName: "notYet" }
    SignalSpy { id: kapat; target: sum; signalName: "closed" }
    TestCase {
        name: "liste"; when: windowShown
        // 29 Kasim 2026 Pazar 14:00
        readonly property double t0: new Date(2026, 10, 29, 14, 0).getTime()
        readonly property double saat: 3600000
        function an(g, s, d) { return new Date(2026, 10, g, s, d || 0).getTime(); }
        function shot(name) { wait(200); grabImage(base).save("/tmp/botaniagent-birim/" + name + ".png"); }
        function find(item, test) { if (test(item)) return item; for (const c of item.children) { const x = find(c, test); if (x) return x; } return null; }
        function all(item, test, list) { list = list || []; if (test(item)) list.push(item); for (const c of item.children) all(c, test, list); return list; }
        function click(item) { mouseMove(item, item.width / 2, item.height / 2); mouseClick(item); }
        function init() { t.load(""); l.load("", t0); l.news = []; r.items = []; f.load("", t0); bitti.clear(); }

        function test_01_ekleme_ve_kayit() {
            const a = t.add("  Ekmek   al ", t0, "");
            compare(a.text, "Ekmek al"); compare(a.ask, t0 + saat / 2); compare(a.day, "");
            verify(t.add("EKMEK AL", t0, "").error); verify(t.add("   ", t0, "").error);
            const b = t.add("Fatura", t0, "2026-12-01");
            compare(b.day, "2026-12-01"); compare(b.ask, new Date(2026, 11, 1, 10, 0).getTime()); verify(t.future(b, t0));
            compare(t.add("Bugunki", t0, "2026-11-29").day, ""); compare(t.add("Gecmis", t0, "2026-11-01").day, "");
            compare(t.pending(t0).length, 3);
            t.summaryDay = "2026-11-29"; t.asks = false; t.sound = false; t.changed();
            const kayit = t.save(); t.load(""); compare(t.items.length, 0); t.load(kayit);
            compare(t.items.length, 4); compare(t.asks, false); compare(t.sound, false); compare(t.summaryDay, "2026-11-29");
            compare(t.items[1].day, "2026-12-01");
            ignoreWarning(/okunamadi/); t.load("{bozuk"); compare(t.items.length, 0); compare(t.asks, true);
            for (let i = 0; i < 40; i++) t.add("is " + i, t0, ""); compare(t.items.length, 30);
        }
        function test_02_sorma_kurallari() {
            const a = t.add("Ekmek al", t0, ""), b = t.add("Oda", t0 + 60000, "");
            const dk = 60000;
            compare(t.ask(t0 + 29 * dk), null);                    // erken
            const x = t.ask(t0 + 32 * dk);
            compare(x.id, a.id); compare(t.asking, a.id);
            compare(t.ask(t0 + 10 * saat), null);                  // soru dururken yenisi yok
            t.expire(t.askedAt + 19 * dk); compare(t.asking, a.id);
            t.expire(t.askedAt + 20 * dk); compare(t.asking, 0); compare(t.find(a.id).no, 0);
            compare(t.find(a.id).ask, t.askedAt + 30 * dk);
            compare(t.ask(t.lastAsk + 29 * dk), null);             // iki soru arasi 30 dk
            const y = t.ask(t.lastAsk + 30 * dk); verify(y !== null); compare(y.id, b.id);
            t.notYet(b.id, an(29, 20, 30)); compare(t.asking, 0); compare(t.find(b.id).no, 1);
            compare(t.find(b.id).ask, an(29, 21, 0));
            t.tomorrow(a.id, an(29, 20, 30)); compare(t.find(a.id).ask, an(30, 10));
            verify(t.ask(an(29, 23, 5)) !== null);                 // gece de sorar
            t.notYet(b.id, an(29, 23, 10));
            verify(t.ask(an(30, 3, 0)) !== null);
            t.asking = 0; t.asks = false; compare(t.ask(an(30, 16)), null);
        }
        function test_025_odaktaki_is() {
            const a = t.add("Proje strateji", t0, ""), b = t.add("Ekmek", t0 + 1000, "");
            t.focused = "proje STRATEJİ";
            compare(t.ask(t0 + saat).id, b.id);                    // odaktaki is sorulmaz
            t.asking = 0; t.focused = "";
            compare(t.askAfterFocus("Proje strateji", t0 + saat + 1000).id, a.id);
            compare(t.asking, a.id); compare(t.lastAsk, t0 + saat + 1000);
            t.focused = a.text; compare(t.holdFocused(), a.id); compare(t.asking, 0); compare(t.holdFocused(), 0);
            t.focused = "";
            compare(t.askAfterFocus("listede yok", t0), null);
            t.asks = false; compare(t.askAfterFocus(a.text, t0), null);
        }
        function test_03_bekledikce_dramatik() {
            const a = t.add("Ekmek", t0, "");
            compare(t.tier(t.find(a.id), t0), 0);
            compare(t.tier(t.find(a.id), an(30, 1)), 1);
            compare(t.waitDays(t.find(a.id), t0 + 5 * 86400000), 5); compare(t.tier(t.find(a.id), t0 + 5 * 86400000), 3);
            t.notYet(a.id, t0); t.notYet(a.id, t0); compare(t.tier(t.find(a.id), t0), 2);
            const b = t.add("Ileri", t0, "2026-12-03");
            compare(t.waitDays(t.find(b.id), new Date(2026, 11, 3, 15).getTime()), 0);
            compare(Sozler.soru.length, 4);
        }
        function test_04_bitirme_ve_odul() {
            const a = t.add("Bir", t0, ""), b = t.add("Iki", t0, ""), c = t.add("Ileri", t0, "2026-12-03");
            verify(t.done(a.id, t0)); compare(bitti.count, 1); compare(bitti.signalArguments[0][1], false);
            verify(t.done(b.id, t0)); compare(bitti.signalArguments[1][1], true);   // ileri tarihli is listeyi acik tutmaz
            verify(!t.done(99, t0)); compare(t.doneOn(t0), 2); compare(t.items.length, 1);
            l.growth = 0; for (let i = 0; i < 9; i++) l.taskDone(t0); compare(l.growth, 60);
            l.taskDone(t0 + 86400000); compare(l.growth, 70);
            verify(!l.listCleared(t0, 1, 0)); verify(!l.listCleared(t0, 2, 0.9));
            verify(l.listCleared(t0, 2, 0.1)); verify(l.rareNext); verify(!l.listCleared(t0, 5, 0.1));
            l.growth = l.goal; l.harvest(t0);
            verify(l.tint === 6 || l.tint === 7, l.tint); verify(!l.rareNext);
            compare(l.seen.join(), "fiyonk"); compare(l.worn.join(), "fiyonk"); compare(l.headItem, "fiyonk");
            verify(l.news.some(n => n.indexOf("Fiyonk") >= 0));
            l.growth = l.goal; l.harvest(t0); verify(l.tint < 6, l.tint); verify(l.flowerText(1, t0).indexOf("nadir") >= 0, l.flowerText(1, t0));
            const kayit = l.save(); l.load(kayit, t0); compare(l.garden.length, 2); compare(l.worn.join(), "fiyonk");
        }
        function test_05_oduller_ve_eski_bahce() {
            l.load(JSON.stringify({ born: t0, lastSeen: t0, garden: "012345012345012345012345012345" }), t0);
            compare(l.seen.length, 5); verify(l.worn.indexOf("gozluk") >= 0 && l.worn.indexOf("atki") >= 0);
            compare(l.headItem, "tac"); compare(l.worn.length, 3);
            l.toggleWorn("sapka"); compare(l.headItem, "sapka"); compare(l.worn.length, 3);
            l.toggleWorn("sapka"); compare(l.headItem, ""); compare(l.worn.length, 2);
            l.news = []; const kayit = l.save(); l.load(kayit, t0); compare(l.headItem, ""); compare(l.worn.length, 2);
            verify(!l.news.some(n => n.indexOf("Yeni ödül") >= 0));
            l.load(JSON.stringify({ born: t0, garden: "", worn: ["tac"], seen: ["tac", "yok"] }), t0); compare(l.worn.join(), "tac");
        }
        function test_06_ozet_ve_karne() {
            compare(rep.daily(t0), null);
            f.days = { "2026-11-28": [3, 75] }; t.doneAt = [an(28, 12)];
            r.addAt(an(29, 19), "", "Prova", t0); r.addAt(an(30, 19), "", "Yarinki", t0);
            for (let i = 0; i < 7; i++) t.add("is " + i, t0 - 86400000 + i, "");
            t.add("ileri", t0, "2026-12-05");
            const d = rep.daily(t0);
            compare(d.lines[0], "Dün: 3 odak turu (1 sa 15 dk), 1 iş bitti");
            compare(d.lines[1], "⏰ 19:00 Prova"); compare(d.lines.length, 3); verify(d.lines[2].indexOf("7 iş") >= 0); compare(d.ids.length, 5);
            compare(rep.weekDue(an(29, 18, 59), ""), "");
            compare(rep.weekDue(an(29, 19), ""), "2026-11-29"); compare(rep.weekDue(an(29, 20), "2026-11-29"), "");
            compare(rep.weekDue(an(30, 9), ""), "2026-11-29"); compare(rep.weekDue(an(30, 4), ""), "");
            compare(rep.weekDue(new Date(2026, 11, 3, 12).getTime(), ""), "");
            f.days = { "2026-11-23": [1, 25], "2026-11-26": [4, 100], "2026-11-22": [9, 200] };
            t.doneAt = [an(22, 23), an(23, 0), an(29, 23, 59), an(30, 0)];
            l.memories = [{ t: an(25, 12), s: "", p: 0 }, null, { t: an(10, 12), s: "", p: 0 }];
            const w = rep.weekly("2026-11-29");
            compare(w.lines[0], "✓ Biten iş: 2"); compare(w.lines[1], "◎ Odak: 5 tur (2 sa 5 dk)");
            compare(w.lines[2], "★ En iyi gün: Perşembe (4 tur)"); compare(w.lines[3], "✿ Açan çiçek: 1");
            t.load(""); f.days = ({}); l.memories = []; compare(rep.weekly("2026-11-29"), null);
        }
        function test_07_odak() {
            f.focusOn("Ekmek", t0); verify(f.working); compare(f.task, "Ekmek");
            f.focusOn("Oda", t0 + 60000); verify(f.working); compare(f.task, "Oda"); compare(f.endsAt, t0 + 25 * 60000);
            f.pause(t0 + 120000); f.focusOn("Yine", t0 + 180000); verify(f.working);
            f.skip(t0 + 200000); f.focusOn("Molada", t0 + 210000); compare(f.phase, "kisa"); compare(f.task, "Molada");
        }
        function test_08_sekme() {
            tt.now = t0; tt.visible = true;
            shot("l0-bos");
            const alan = find(tt, i => i.placeholder !== undefined);
            alan.text = "Davul teli al"; tt.submit(); compare(t.items.length, 1); compare(alan.text, "");
            tt.submit(); verify(tt.error !== "");
            t.add("Odayı topla ve çöpü çıkar, sonra da faturaları dosyala", t0 - 3 * 86400000, "");
            t.notYet(2, t0); t.add("Faturayı öde", t0, "2026-12-01");
            shot("l1-liste");
            const odakDugme = all(tt, i => i.sign === "◎")[0]; click(odakDugme); compare(odak.count, 1); compare(odak.signalArguments[0][0], "Davul teli al");
            const tik = all(tt, i => i.sign === "✓")[0]; click(tik); compare(t.items.length, 2); compare(bitti.count, 1);
            wait(100); click(all(tt, i => i.sign === "✕")[0]); compare(t.items.length, 1);
            const ayar = all(tt, i => i.checked !== undefined && i.label !== undefined);
            click(ayar[0]); compare(t.asks, false); click(ayar[1]); compare(t.sound, false);
            tt.visible = false;
        }
        function test_09_kartlar_ve_maskot() {
            l.load(JSON.stringify({ born: t0, lastSeen: t0, garden: "0123456701" }), t0);
            stage.visible = true;
            for (let i = 0; i < 6; i++) t.add("Yapılacak iş numara " + i, t0 - i * 86400000, "");
            f.days = { "2026-11-28": [3, 75] }; r.addAt(an(29, 19), "", "Prova", t0);
            sum.report = rep.daily(t0); compare(sum.rows.length, 5);
            s.question = 0; shot("l2-ozet");
            const ev = all(sum, i => i.label === "✓" && i.visible); const hayir = all(sum, i => i.label === "✗" && i.visible);
            compare(ev.length, 5); click(ev[0]); compare(tamam.count, 1); t.done(tamam.signalArguments[0][0], t0); compare(sum.rows.length, 4);
            wait(100); click(all(sum, i => i.label === "✗" && i.visible)[0]); compare(degil.count, 1); compare(sum.rows.length, 3);
            click(find(sum, i => i.label === "Kapat")); compare(kapat.count, 1);
            sum.report = null; s.question = -1;
            card.info = { todo: 1, title: "Dram yapmak istemiyorum ama… DRAM! Bu başlık iki satıra sığar.", body: "Odayı topla",
                          buttons: [{ id: "yaptim", label: "✓ Yaptım" }, { id: "degil", label: "✗ Henüz değil" }, { id: "yarin", label: "Yarın sor" }, { id: "vazgec", label: "Vazgeçtim" }] };
            const dugmeler = () => all(card, i => i.primary !== undefined && i.label !== undefined);
            wait(100); for (const b of dugmeler()) verify(b.mapToItem(card, b.width, b.height).x <= card.width - 8, b.label);
            for (let q = 0; q < 4; q++) { s.question = q; s.frame = 4; shot("l3-soru" + q); compare(s.mood, q >= 2 ? "darildi" : "soru"); }
            card.info = null; s.question = -1; s.celebrating = true; s.frame = 6; compare(s.mood, "kutlama"); shot("l4-kutlama");
            s.celebrating = false; s.alarm = true; s.question = 2; compare(s.mood, "alarm"); s.alarm = false; s.question = -1;
            s.festive; for (const takim of [["fiyonk", "gozluk", "atki"], ["sapka", "gozluk"], ["tac", "atki"]]) {
                l.worn = takim; l.festiveAllowed = false; s.forced = "bekle"; s.frame = 3; shot("l5-" + takim[0]);
            }
            s.forced = ""; l.worn = ["tac", "gozluk"]; l.festiveAllowed = true; s.today = new Date(2026, 11, 10).getTime(); s.forced = "dans"; shot("l6-bere");
            s.forced = ""; stage.visible = false;
            mt.now = t0; l.load(JSON.stringify({ born: t0, lastSeen: t0, garden: "01234" }), t0); mt.visible = true; shot("l7-maskot");
            const takilar = all(mt, i => i.unlocked !== undefined && i.ach === undefined); compare(takilar.length, 8); compare(takilar.filter(b => b.visible).length, 8); compare(takilar.filter(b => b.unlocked).length, 2);
            click(takilar[0]); compare(l.headItem, ""); click(takilar[0]); compare(l.headItem, "fiyonk");
            click(takilar[7]); compare(l.headItem, "fiyonk");
            mt.visible = false;
        }
        function test_10_kiyafet_ve_basarim_odulu() {
            const t0 = Date.now(); l.load(JSON.stringify({ born: t0, lastSeen: t0, garden: "0" }), t0);
            compare(l.occasion(new Date(2026, 9, 25, 12).getTime()), "cadi"); compare(l.occasion(new Date(2026, 10, 1, 12).getTime()), "cadi");
            compare(l.occasion(new Date(2026, 10, 2, 12).getTime()), ""); compare(l.occasion(new Date(2026, 11, 5, 12).getTime()), "yilbasi");
            compare(l.occasion(new Date(2026, 9, 19, 12).getTime()), ""); l.allowFestive(false); compare(l.occasion(new Date(2026, 9, 25, 12).getTime()), ""); l.allowFestive(true);
            compare(l.grantAch("ilk-odak"), "Odak bandı"); compare(l.grantAch("ilk-odak"), ""); compare(l.headItem, "bant");
            compare(l.grantAch("seri-7"), "Alev tacı"); compare(l.headItem, "ates"); verify(!l.worn.includes("bant"));
            compare(l.grantAch("yok"), "");
            l.load(JSON.stringify({ born: t0, lastSeen: t0, garden: "0", seen: ["fiyonk", "ates", "bilinmeyen"], worn: ["ates"] }), t0);
            compare(l.headItem, "ates"); verify(!l.seen.includes("bilinmeyen"));
            l.load("", t0);
        }
        function test_11_donemsel_ve_konami() {
            const t0 = Date.now(); l.load(JSON.stringify({ born: t0, lastSeen: t0, garden: "0", seen: ["fiyonk"] }), t0);
            const d = (m, g) => new Date(2026, m - 1, g, 12).getTime();
            compare(l.periodic(d(3, 19)), "kis"); compare(l.periodic(d(3, 20)), "bahar"); compare(l.periodic(d(6, 20)), "bahar");
            compare(l.periodic(d(6, 21)), "yaz"); compare(l.periodic(d(9, 22)), "yaz"); compare(l.periodic(d(9, 23)), "sonbahar");
            compare(l.periodic(d(10, 19)), "sonbahar"); compare(l.periodic(d(11, 1)), ""); compare(l.periodic(d(11, 2)), "sonbahar");
            compare(l.periodic(d(12, 1)), ""); compare(l.periodic(d(1, 7)), ""); compare(l.periodic(d(1, 8)), "kis"); compare(l.periodic(d(2, 14)), "kis");
            l.allowFestive(false); compare(l.periodic(d(7, 1)), ""); l.allowFestive(true);
            compare(l.grantAch("konami"), "Mario şapkası + Link şapkası"); compare(l.headItem, "link"); verify(l.seen.includes("mario"));
            l.wear("mario"); compare(l.headItem, "mario"); compare(l.grantAch("konami"), "");
            l.load("", t0);
        }
        function test_12_epona() {
            const t0 = Date.now(); l.load(JSON.stringify({ born: t0, lastSeen: t0, garden: "0" }), t0);
            l.song = "Koji Kondo – Epona's Song"; let n = 0;
            for (let i = 0; i < 300; i++) if (Sozler.eponaCalar.indexOf(l.greet({ music: true, artist: "Koji Kondo" }, t0 + i * 3600000 * 5)) >= 0) n++;
            verify(n > 80, "epona tepkisi: " + n);
            l.song = "Baska - Sarki"; n = 0;
            for (let i = 0; i < 300; i++) if (Sozler.eponaCalar.indexOf(l.greet({ music: true, artist: "Baska" }, t0 + i * 3600000 * 5)) >= 0) n++;
            compare(n, 0); l.song = ""; l.load("", t0);
        }
        function test_13_ozel_gunler() {
            const t0 = Date.now(); l.load(JSON.stringify({ born: t0, lastSeen: t0, garden: "0" }), t0);
            const d = (m, g) => new Date(2026, m - 1, g, 12).getTime();
            compare(l.specialDay(d(2, 21)), "ozelZelda"); compare(l.specialDay(d(3, 14)), "ozelPi"); compare(l.specialDay(d(4, 1)), "ozelNisan");
            compare(l.specialDay(d(5, 4)), "ozelYildiz"); compare(l.specialDay(d(6, 21)), "ozelMuzik"); compare(l.specialDay(d(6, 22)), "");
            let n = 0;
            for (let i = 0; i < 200; i++) if (Sozler.ozelYildiz.indexOf(l.greet({}, d(5, 4) + i * 3600000 * 24 * 365)) >= 0) n++;
            l.load("", t0);
        }
    }
}
