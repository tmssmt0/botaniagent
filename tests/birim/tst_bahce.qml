import QtQuick
import QtTest
import "sozler.js" as Sozler

Rectangle {
    id: base
    width: 816; height: 700
    color: "#7d6d4a"
    MascotLife { id: l }
    Column {
        spacing: 4
        MascotScene { id: s; life: l; paused: true }
        Grid {
            id: grid
            columns: 4
            Repeater {
                id: r
                model: ["fiyonk,gozluk,atki", "sapka,gunes,pelerin", "tac,pelerin", "hale,gunes,atki,pelerin"]
                delegate: Item {
                    required property string modelData
                    property alias life: own
                    property alias scene: m
                    width: 204; height: 114
                    MascotLife { id: own }
                    MascotScene { id: m; life: own; paused: true; forced: "bekle" }
                }
            }
        }
    }
    Rectangle { id: stage; x: 400; width: 360; height: 380; color: "#1d1b16"; MascotTab { id: mt; anchors.fill: parent; anchors.margins: 8; life: l } }
    TestCase {
        name: "bahce"; when: windowShown
        readonly property double t0: new Date(2026, 10, 29, 14, 0).getTime()
        function shot(ad) { s.tick(); wait(200); grabImage(base).save("/tmp/botanigochi-birim/" + ad + ".png"); }
        function all(o, f, list) { list = list || []; for (const c of o.children) { if (f(c)) list.push(c); all(c, f, list); } return list; }
        function click(o) { mouseMove(o, o.width / 2, o.height / 2); mouseClick(o, o.width / 2, o.height / 2); }
        function fresh() { l.load("", t0); l.news = []; l.festiveAllowed = false; }
        function grow(doing, hour, n) { for (let i = 0; i < n; i++) l.minute(new Date(2026, 10, 29, hour, 0).getTime(), doing); }

        function test_1_sure_ve_tur() {
            fresh(); compare(l.goal, 120); l.garden = "0"; compare(l.goal, 360);
            grow({}, 14, 59); compare(l.kind, "");
            fresh(); grow({ music: true }, 14, 50); grow({}, 14, 50); compare(l.kind, "nota");
            fresh(); grow({ music: true }, 14, 30); grow({}, 14, 70); compare(l.kind, "");
            fresh(); grow({ focus: true }, 14, 20); grow({}, 14, 80); compare(l.kind, "odak");
            fresh(); grow({}, 23, 50); grow({}, 14, 50); compare(l.kind, "gece");
            fresh(); grow({ music: true, focus: true }, 14, 80); grow({}, 14, 20); compare(l.kind, "odak");
            // Actiktan sonra gecen dakikalar sayilmaz; kayit korunur
            fresh(); grow({ music: true }, 14, 120); verify(l.ripe); compare(l.mix.n, 120); grow({}, 23, 300); compare(l.mix.n, 120); compare(l.kind, "nota");
            const kayit = l.save(); l.load(kayit, t0); compare(l.mix.n, 120); compare(l.kind, "nota");
            l.news = []; l.harvest(t0); compare(l.memories[0].k, "nota"); compare(l.mix.n, 0); compare(l.kind, "");
            compare(l.news[0], Sozler.ilkHasat); compare(l.species[0].aile, "nota"); verify(l.flowerText(0, t0).startsWith("1. " + l.species[0].ad + " · nota çiçeği\n"), l.flowerText(0, t0));
            grow({ focus: true }, 14, 100); l.growth = 360; l.news = []; l.harvest(t0); compare(l.memories[1].k, "odak"); verify(l.news[0].indexOf("odak çiçeği") >= 0, l.news[0]);
            l.load(l.save(), t0); compare(l.memories[1].k, "odak");
            l.load('{"born":1,"garden":"0","mix":{"n":10,"m":99,"f":-1},"tone":{"tac":4,"yok":2},"memories":[{"t":5,"k":"kotu"}]}', t0);
            compare(l.mix.m, 10); compare(l.mix.f, 0); compare(l.memories[0].k, ""); compare(Object.keys(l.tone).length, 0);
        }
        function test_2_agac() {
            fresh();
            for (let i = 0; i < 8; i++) { l.song = "Slint"; l.growth = l.goal; l.harvest(t0 + i * 86400000); }
            compare(l.trees, 0); compare(l.bed.length, 8); compare(s.gardenRows, 1);
            l.news = []; l.growth = l.goal; l.harvest(t0 + 9 * 86400000);
            compare(l.trees, 1); compare(l.bed, ""); compare(s.gardenRows, 1); compare(s.plots.join(), "agac"); verify(l.news.some(n => n.indexOf("ağaç oldu") >= 0), l.news.join("|"));
            const yazi = l.treeText(0, t0); verify(yazi.startsWith("1. ağaç · 9 çiçekten\n29 Kasım – 8 Aralık"), yazi);
            l.growth = l.goal; l.harvest(t0 + 10 * 86400000); compare(s.plots.join(), "cicek,agac"); compare(l.memories.length, 10);
            verify(l.summary(t0).indexOf("1 ağaç") > 0);
        }
        function test_3_odul_ve_renk() {
            fresh(); l.garden = "0".repeat(44); l.unlock(); compare(l.seen.length, 5); verify(l.nextReward().startsWith("Güneş gözlüğü, 1"), l.nextReward());
            l.garden = "0".repeat(80); l.unlock(); compare(l.seen.length, 8); compare(l.headItem, "hale"); verify(l.worn.includes("pelerin") && l.worn.includes("gunes")); compare(l.toneSteps, 0);
            verify(l.nextReward().startsWith("yeni bir renk, 15"), l.nextReward());
            l.news = []; l.garden = "0".repeat(95); l.unlock(); compare(l.toneSteps, 1); compare(l.toneName("fiyonk"), "mavi"); compare(l.toneCount("fiyonk"), 2); compare(l.toneCount("gozluk"), 1);
            compare(l.news.length, 1); verify(l.news[0].indexOf("Fiyonk için yeni renk açıldı: mavi") >= 0);
            l.unlock(); compare(l.news.length, 1);
            l.toggleWorn("fiyonk"); compare(l.headItem, "fiyonk"); compare(l.toneName("fiyonk"), "mavi");
            l.toggleWorn("fiyonk"); compare(l.headItem, ""); l.toggleWorn("fiyonk"); compare(l.toneName("fiyonk"), "");
            l.toggleWorn("fiyonk"); compare(l.toneName("fiyonk"), "mavi"); compare(l.colorOf("fiyonk", "#000"), "#6fa8dc"); l.toggleWorn("fiyonk"); compare(l.headItem, "");
            l.garden = "0".repeat(215); l.unlock(); compare(l.toneSteps, 9); compare(l.toneCount("fiyonk"), 3); compare(l.toneName("fiyonk"), "mor");
            l.garden = "0".repeat(900); compare(l.toneSteps, 40); compare(l.toneCount("hale"), 6); l.unlock(); compare(l.nextReward(), "");
            l.news = []; const kayit = l.save(); l.load(kayit, t0); compare(l.news.length, 0); compare(l.toneSeen, 40); compare(l.toneName("hale"), "turkuaz");
        }
        function test_4_yedek() {
            fresh(); grow({}, 14, 50); const eski = l.save(); grow({}, 14, 50); l.garden = "012"; const yeni = l.save();
            l.load("", t0); l.news = []; verify(l.restore(yeni, t0)); compare(l.garden, "012"); compare(l.minutes, 100); verify(l.news.includes(Sozler.yedek));
            verify(!l.restore(eski, t0)); verify(!l.restore(yeni, t0)); verify(!l.restore("", t0)); verify(!l.restore("{bozuk", t0)); verify(!l.restore('{"minutes":999}', t0)); compare(l.minutes, 100);
        }
        function test_5_gorunum() {
            const takimlar = [[7, "fiyonk"], [12, "sapka"], [35, "tac"], [50, "hale"]];
            for (let i = 0; i < 4; i++) { const o = r.itemAt(i).life; o.load("", t0); o.festiveAllowed = false; o.garden = "0".repeat(80); o.unlock(); o.worn = r.itemAt(i).modelData.split(","); r.itemAt(i).scene.tick(); }
            r.itemAt(3).life.setTone("pelerin", 1); r.itemAt(3).life.setTone("gunes", 4);
            fresh(); const mems = []; let g = "";
            for (let i = 0; i < 31; i++) { g += String(i % 8); mems.push(i < 2 ? null : { t: t0 + i * 86400000, s: i % 2 ? "Slint – For Dinner… uzun bir sarki adi daha da uzun" : "", p: i % 3, k: ["", "nota", "odak", "gece"][i % 4] }); }
            l.memories = mems; l.garden = g; l.mix = { n: 100, m: 80, f: 0, g: 0 }; l.growth = 300; l.unlock(); l.worn = [];
            compare(l.trees, 3); compare(l.bed.length, 4); s.forced = "bekle"; shot("o1-bahce");
            const buton = all(mt, i => i.label !== undefined && String(i.label).startsWith("Çiçek albümü"))[0]; verify(!!buton); shot("o2-sekme");
            click(buton); compare(mt.album, true); shot("o3-album");
            const album = all(mt, i => i.order !== undefined)[0]; compare(album.order.length, 31); compare(album.order[0], 30);
            compare(album.page, 0); compare(album.entries.length, 42);
            compare(album.entries.filter(e => e.type && e.at.length).length, album.foundCount);
            compare(album.entries.reduce((n, e) => n + (e.at ? e.at.length : 0), 0), 31); verify(album.foundCount > 0 && album.foundCount < 37);
            const acik = album.entries.find(e => e.type && e.at.length);
            album.openId = acik.type.id; wait(100); const ans = all(album, i => i.positionViewAtEnd !== undefined)[0];
            ans.positionViewAtIndex(album.entries.indexOf(acik), 0); shot("o3b-ayrinti");
            verify(all(ans, i => i.text === acik.type.sozler[4]).length > 0);
            ans.positionViewAtEnd(); shot("o3c-kapali"); verify(all(ans, i => i.text === "???").length > 0);
            album.openId = ""; click(all(album, i => i.label === "Anılar")[0]); compare(album.page, 1);
            const liste = all(album, i => i.positionViewAtEnd !== undefined)[1]; liste.positionViewAtEnd(); shot("o4-album-son"); verify(liste.contentHeight > liste.height);
            click(all(album, i => i.label === "‹ Geri")[0]); compare(mt.album, false);
            mt.album = true; stage.visible = false; compare(mt.album, false); stage.visible = true;
            s.forced = ""; l.growth = 360; s.begin("bekle"); compare(s.mood, "hasat"); for (let i = 0; i < 18; i++) s.tick(); wait(150); grabImage(base).save("/tmp/botanigochi-birim/o5-hasat.png");
        }
    }
}
