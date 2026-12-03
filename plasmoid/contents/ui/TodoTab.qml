import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import "hatirlatma.js" as Zaman

// Yapilacaklar sekmesi
Item {
    id: tab
    required property MascotTodo todo
    property double now: Date.now()
    signal escaped()
    signal typing()
    signal inputFocus(bool active)
    signal focusOn(string text)

    property string error: ""

    function focusField() {
        field.focusField();
    }
    function blur() {
        field.blur();
    }
    function submit() {
        const result = todo.add(field.text, Date.now(), "");
        if (result.error) {
            error = result.error;
        } else {
            field.text = "";
            error = "";
        }
    }
    // Isin altinda gorunen durum
    function about(item, at) {
        if (todo.future(item, at))
            return Zaman.zaman(todo.dateOf(item.day), at).replace(/ \d\d:\d\d$/, "");
        const parts = [];
        const days = todo.waitDays(item, at);
        parts.push(days === 0 ? "bugün" : days + " gündür bekliyor");
        if (item.no > 0)
            parts.push(item.no + " kez “henüz değil”");
        return parts.join(" · ");
    }

    component Label: Text {
        textFormat: Text.PlainText
        color: "#e8dfc4"
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 12
    }
    component Act: MouseArea {
        id: act
        property string sign
        property string hint
        property color tone: "#d3ae78"
        implicitWidth: 28
        implicitHeight: 28
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        Controls.ToolTip.visible: containsMouse
        Controls.ToolTip.text: hint
        Controls.ToolTip.delay: 400
        Label {
            anchors.centerIn: parent
            text: act.sign
            font.pixelSize: 16
            color: act.containsMouse ? act.tone : "#a69e89"
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 6

        OField {
            id: field
            Layout.fillWidth: true
            placeholder: "Yapılacak bir şey yaz, Enter'a bas"
            maximumLength: 100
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
            color: tab.error !== "" ? "#d78f79" : "#a69e89"
            text: tab.error !== "" ? tab.error : "Sohbette “bugün baget alıcam” demen de yeter."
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
                color: "#a69e89"
                text: "Liste boş.\nMaskot buraya yazdıklarını sonradan sorar."
            }
            ListView {
                id: list
                anchors.fill: parent
                clip: true
                spacing: 4
                boundsBehavior: Flickable.StopAtBounds
                model: tab.todo.items
                Controls.ScrollBar.vertical: Controls.ScrollBar {}

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    width: ListView.view.width - 8
                    height: Math.max(36, info.implicitHeight + 10)
                    color: modelData.id === tab.todo.asking ? Qt.rgba(211 / 255, 174 / 255, 120 / 255, 0.25)
                                                            : Qt.rgba(232 / 255, 223 / 255, 196 / 255, 0.07)
                    border.width: 1
                    border.color: Qt.rgba(211 / 255, 174 / 255, 120 / 255, 0.3)

                    Act {
                        id: tick
                        x: 2
                        anchors.verticalCenter: parent.verticalCenter
                        sign: "✓"
                        hint: "Yaptım"
                        tone: "#8fa35c"
                        onClicked: tab.todo.done(row.modelData.id, Date.now())
                    }
                    Column {
                        id: info
                        x: 34
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 34 - 60
                        Label {
                            width: parent.width
                            wrapMode: Text.Wrap
                            text: row.modelData.text
                        }
                        Label {
                            width: parent.width
                            elide: Text.ElideRight
                            font.pixelSize: 11
                            color: "#d3ae78"
                            text: tab.about(row.modelData, tab.now)
                        }
                    }
                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: 2
                        anchors.verticalCenter: parent.verticalCenter
                        Act {
                            sign: "◎"
                            hint: "Buna odaklan (sayacı başlatır)"
                            onClicked: tab.focusOn(row.modelData.text)
                        }
                        Act {
                            sign: "✕"
                            hint: "Vazgeçtim, sil"
                            tone: "#d78f79"
                            onClicked: tab.todo.remove(row.modelData.id)
                        }
                    }
                }
            }
        }
        OSwitch {
            label: "Maskot kendisi sorsun (7/24, 30 dk'da bir)"
            checked: tab.todo.asks
            onToggled: v => {
                tab.todo.asks = v;
                if (!v)
                    tab.todo.asking = 0;
                tab.todo.changed();
            }
        }
        OSwitch {
            label: "Sorarken ses çıkarsın"
            checked: tab.todo.sound
            onToggled: v => {
                tab.todo.sound = v;
                tab.todo.changed();
            }
        }
    }
}
