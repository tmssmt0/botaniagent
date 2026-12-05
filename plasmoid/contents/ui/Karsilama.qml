import QtQuick

// Ilk acilis karsilamasi: dil, maskotun adi, kullanicinin adi, ses ve bildirim
Rectangle {
    id: welcome
    required property MascotLife life
    signal finished()
    property string warning: ""
    signal inputFocus(bool active)
    color: Tema.ink
    readonly property bool hasOwner: typeof life.renameOwner === "function"   // kullanici adi yalnizca paylasim surumunde var

    component Label: Text {
        textFormat: Text.PlainText
        color: Tema.cream
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 12
        wrapMode: Text.Wrap
    }

    function done() {
        name.blur();
        owner.blur();
        if (name.text.trim() !== "")
            life.rename(name.text);
        if (hasOwner && owner.text.trim() !== "")
            life.renameOwner(owner.text);
        finished();
    }

    Column {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 8
        Label {
            width: parent.width
            color: Tema.bronze
            font.pixelSize: 16
            text: Dil.t("Hoş geldin!")
        }
        Label {
            width: parent.width
            color: Tema.muted
            text: Dil.t("Ben bu masaüstünde yaşayan küçük bir maskotum. Birkaç şeyi birlikte ayarlayalım; hepsini sonra Ayar ve Maskot sekmelerinden değiştirebilirsin.")
        }
        Label { topPadding: 4; color: Tema.bronze; text: Dil.t("Dil") + " / Language" }
        Row {
            spacing: 6
            Repeater {
                model: Dil.diller
                delegate: OButton {
                    required property var modelData
                    label: modelData.ad
                    primary: Tema.dil === modelData.kod
                    onClicked: Tema.degistir("dil", modelData.kod)
                }
            }
        }
        Label {
            visible: welcome.warning !== ""
            width: parent.width
            color: "#e6a85c"
            text: welcome.warning
        }
        Label { visible: welcome.hasOwner; topPadding: 4; color: Tema.bronze; text: Dil.t("Adın") }
        OField {
            id: owner
            visible: welcome.hasOwner
            width: parent.width
            maximumLength: 20
            placeholder: Dil.t("Sana nasıl seslenelim?")
            onAccepted: name.focusField()
            onInputFocus: active => welcome.inputFocus(active)
        }
        Label { topPadding: 4; color: Tema.bronze; text: Dil.t("Maskotun adı") }
        OField {
            id: name
            width: parent.width
            maximumLength: 20
            placeholder: Dil.t("Bir isim ver (istersen boş bırak)")
            onAccepted: welcome.done()
            onInputFocus: active => welcome.inputFocus(active)
        }
        OSwitch {
            width: parent.width
            label: Dil.t("Sesleri aç")
            checked: Tema.ses
            onToggled: v => Tema.degistir("ses", v)
        }
        OSwitch {
            width: parent.width
            label: Dil.t("Sistem bildirimleri (yapılacak soruları)")
            checked: Tema.bildirim
            onToggled: v => Tema.degistir("bildirim", v)
        }
        Row {
            spacing: 6
            OButton {
                primary: true
                label: Dil.t("Başla")
                onClicked: welcome.done()
            }
            OButton {
                label: Dil.t("Şimdi değil")
                onClicked: { name.blur(); owner.blur(); welcome.finished(); }
            }
        }
    }
    // Karsilama altindaki sayfalara tiklanmasin
    MouseArea {
        anchors.fill: parent
        z: -1
    }
}
