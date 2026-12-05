import QtQuick

// Acik / kapali secenek
MouseArea {
    id: option
    property string label: ""
    property bool checked: false
    signal toggled(bool value)

    // Uzun yazi satira sigmazsa alt satira gecer (kaydirma cubugunun altina tasmaz)
    readonly property real maxText: parent && parent.width > 40 ? parent.width - 24 : 100000
    implicitHeight: Math.max(22, words.implicitHeight + 6)
    implicitWidth: Math.min(probe.implicitWidth, maxText) + 24
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: toggled(!checked)

    Rectangle {
        y: 4
        width: 14
        height: 14
        color: "transparent"
        border.width: 1
        border.color: option.containsMouse ? Tema.cream : Tema.bronze
        Rectangle {
            anchors.centerIn: parent
            width: 8
            height: 8
            visible: option.checked
            color: Tema.bronze
        }
    }
    Text {
        id: probe
        visible: false
        text: option.label
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 12
    }
    Text {
        id: words
        x: 22
        width: option.width - 22
        wrapMode: Text.Wrap
        anchors.verticalCenter: parent.verticalCenter
        text: option.label
        color: Tema.cream
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 12
    }
}
