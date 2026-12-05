import QtQuick
import QtTest
import "sozler.js" as Sozler
import "turler.js" as Turler

Rectangle {
    id: base
    width: 384; height: 198
    color: "#7d6d4a"
    MascotLife { id: l }
    MascotScene { id: s; life: l; anchors.right: parent.right; anchors.top: parent.top; paused: true }
    SignalSpy { id: spy; target: s; signalName: "clicked" }
    TestCase {
        name: "canli"; when: windowShown
        readonly property double t0: new Date(2026, 10, 29, 14, 0).getTime()
        function shot(name) { s.tick(); wait(120); grabImage(base).save("/tmp/botaniagent-birim/" + name + ".png"); }
        function away() { mouseMove(base, 3, 3); tryCompare(s, "hovered", false); }
        function over() { mouseMove(s, 150, 90); tryCompare(s, "hovered", true); }
        function reset() { l.load("", t0); l.news = []; l.growth = 0; l.garden = ""; }

        function test_01_ilk_tanisma_ve_kayit() {
            l.load("", t0);
            compare(l.born, t0); compare(l.news.length, 1); compare(l.goal, 120); compare(l.stage, 0);
            for (let i = 1; i <= 50; i++) l.minute(t0 + i * 60000);
            compare(l.minutes, 50); compare(l.growth, 50); compare(l.stage, 2);
            const kayit = l.save();
            l.minutes = 0; l.growth = 0; l.born = 5;
            l.load(kayit, t0 + 51 * 60000);
            compare(l.minutes, 50); compare(l.growth, 50); compare(l.born, t0); compare(l.news.length, 1);
        }
        function test_02_bozuk_kayit() {
            for (const kotu of ["{bozuk", "null", "[]", '{"minutes":-4,"garden":"9x12","tint":99,"news":[1,"a"]}']) {
                l.load(kotu, t0);
                compare(l.minutes, 0); verify(l.tint >= 0 && l.tint < 6); verify(/^[0-5]*$/.test(l.garden));
            }
        }
        function test_03_yokluk_ve_kutlama() {
            reset();
            l.load(l.save(), t0 + 4 * 86400000);
            compare(l.news.length, 1); console.log("donus:", l.news[0]);
            reset(); l.born = t0 - 6 * 86400000 + 0; l.lastSeen = t0 - 86400000;
            l.minute(t0); compare(l.days(t0), 7); compare(l.news.length, 1); console.log("gun:", l.news[0]);
            l.minute(t0 + 60000); compare(l.news.length, 1);
            reset(); l.minutes = 599; l.minute(t0 + 60000); console.log("saat:", l.news[0]); compare(l.news.length, 1);
        }
        function test_04_bakim() {
            reset(); l.lastCare = 0;
            compare(l.care(t0), true); compare(l.growth, 5);
            compare(l.care(t0 + 60000), false); compare(l.growth, 5);
            compare(l.care(t0 + 31 * 60000), true); compare(l.growth, 10);
        }
        function test_05_hasat() {
            reset(); l.tint = 1; s.touch(); away();
            l.growth = 119; compare(l.ripe, false); l.minute(t0); compare(l.ripe, true); compare(l.stage, 4);
            l.minute(t0); compare(l.growth, 121);
            compare(s.mood, "hasat");
            for (let i = 0; i < 5; i++) s.tick(); shot("05a");
            // Odak yokken uzerine gelmek toplamayi bozmaz
            const adimda = s.harvestStep; verify(adimda >= 5);
            over(); compare(s.mood, "hasat"); compare(s.harvestStep, adimda); verify(s.speech !== "" && s.speech.indexOf("{") < 0, s.speech);
            s.tick(); compare(s.harvestStep, adimda + 1); away(); compare(s.harvestStep, adimda + 1);
            for (let i = 0; i < 18; i++) s.tick(); shot("05b");
            for (let i = 0; i < 30 && l.garden === ""; i++) s.tick();
            compare(l.garden, "1"); compare(l.growth, 1); compare(l.goal, 360); verify(l.tint !== 1);
            compare(l.news.length, 2); verify(l.news[1].indexOf("Fiyonk") >= 0); compare(s.mood === "hasat", false);
            wait(300); grabImage(base).save("/tmp/botaniagent-birim/05c.png");
            over(); compare(s.greeting, Sozler.ilkHasat); compare(l.news.length, 1); away();
        }
        function test_055_fare_ustunde_toplar() {
            reset(); l.growth = 120; away(); over();
            compare(s.mood, "hasat");
            for (let i = 0; i < 45 && l.garden === ""; i++) s.tick();
            compare(l.flowers, 1); compare(s.mood, "selam"); verify(s.greeting !== "" && s.greeting.indexOf("{") < 0, s.greeting); away();
        }
        function test_056_odakta_acan() {
            reset(); l.growth = 120; l.worked("Proje stratejisi"); compare(l.jobs.length, 0);
            s.focusMode = "calisma"; compare(s.mood, "odak"); over(); compare(s.mood, "selam");
            verify(s.greeting.indexOf("{") < 0, s.greeting); s.tick(); compare(l.garden, "");
            for (let i = 0; i < 60; i++) { const x = l.greet({ focus: "calisma" }, t0); verify(x.indexOf("{") < 0 && Sozler.odak.indexOf(x) < 0, x); }
            away(); s.focusMode = ""; compare(s.mood, "hasat");
        }
        function test_057_hatira_ve_cicek_sozleri() {
            reset(); l.worked("Proje stratejisi"); l.minute(t0, { focus: true, task: "Kurgu" }); l.taskDone(t0, "Ekmek al");
            compare(l.jobs.join("|"), "Proje stratejisi|Kurgu|Ekmek al"); l.worked("Kurgu"); compare(l.jobs.join("|"), "Proje stratejisi|Ekmek al|Kurgu");
            l.song = "Sanatçı"; l.focusDone(); l.growth = l.goal; l.harvest(t0);
            compare(l.jobs.length, 0); compare(l.memories[0].j.length, 3); compare(l.lastMuse, 0);
            const kayit = l.save(); l.load(kayit, t0 + 60000); compare(l.memories[0].j[2], "Kurgu"); compare(l.lastMuse, t0 + 60000);
            verify(l.flowerText(0, t0).indexOf("Kurgu") > 0, l.flowerText(0, t0));
            const h = l.stories(0, t0 + 5 * 60000); verify(h.some(x => x.indexOf("Kurgu") >= 0)); verify(h.some(x => x.indexOf("Sanatçı") >= 0)); verify(h.some(x => x.indexOf("az önce") >= 0));
            l.song = ""; l.garden += "6"; l.memories = l.memories.concat([null]);
            for (const x of l.stories(0, t0 + 86400000).concat(l.stories(1, t0))) verify(x.indexOf("{") < 0 && x.indexOf("undefined") < 0, x);
            l.garden = "0"; l.memories = l.memories.slice(0, 1);
            for (let i = 0; i < 600; i++) {
                if (i === 200) l.growth = l.goal; if (i === 400) { l.growth = 10; l.garden = ""; l.memories = []; }
                const x = l.musing(t0 + (i % 3) * 86400000); verify(x !== "" && x.indexOf("{") < 0 && x.indexOf("undefined") < 0, x);
            }
        }
        function test_0575_turler() {
            const ids = {};
            for (const tur of Turler.liste) {
                verify(!ids[tur.id], tur.id); ids[tur.id] = true; verify(tur.sozler.length >= 5, tur.id);
                verify(["sade", "nota", "odak", "gece", "nadir"].includes(tur.aile));
                for (const x of tur.sozler.concat([tur.ad, tur.anlam])) verify(x.indexOf("{") < 0, x);
            }
            reset();
            for (let i = 0; i < 24; i++) { l.tint = i % 6; l.growth = l.goal; l.harvest(t0 + i * 86400000); }
            compare(l.species.length, 24); verify(l.species.every(x => x.aile === "sade"));
            compare(new Set(l.species.slice(0, 12).map(x => x.id)).size, 12);
            compare(new Set(l.species.map(x => x.id)).size, 12);
            l.tint = 6; l.growth = l.goal; const beklenen = l.potSpecies().id; l.harvest(t0); compare(l.species[24].id, beklenen); compare(l.species[24].aile, "nadir");
            l.tint = 0; l.mix = { n: 100, m: 90, f: 0, g: 0 }; l.growth = l.goal; l.harvest(t0); compare(l.species[25].aile, "nota");
            const once = l.species.map(x => x.id).join(); l.load(l.save(), t0); compare(l.species.map(x => x.id).join(), once);
            // Turu yazilmamis eski kayit
            l.load(JSON.stringify({ born: t0, lastSeen: t0, garden: "012", memories: [{ t: t0, k: "gece" }, { t: t0 }] }), t0);
            compare(l.species.length, 3); compare(l.species[1].aile, "gece"); verify(l.memories[2].u !== ""); compare(l.seenAt, t0);
        }
        function test_0576_sureler_ve_paylar() {
            reset(); l.name = ""; l.custom = []; l.session = 0; l.festiveAllowed = false;
            l.garden = "01"; l.memories = [null, null]; l.growth = l.goal; l.harvest(t0); l.news = [];
            compare(l.seenAt, 0); compare(l.phase(t0 + 86400000), "yeni");
            verify(l.musePhase(t0 + 14 * 60000) === "yeni" && l.musePhase(t0 + 60 * 60000) === "taze" && l.musePhase(t0 + 200 * 60000) === "olagan");
            const g = t0 + 3600000; l.greet({ focus: "calisma" }, g); compare(l.seenAt, 0);
            l.witness(g); compare(l.seenAt, g); l.witness(g + 60000); compare(l.seenAt, g);
            compare(l.phase(g + 14 * 60000), "yeni"); compare(l.phase(g + 16 * 60000), "taze");
            compare(l.phase(g + 134 * 60000), "taze"); compare(l.phase(g + 136 * 60000), "olagan");
            l.lastMuse = g; verify(!l.museDue(g + 19 * 60000));
            l.lastMuse = g + 30 * 60000; verify(!l.museDue(g + 69 * 60000)); verify(l.museDue(g + 70 * 60000));
            l.lastMuse = g + 200 * 60000; verify(!l.museDue(g + 289 * 60000)); verify(l.museDue(g + 290 * 60000));
            for (const [an, pay] of [[g + 60000, 0.5], [g + 30 * 60000, 0.25], [g + 200 * 60000, 0.2]]) {
                const duz = new Set();
                const d = new Date(an), saat = d.getHours(), gun = d.getDay();
                const listeler = [Sozler.genel, Sozler.mizah, Sozler.beraber, Sozler.kepler, Sozler.gybe, Sozler.gizli, Sozler.bahar, Sozler.yaz, Sozler.sonbahar, Sozler.kis, Sozler.epona, Sozler.eponaCalar, Sozler.ozelZelda, Sozler.ozelPi, Sozler.ozelNisan, Sozler.ozelYildiz, Sozler.ozelMuzik, Sozler.ozelSevgililer, Sozler.ozelKadin, Sozler.ozelDunya, Sozler.ozelCocuk, Sozler.ozelEmek, Sozler.ozelGenclik, Sozler.ozelZafer, Sozler.ozelCumhuriyet, Sozler.molaOneri, Sozler.gece3, Sozler.cadi, Sozler.yilbasi,
                    saat >= 5 && saat < 11 ? Sozler.sabah : saat >= 11 && saat < 18 ? Sozler.gunduz : saat >= 18 ? Sozler.aksam : Sozler.gece,
                    gun === 1 ? Sozler.pazartesi : gun === 5 ? Sozler.cuma : gun === 0 || gun === 6 ? Sozler.haftasonu : []];
                for (const liste of listeler) for (const x of liste) duz.add(l.fill(x, an));
                let cicek = 0; const farkli = new Set();
                for (let i = 0; i < 3000; i++) { const x = l.greet({ focus: "" }, an); verify(x.indexOf("{") < 0 && x.indexOf("undefined") < 0, x); if (!duz.has(x)) { cicek++; farkli.add(x); } }
                console.log("cicek payi", pay, "olculen", (cicek / 3000).toFixed(3), "farkli cicek sozu", farkli.size);
                verify(Math.abs(cicek / 3000 - pay) < 0.04, pay + " / " + cicek / 3000);
            }
        }
        function test_058_kendiliginden_balon() {
            reset(); away(); s.touch(); compare(s.speech, "");
            verify(s.canSay, s.mood); verify(s.say("Merhaba çiçek")); compare(s.speech, "Merhaba çiçek"); shot("058");
            s.focusMode = "calisma"; compare(s.speech, ""); verify(!s.say("x")); s.focusMode = "duraklat"; verify(!s.say("x")); s.focusMode = "";
            verify(s.say("y")); s.question = 0; compare(s.speech, ""); s.question = -1; compare(s.muse, "");
            verify(s.say("z")); over(); compare(s.muse, ""); away();
        }
        function test_06_bahce() {
            reset(); l.garden = "0123450123450123450123450123450123450123"; l.minutes = 5000;
            compare(l.trees, 4); compare(l.bed.length, 4); compare(s.gardenRows, 2); l.growth = 600; s.begin("bekle"); shot("06");
            mouseMove(s, 183, 124); tryCompare(s, "flowerIndex", 36); compare(s.greeting, l.flowerText(36, Date.now()));
            mouseMove(s, 183, 152); tryCompare(s, "treeIndex", 0); compare(s.flowerIndex, -1); compare(s.greeting, l.treeText(0, Date.now()));
            mouseMove(s, 60, 124); tryCompare(s, "flowerIndex", -1); compare(s.greeting, l.summary(Date.now())); shot("06b");
            mouseMove(s, 150, 160); mouseClick(s, 150, 160); away();
            l.garden = ""; compare(s.gardenRows, 0);
            const n = spy.count; mouseMove(s, 150, 150); mouseClick(s, 150, 150); compare(spy.count, n);
            mouseMove(s, 150, 90); mouseClick(s, 150, 90); compare(spy.count, n + 1); away();
        }
        function test_07_etkinlikler() {
            reset(); l.growth = 100; s.touch(); away();
            for (const ad of ["sula", "yuru", "kahve", "kitap", "kelebek", "esne", "zipla", "bahce", "kestir"]) {
                s.begin(ad); compare(s.mood, ad === "kestir" ? "uyku" : ad);
                const kac = Math.floor(s.lengths[ad] * 0.4);
                for (let i = 0; i < kac; i++) s.tick();
                shot("07-" + ad);
                let n = 0; while (s.activity === ad && n < 100) { s.tick(); n++; }
                compare(s.activity, "bekle");
                verify(n < 60, ad + " bitmedi");
            }
            const gorulen = {};
            for (let i = 0; i < 600; i++) gorulen[s.choose()] = true;
            compare(Object.keys(gorulen).length, 9);
            s.music = true; compare(s.mood, "bekle"); shot("07-muzik");
            const muzikte = {};
            for (let i = 0; i < 900; i++) muzikte[s.choose()] = true;
            verify(muzikte["dans"]); verify(!muzikte["kestir"]); compare(Object.keys(muzikte).length, 9);
            s.sleepy = true; compare(s.mood, "bekle"); s.sleepy = false;
            s.begin("dans"); compare(s.mood, "dans"); shot("07-dans");
            let n = 0; while (s.activity === "dans" && n < 100) { s.tick(); n++; }
            compare(s.mood, "bekle"); verify(n < 60);
            s.begin("sula"); for (let i = 0; i < 12; i++) s.tick(); s.music = false; compare(s.mood, "sula"); compare(s.step, 12);
            s.music = true; compare(s.mood, "sula"); compare(s.step, 12);
            s.begin("dans"); s.music = false; compare(s.mood, "bekle");
            s.begin("kestir"); compare(s.mood, "uyku"); s.music = true; compare(s.mood, "bekle");
            s.begin("kahve"); s.music = false; compare(s.mood, "kahve");
        }
        function test_08_durum_onceligi() {
            reset(); away();
            s.thinking = true; compare(s.mood, "calisiyor"); s.thinking = false;
            s.unread = true; compare(s.mood, "haber"); s.unread = false;
            s.sleepy = true; compare(s.mood, "uyku"); l.growth = 120; compare(s.mood, "uyku");
            over(); compare(s.mood, "hasat"); verify(s.greeting !== "" && s.greeting.indexOf("{") < 0, s.greeting); away();
            compare(s.mood, "hasat");
            l.growth = 0; s.sleepy = true; over(); verify(Sozler.uyandirma.includes(s.greeting), s.greeting); shot("08-uyandi"); away();
        }
        function test_09_oksama() {
            reset(); l.growth = 30; l.lastCare = 0; away(); over();
            compare(s.mood, "selam");
            for (let i = 0; i < 10; i++) mouseMove(s, i % 2 ? 140 : 175, 85);
            compare(s.mood, "sevilme"); verify(Sozler.sevme.includes(s.greeting), s.greeting);
            compare(l.growth, 35); shot("09");
            for (let i = 0; i < 16; i++) s.tick(); compare(s.mood, "selam");
            away(); over(); mouseMove(s, 170, 85); compare(s.mood, "selam"); away();
        }
        function test_10_sozler() {
            reset(); l.minutes = 754; l.session = 130; l.growth = 60; l.garden = "012"; away();
            const hepsi = {}; let onceki = "";
            for (let i = 0; i < 1500; i++) {
                const soz = l.greet({ unread: false, thinking: false, music: i % 2 === 0, asleep: false }, t0 + i * 3600000 * 5);
                verify(soz.length > 0 && soz.indexOf("{") < 0, soz);
                verify(soz !== onceki, "tekrar: " + soz); onceki = soz; hepsi[soz] = true;
            }
            console.log("farkli soz sayisi:", Object.keys(hepsi).length);
            // Her listedeki her satir yer tutucusuz dolar ve balona sigar
            let uzun = [];
            const listeler = [Sozler.genel, Sozler.mizah, Sozler.sabah, Sozler.gunduz, Sozler.aksam, Sozler.gece, Sozler.pazartesi,
                Sozler.cuma, Sozler.haftasonu, Sozler.muzik, Sozler.kalan, Sozler.bahce, Sozler.beraber, Sozler.uzun, Sozler.sevme,
                Sozler.uyandirma, Sozler.cevap, Sozler.mesgul, Sozler.hasat, Sozler.donus, [Sozler.tanisma, Sozler.ilkHasat, Sozler.gunKutlama]].concat(Sozler.evre);
            let toplam = 0;
            for (const liste of listeler) for (const satir of liste) {
                toplam++;
                s.greeting = l.fill(satir, t0, { tur: "Eşik Otu" }); verify(s.greeting.indexOf("{") < 0, satir);
                const b = s.children;
                if (s.greeting.length > 44) uzun.push(s.greeting);
            }
            console.log("toplam satir:", toplam, "uzun:", JSON.stringify(uzun));
            over(); s.greeting = "{yokluk}"; s.greeting = "Neredeydin? 14 gün oldu, çok ama çok özledim."; wait(150);
            grabImage(base).save("/tmp/botaniagent-birim/10-uzun.png"); away();
        }
        function test_11_tatil_gunleri() {
            const gun = (a, g) => new Date(2026, a - 1, g, 12).getTime();
            compare(l.specialDay(gun(10, 29)), "ozelCumhuriyet"); compare(l.specialDay(gun(4, 23)), "ozelCocuk"); compare(l.specialDay(gun(2, 14)), "ozelSevgililer");
            compare(l.specialDay(gun(10, 30)), ""); compare(l.specialDay(gun(7, 15)), "");
            for (const a of [[2, 14], [2, 21], [3, 8], [3, 14], [4, 1], [4, 22], [4, 23], [5, 1], [5, 4], [5, 19], [6, 21], [8, 30], [10, 29]]) {
                const k = l.specialDay(gun(a[0], a[1])); verify(k !== "", a.join("/")); verify(Sozler[k] && Sozler[k].length >= 2, k);
            }
            verify(Sozler.molaOneri.length >= 6);
        }
    }
}
