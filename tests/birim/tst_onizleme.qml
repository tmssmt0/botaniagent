import QtQuick
import QtTest

Rectangle {
    id: base
    width: 636; height: 232
    color: "#7d6d4a"
    MascotLife { id: l }
    Row {
        x: 6; spacing: 12
        Repeater {
            id: r
            model: [["kedi", 34, "Kedi", "kis"], ["kus", 30, "Kuş", "kis"], ["salyangoz", 24, "Salyangoz", "kis"]]
            delegate: Item {
                required property var modelData
                property alias scene: m
                width: 200; height: 232
                Text { y: 8; anchors.horizontalCenter: parent.horizontalCenter; text: parent.modelData[2] + " uğradığında"; color: "#f3ecd6"; font.pixelSize: 14; font.bold: true }
                MascotScene { id: m; y: 34; x: -4; life: l; paused: true }
            }
        }
    }
    TestCase {
        name: "onizleme"; when: windowShown
        function test_goruntu() {
            l.load("", new Date(2026, 11, 20, 14, 0).getTime()); l.news = []; l.festiveAllowed = false;
            let g = ""; for (let i = 0; i < 32; i++) g += "012345"[(i * 5 + 1) % 6]; l.garden = g; l.growth = 300; l.worn = [];
            const dates = new Date(2027, 0, 20, 14, 0).getTime();
            for (let i = 0; i < 3; i++) { const m = r.itemAt(i).scene, d = r.itemAt(i).modelData; m.today = dates; m.begin("ziyaret"); m.visitor = d[0]; m.step = d[1]; m.frame = 3; }
            wait(150); for (let i = 0; i < 3; i++) r.itemAt(i).scene.today = dates;
            wait(250); grabImage(base).save("/tmp/botaniagent-birim/onizleme.png");
        }
    }
}
