import QtQuick

// Sayi ayari: ad  ‹ deger ›
Item {
    id: stepper
    property string label: ""
    property string value: ""
    signal step(int direction)

    implicitHeight: 22

    component Arrow: MouseArea {
        property int direction
        width: 22
        height: 22
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: stepper.step(direction)
        Text {
            anchors.centerIn: parent
            text: parent.direction < 0 ? "‹" : "›"
            color: parent.containsMouse ? Tema.cream : Tema.bronze
            font.family: "FantasqueSansM Nerd Font"
            font.pixelSize: 18
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: stepper.label
        color: Tema.cream
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 12
    }
    Row {
        anchors.right: parent.right
        Arrow { direction: -1 }
        Text {
            width: 54
            height: 22
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: stepper.value
            color: Tema.cream
            font.family: "FantasqueSansM Nerd Font"
            font.pixelSize: 12
        }
        Arrow { direction: 1 }
    }
}
