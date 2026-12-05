import QtQuick
import QtTest

Rectangle {
    id: base
    width: 384; height: 464
    color: "#26241d"
    MascotLife { id: l }
    MascotFocus { id: f }
    MascotReminders { id: r }
    FocusTab { id: ft; anchors.fill: parent; anchors.margins: 12; timer: f; visible: false }
    MascotTab { id: mt; anchors.fill: parent; anchors.margins: 12; life: l; visible: false }
    ReminderTab { id: rt; anchors.fill: parent; anchors.margins: 12; reminders: r; visible: false }
    TestCase {
        name: "dil"; when: windowShown
        function shot(n) { wait(150); grabImage(base).save("/tmp/botaniagent-birim/dil-" + n + ".png"); }
        function test_ingilizce_gorunum() {
            Tema.degistir("dil", "en"); l.load("", Date.now()); l.minutes = 300; l.growth = 66;
            ft.visible = true; shot("odak"); ft.visible = false;
            mt.visible = true; shot("maskot"); mt.visible = false;
            rt.visible = true; shot("hatirlatma"); rt.visible = false;
            verify(l.span(300).indexOf("hours") > 0 || l.span(300).indexOf("h") > 0, l.span(300));
            Tema.yukle("");
        }
    }
}
