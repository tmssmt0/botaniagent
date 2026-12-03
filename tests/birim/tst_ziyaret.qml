import QtQuick
import QtTest
import "cicek.js" as Cicek
import "sozler.js" as Sozler

Rectangle {
    id: base
    width: 816; height: 684
    color: "#7d6d4a"
    MascotLife { id: l }
    Grid {
        id: grid
        columns: 4
        Repeater {
            id: r
            model: [["kus", 8], ["kus", 30], ["kus", 36], ["kus", 60], ["salyangoz", 3], ["salyangoz", 20], ["salyangoz", 48], ["salyangoz", 66],
                    ["kedi", 8], ["kedi", 24], ["kedi", 38], ["kedi", 58]]
            delegate: Item {
                required property var modelData
                property alias scene: m
                width: 204; height: 114; clip: true
                MascotScene { id: m; life: l; paused: true }
                Text { text: parent.modelData[0] + " " + parent.modelData[1]; color: "white" }
            }
        }
    }
    Grid {
        y: 350; columns: 4
        Repeater {
            id: seasons
            model: [new Date(2027, 3, 10).getTime(), new Date(2027, 6, 10).getTime(), new Date(2026, 10, 30).getTime(), new Date(2027, 0, 20).getTime()]
            delegate: Item {
                required property double modelData
                property alias scene: sm
                width: 204; height: 170; clip: true
                MascotScene { id: sm; life: l; paused: true; forced: "bekle" }
            }
        }
    }
    MascotScene { id: s; life: l; y: 520; paused: true }
    MascotLife { id: bos }
    TestCase {
        name: "ziyaret"; when: windowShown
        readonly property double t0: new Date(2026, 10, 30, 14, 0).getTime()
        function garden(n) { l.load("", t0); l.news = []; l.festiveAllowed = false; let g = ""; for (let i = 0; i < n; i++) g += String(i % 8); l.garden = g; }
        function test_1_mevsim() {
            compare(Cicek.mevsim(new Date(2026, 11, 1).getTime()), "kis"); compare(Cicek.mevsim(new Date(2027, 1, 28).getTime()), "kis");
            compare(Cicek.mevsim(new Date(2027, 2, 1).getTime()), "ilkbahar"); compare(Cicek.mevsim(new Date(2027, 5, 1).getTime()), "yaz");
            compare(Cicek.mevsim(new Date(2026, 8, 1).getTime()), "sonbahar"); compare(Cicek.mevsim(new Date(2026, 10, 30).getTime()), "sonbahar");
        }
        function test_2_kim_ne_zaman() {
            garden(8); compare(l.guests.length, 0); for (let i = 0; i < 500; i++) verify(s.choose() !== "ziyaret");
            s.begin("ziyaret"); compare(s.visitor, ""); s.begin("bekle");
            l.news = []; l.growth = l.goal; l.harvest(t0); compare(l.guests.join(), "kus"); verify(l.news.some(n => n.indexOf("Yeni ziyaretçi: Kuş") >= 0), l.news.join("|"));
            let seen = false; for (let i = 0; i < 800 && !seen; i++) seen = s.choose() === "ziyaret"; verify(seen);
            garden(18); compare(l.guests.join(), "kus,salyangoz"); garden(27); compare(l.guests.join(), "kus,salyangoz,kedi"); garden(90); compare(l.guests.length, 3);
        }
        function test_3_ziyaret_akisi() {
            garden(27); s.begin("ziyaret"); compare(s.mood, "ziyaret"); verify(l.guests.includes(s.visitor), s.visitor);
            for (let i = 0; i < 10; i++) s.tick(); compare(s.step, 10); const kim = s.visitor;
            // Uzerine gelince ziyaretci kacmaz, maskot ondan soz eder
            mouseMove(s, 150, 90); tryCompare(s, "hovered", true); compare(s.visitor, kim); compare(s.activity, "ziyaret"); verify(Sozler.ziyaretci[kim].includes(s.greeting), s.greeting);
            s.tick(); compare(s.step, 10); mouseMove(base, 800, 5); tryCompare(s, "hovered", false); compare(s.mood, "ziyaret");
            let n = 0; while (s.activity === "ziyaret" && n < 100) { s.tick(); n++; } compare(s.activity, "bekle"); compare(s.visitor, ""); verify(n <= 60);
            s.begin("ziyaret"); const gelen = s.visitor; s.music = true; compare(s.activity, "ziyaret"); compare(s.visitor, gelen); s.music = false; compare(s.visitor, gelen);
        }
        function test_4_goruntu() {
            garden(31); l.worn = [];
            for (let i = 0; i < r.count; i++) { const m = r.itemAt(i).scene, d = r.itemAt(i).modelData; m.begin("ziyaret"); m.visitor = d[0]; m.step = d[1]; m.frame = d[1] + 2; }
            for (let i = 0; i < seasons.count; i++) { const m = seasons.itemAt(i).scene; m.today = seasons.itemAt(i).modelData; m.frame = 3; }
            wait(150);
            for (let i = 0; i < seasons.count; i++) { seasons.itemAt(i).scene.today = seasons.itemAt(i).modelData; }
            wait(250); grabImage(base).save("/tmp/botanigochi-birim/z1.png");
        }
    }
}
