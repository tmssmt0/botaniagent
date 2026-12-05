import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import "hatirlatma.js" as Zaman

// Hatirlatma sekmesi
Item {
    id: tab
    required property MascotReminders reminders
    property double now: Date.now()
    signal escaped()
    signal typing()
    signal inputFocus(bool active)

    property string error: ""
    // Yazarken ne anlasildigini gosterir
    readonly property var preview: field.text.trim() === "" ? null : Dil.ayristir(field.text, now)

    function focusField() {
        field.focusField();
    }
    function blur() {
        field.blur();
    }
    function submit() {
        const result = reminders.add(field.text, Date.now());
        if (result.error) {
            error = result.error;
        } else {
            field.text = "";
            error = "";
        }
    }

    component Label: Text {
        textFormat: Text.PlainText
        color: Tema.cream
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 12
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 6

        OField {
            id: field
            Layout.fillWidth: true
            placeholder: Dil.t("19:00 prova · 20 dk çamaşır")
            maximumLength: 160
            onAccepted: tab.submit()
            onEscaped: tab.escaped()
            onInputFocus: active => tab.inputFocus(active)
            onTextChanged: {
                tab.error = "";
                tab.typing();
            }
        }
        Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            font.pixelSize: 11
            text: tab.error !== "" ? tab.error
                : !tab.preview ? Dil.t("Enter ile eklenir")
                : tab.preview.error ? tab.preview.error
                : "→ " + Dil.zaman(tab.preview.at, tab.now)
                    + (tab.preview.repeat ? " (" + Dil.tekrarAdi(tab.preview.repeat, tab.preview.at, tab.preview.day) + ")" : "")
                    + " · " + tab.preview.text
            color: tab.error !== "" ? "#d78f79" : tab.preview && !tab.preview.error ? Tema.bronze : Tema.muted
        }
        // Sigmayan dugme alt satira gecer
        Flow {
            Layout.fillWidth: true
            spacing: 6
            Repeater {
                model: [Dil.t("10 dk"), Dil.t("30 dk"), Dil.t("1 saat"), Dil.t("yarın 09:00"), Dil.t("her gün 22:00")]
                delegate: OButton {
                    required property string modelData
                    label: modelData
                    onClicked: {
                        field.text = modelData + " " + field.text;
                        field.focusField();
                    }
                }
            }
        }
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Label {
                anchors.centerIn: parent
                width: parent.width - 24
                visible: list.count === 0
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                color: Tema.muted
                text: Dil.t("Henüz hatırlatma yok.\n\nÖrnekler:\nyarın 10:00 diş\ncuma 18:00 prova\n25.12 12:00 hediye\nher gün 22:00 su\nher ayın 1'i 10:00 kira")
            }
            ListView {
                id: list
                anchors.fill: parent
                clip: true
                spacing: 4
                boundsBehavior: Flickable.StopAtBounds
                model: tab.reminders.items
                Controls.ScrollBar.vertical: OScroll {}

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    width: ListView.view.width - 16
                    height: info.implicitHeight + 10
                    color: modelData.ringing ? Qt.alpha(Tema.bronze, 0.25)
                                             : Qt.alpha(Tema.cream, 0.07)
                    border.width: 1
                    border.color: Qt.alpha(Tema.bronze, 0.3)

                    Column {
                        id: info
                        x: 8
                        y: 5
                        width: parent.width - 40
                        Label {
                            width: parent.width
                            wrapMode: Text.Wrap
                            text: row.modelData.text
                        }
                        Label {
                            font.pixelSize: 11
                            color: Tema.bronze
                            text: Dil.zaman(tab.reminders.dueAt(row.modelData), tab.now)
                                + (row.modelData.repeat ? " · " + Dil.tekrarAdi(row.modelData.repeat, row.modelData.at, row.modelData.day) : "")
                                + (row.modelData.snooze ? Dil.t(" · ertelendi") : "")
                        }
                    }
                    MouseArea {
                        anchors.right: parent.right
                        width: 30
                        height: parent.height
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: tab.reminders.remove(row.modelData.id)
                        Controls.ToolTip.visible: containsMouse
                        Controls.ToolTip.text: Dil.t("Sil")
                        Controls.ToolTip.delay: 400
                        Label {
                            anchors.centerIn: parent
                            text: "✕"
                            color: parent.containsMouse ? "#d78f79" : Tema.muted
                        }
                    }
                }
            }
        }
    }
}
