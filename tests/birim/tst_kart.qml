import QtQuick
import QtTest

Item {
    id: base
    width: 500; height: 300
    MascotLife { id: l }
    Component {
        id: kartC
        Rectangle {
            width: cardScene.width + 24
            height: cardScene.height + 46
            color: Tema.ink
            MascotScene { id: cardScene; x: 12; y: 12; life: l; paused: true }
            Text { x: 12; y: cardScene.height + 20; color: Tema.cream; text: l.summary(Date.now()) }
        }
    }
    TestCase {
        name: "kart"; when: windowShown
        function test_1_kart_png() {
            l.load("", new Date(2026, 10, 29, 14, 0).getTime());
            const k = createTemporaryObject(kartC, base, { x: -4000 });
            wait(700);
            let sonuc = null;
            verify(k.grabToImage(r => { sonuc = r; }));
            tryVerify(() => sonuc !== null);
            verify(sonuc.saveToFile("/tmp/botaniagent-birim/kart.png"));
        }
    }
}
