import QtQuick
import QtTest

Rectangle {
    id: base
    width: 384; height: 464
    color: "#202020"
    MascotLife { id: l }
    property int bitti: 0
    Karsilama { id: k; anchors.fill: parent; life: l; onFinished: base.bitti++ }
    TestCase {
        name: "karsilama"; when: windowShown
        function find(o, f) { if (f(o)) return o; for (let i = 0; i < o.children.length; i++) { const r = find(o.children[i], f); if (r) return r; } return null; }
        function press(item) { verify(!!item, "oge yok"); mouseMove(item, item.width / 2, item.height / 2); mouseClick(item); }
        function test_akis() {
            Tema.yukle(""); l.load("", Date.now());
            wait(100); grabImage(base).save("/tmp/botaniagent-birim/karsilama.png");
            const en = find(k, i => i.label === "English"); press(en); compare(Tema.dil, "en");
            const tr = find(k, i => i.label === "Türkçe"); press(tr); compare(Tema.dil, "tr");
            const ad = find(k, i => i.placeholder === "Bir isim ver (istersen boş bırak)"); ad.focusField();
            for (const c of "Pikse") keyClick(c);
            press(find(k, i => i.label === "Başla"));
            compare(l.name, "Pikse"); compare(base.bitti, 1);
            press(find(k, i => i.label === "Şimdi değil")); compare(base.bitti, 2);
            Tema.yukle("");
        }
    }
}
