import QtQuick

// Kartin kucuk dugmesi
Rectangle {
    id: button
    property string label: ""
    property bool primary: false
    property bool dark: false     // acik zeminde (uyari karti) kullanilir
    signal clicked()

    implicitWidth: words.implicitWidth + 18
    implicitHeight: 24
    color: primary ? (area.containsMouse ? Tema.cream : Tema.bronze)
        : area.containsMouse ? (dark ? Tema.bronze : Qt.alpha(Tema.panel, 0.95))
        : dark ? "transparent" : Qt.alpha(Tema.panel, 0.55)
    border.width: 1
    border.color: dark ? Tema.ink : Tema.bronze

    Text {
        id: words
        anchors.centerIn: parent
        text: button.label
        textFormat: Text.PlainText
        color: button.primary || button.dark ? Tema.ink : Tema.cream
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 12
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
