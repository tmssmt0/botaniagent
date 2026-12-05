import QtQuick
import QtTest

Rectangle {
    id: base
    width: 816; height: 114
    color: "#7d6d4a"
    Row {
        Repeater {
            id: r
            model: ["fiyonk,gozluk,atki", "sapka,gunes,pelerin", "tac,pelerin", "hale,gunes,atki,pelerin"]
            delegate: Item {
                required property string modelData
                property alias life: own
                property alias scene: m
                width: 204; height: 114; clip: true
                MascotLife { id: own }
                MascotScene { id: m; life: own; paused: true; forced: "bekle" }
            }
        }
    }
    TestCase {
        name: "yakin"; when: windowShown
        function test_goruntu() {
            for (let i = 0; i < 4; i++) { const o = r.itemAt(i).life; o.load("", new Date(2026, 10, 29, 14, 0).getTime()); o.festiveAllowed = false; o.news = []; o.garden = "0".repeat(50); o.unlock(); o.worn = r.itemAt(i).modelData.split(","); o.growth = 600; }
            r.itemAt(3).life.setTone("pelerin", 1); r.itemAt(3).life.setTone("gunes", 4);
            for (let i = 0; i < 4; i++) r.itemAt(i).scene.tick();
            wait(200); grabImage(base).save("/tmp/botaniagent-birim/yakin.png");
        }
    }
}
