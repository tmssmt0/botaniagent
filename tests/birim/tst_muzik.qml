import QtQuick
import QtTest

Rectangle {
    id: base
    width: 816; height: 570
    color: "#7d6d4a"
    MascotLife { id: l }
    Grid {
        columns: 4
        Repeater {
            id: r
            model: ["bekle", "sula", "yuru", "kahve", "kitap", "kelebek", "esne", "zipla", "bahce", "dans",
                    "odak", "selam", "sevilme", "alarm", "soru", "darildi", "kutlama", "haber", "calisiyor", "uyku"]
            delegate: Item {
                required property string modelData
                property alias scene: m
                width: 204; height: 114
                MascotScene { id: m; life: l; paused: true; music: true; forced: modelData; question: modelData === "darildi" ? 2 : -1 }
                Text { text: parent.modelData; color: "white" }
            }
        }
    }
    TestCase {
        name: "muzik"; when: windowShown
        function ciz(ad, kac) {
            for (let i = 0; i < r.count; i++) for (let k = 0; k < kac; k++) r.itemAt(i).scene.tick();
            wait(200); grabImage(base).save("/tmp/botaniagent-birim/" + ad + ".png");
        }
        function test_goruntu() {
            l.load("", new Date(2026, 10, 29, 14, 0).getTime()); l.news = []; l.growth = 60;
            l.festiveAllowed = false; ciz("n1-muzik", 10);
            l.worn = ["sapka", "gozluk"]; ciz("n2-sapkali", 3);
        }
    }
}
