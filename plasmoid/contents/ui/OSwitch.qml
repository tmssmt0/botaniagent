import QtQuick

// Acik / kapali secenek
MouseArea {
    id: option
    property string label: ""
    property bool checked: false
    signal toggled(bool value)

    implicitHeight: 22
    implicitWidth: words.implicitWidth + 24
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: toggled(!checked)

    Rectangle {
        y: 4
        width: 14
        height: 14
        color: "transparent"
        border.width: 1
        border.color: option.containsMouse ? "#e8dfc4" : "#d3ae78"
        Rectangle {
            anchors.centerIn: parent
            width: 8
            height: 8
            visible: option.checked
            color: "#d3ae78"
        }
    }
    Text {
        id: words
        x: 22
        anchors.verticalCenter: parent.verticalCenter
        text: option.label
        color: "#e8dfc4"
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 12
    }
}
