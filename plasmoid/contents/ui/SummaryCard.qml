import QtQuick
import QtQuick.Controls as Controls

// Gunun ozeti veya haftalik karne. Bekleyen isler tek tek isaretlenir.
Rectangle {
    id: summary
    property var report: null              // { kind, title, lines, ids }
    required property MascotTodo todo
    property int maxHeight: 260
    property var answered: []              // "henuz degil" denip karttan kalkanlar
    signal closed()
    property bool tail: false
    property real tailY: 40
    signal done(int id)
    signal notYet(int id)

    onReportChanged: answered = []
    readonly property var rows: !report ? []
        : report.ids.filter(id => !answered.includes(id)).map(id => todo.items.find(i => i.id === id)).filter(i => !!i)

    implicitWidth: 300
    implicitHeight: Math.min(maxHeight, content.height + 64)
    color: "#e8dfc4"
    border.width: 2
    border.color: "#1d1b16"

    // Alttaki ogelere tiklama gecmesin
    MouseArea { anchors.fill: parent }

    BubbleTail {
        visible: summary.tail
        x: summary.width - 2
        y: Math.max(4, Math.min(summary.tailY, summary.height - 12) - height / 2)
    }

    component Label: Text {
        textFormat: Text.PlainText
        color: "#1d1b16"
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 12
    }

    Label {
        x: 10
        y: 8
        text: summary.report ? summary.report.title : ""
        color: "#7f4c2f"
        font.pixelSize: 14
    }
    Flickable {
        x: 10
        y: 28
        width: parent.width - 20
        height: Math.max(0, parent.height - 62)
        contentHeight: content.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar {}

        Column {
            id: content
            width: parent.width - 8
            spacing: 4

            Repeater {
                model: summary.report ? summary.report.lines : []
                delegate: Label {
                    required property string modelData
                    width: content.width
                    wrapMode: Text.Wrap
                    text: modelData
                }
            }
            Repeater {
                model: summary.rows
                delegate: Item {
                    id: row
                    required property var modelData
                    width: content.width
                    height: Math.max(24, words.implicitHeight + 6)
                    Label {
                        id: words
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 66
                        wrapMode: Text.Wrap
                        text: "• " + row.modelData.text
                    }
                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4
                        OButton {
                            dark: true
                            primary: true
                            label: "✓"
                            implicitWidth: 28
                            onClicked: summary.done(row.modelData.id)
                        }
                        OButton {
                            dark: true
                            label: "✗"
                            implicitWidth: 28
                            onClicked: {
                                // Satir karttan kalkinca bu kapsam yok olur; kart once degiskene alinir
                                const card = summary, id = row.modelData.id;
                                card.answered = card.answered.concat([id]);
                                card.notYet(id);
                            }
                        }
                    }
                }
            }
        }
    }
    OButton {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 6
        dark: true
        label: "Kapat"
        onClicked: summary.closed()
    }
}
