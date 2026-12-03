import QtQuick

// Piksel piksel cizilen Claude maskotu. Goz kirpar, dusunurken yurur, tiklayinca ziplar (kartta kapatir).
Item {
    id: mascot

    property int pixel: 6
    property bool thinking: false
    property bool blink: false
    property bool step: false
    signal clicked()
    readonly property color body: "#d97757"
    readonly property color eye: "#1d1b16"

    // X: govde, o: goz, .: bos
    readonly property var rows: [
        "..XXXXXXXX..",
        "..XoXXXXoX..",
        "XXXoXXXXoXXX",
        "XXXXXXXXXXXX",
        "..XXXXXXXX..",
        "..XXXXXXXX..",
        step ? ".X.X....X.X." : "..X.X..X.X..",
        step ? ".X.X....X.X." : "..X.X..X.X.."
    ]

    implicitWidth: 12 * pixel
    implicitHeight: 9 * pixel

    Item {
        id: figure
        property real jump: 0
        y: mascot.pixel - jump
        Repeater {
            model: 12 * 8
            delegate: Rectangle {
                required property int index
                readonly property string cell: mascot.rows[Math.floor(index / 12)].charAt(index % 12)
                x: (index % 12) * mascot.pixel
                y: Math.floor(index / 12) * mascot.pixel
                width: mascot.pixel
                height: mascot.pixel
                visible: cell !== "."
                color: cell === "o" && !mascot.blink ? mascot.eye : mascot.body
            }
        }
    }

    SequentialAnimation {
        id: hop
        NumberAnimation { target: figure; property: "jump"; to: mascot.pixel * 2; duration: 130; easing.type: Easing.OutQuad }
        NumberAnimation { target: figure; property: "jump"; to: 0; duration: 180; easing.type: Easing.InQuad }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: {
            hop.restart();
            mascot.clicked();
        }
    }

    Timer {
        interval: mascot.blink ? 140 : 3600
        running: mascot.visible
        repeat: true
        onTriggered: mascot.blink = !mascot.blink
    }
    Timer {
        interval: 260
        running: mascot.thinking
        repeat: true
        onTriggered: mascot.step = !mascot.step
        onRunningChanged: if (!running) mascot.step = false
    }
}
