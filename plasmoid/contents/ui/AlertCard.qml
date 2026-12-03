import QtQuick

// Hatirlatma ve tur sonu uyarisi: fare beklemeden gorunur
Rectangle {
    id: alert
    property var info: null      // { title, body, buttons: [{ id, label }] }
    signal chosen(string id)
    property bool tail: false    // maskotun yaninda konusma balonu olarak
    property real tailY: 40

    implicitWidth: 300
    implicitHeight: content.height + 18
    color: "#e8dfc4"
    border.width: 2
    border.color: "#1d1b16"

    // Alttaki ogelere tiklama gecmesin
    MouseArea { anchors.fill: parent }

    BubbleTail {
        visible: alert.tail
        x: alert.width - 2
        y: Math.max(4, Math.min(alert.tailY, alert.height - 12) - height / 2)
    }

    Column {
        id: content
        x: 10
        y: 9
        width: parent.width - 20
        spacing: 6
        Text {
            width: parent.width
            text: alert.info ? alert.info.title : ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
            color: "#7f4c2f"
            font.family: "FantasqueSansM Nerd Font"
            font.pixelSize: 12
        }
        Text {
            width: parent.width
            text: alert.info ? alert.info.body : ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
            color: "#1d1b16"
            font.family: "FantasqueSansM Nerd Font"
            font.pixelSize: 15
        }
        Flow {
            width: parent.width
            spacing: 6
            Repeater {
                model: alert.info ? alert.info.buttons : []
                delegate: OButton {
                    required property var modelData
                    required property int index
                    dark: true
                    primary: index === 0
                    label: modelData.label
                    onClicked: alert.chosen(modelData.id)
                }
            }
        }
    }
}
