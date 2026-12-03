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
    color: primary ? (area.containsMouse ? "#e8dfc4" : "#d3ae78")
        : area.containsMouse ? (dark ? "#d3ae78" : Qt.rgba(81 / 255, 70 / 255, 47 / 255, 0.95))
        : dark ? "transparent" : Qt.rgba(81 / 255, 70 / 255, 47 / 255, 0.55)
    border.width: 1
    border.color: dark ? "#1d1b16" : "#d3ae78"

    Text {
        id: words
        anchors.centerIn: parent
        text: button.label
        textFormat: Text.PlainText
        color: button.primary || button.dark ? "#1d1b16" : "#e8dfc4"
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
