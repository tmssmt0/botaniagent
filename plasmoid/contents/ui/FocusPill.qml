import QtQuick

// Maskotun ustunde duran pomodoro sayaci
Rectangle {
    id: pill
    required property MascotFocus timer
    signal opened()
    signal acted()

    readonly property color tone: timer.phase === "calisma" ? "#d95d48" : "#8fa35c"

    implicitWidth: 204
    implicitHeight: 42
    color: Qt.rgba(29 / 255, 27 / 255, 22 / 255, 0.82)
    border.width: 2
    border.color: "#d3ae78"

    component Key: MouseArea {
        property int code
        width: 22
        height: 30
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(parent.code)
            color: parent.containsMouse ? "#e8dfc4" : "#d3ae78"
            font.family: "FantasqueSansM Nerd Font"
            font.pixelSize: 17
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: pill.opened()
    }
    // Domates
    Item {
        x: 9
        y: 12
        Rectangle { y: 3; width: 14; height: 12; radius: 4; color: pill.tone }
        Rectangle { x: 4; y: 0; width: 6; height: 3; color: "#8fa35c" }
        Rectangle { x: 6; y: -2; width: 2; height: 3; color: "#8fa35c" }
    }
    Text {
        x: 30
        y: 2
        text: pill.timer.clock
        color: pill.timer.running ? "#e8dfc4" : "#a69e89"
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 20
    }
    Text {
        x: 30
        y: 24
        width: 100
        elide: Text.ElideRight
        textFormat: Text.PlainText
        text: !pill.timer.running ? (pill.timer.waiting ? pill.timer.name(pill.timer.phase) + " hazır" : "duraklatıldı")
            : pill.timer.phase !== "calisma" ? pill.timer.name(pill.timer.phase)
            : pill.timer.task !== "" ? pill.timer.task
            : "Odak " + (pill.timer.done + 1) + "/" + pill.timer.rounds
        color: "#a69e89"
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 11
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 5
        y: 5
        Key {
            code: pill.timer.running ? 0xF03E4 : 0xF040A
            onClicked: {
                pill.timer.toggle(Date.now());
                pill.acted();
            }
        }
        Key {
            code: 0xF04AD
            onClicked: {
                pill.timer.skip(Date.now());
                pill.acted();
            }
        }
        Key {
            code: 0xF04DB
            onClicked: {
                pill.timer.stop();
                pill.acted();
            }
        }
    }
    Rectangle {
        x: 2
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 2
        width: (parent.width - 4) * pill.timer.fraction
        height: 3
        color: pill.tone
    }
}
