// Masaustu Claude'un yapmak istedigi islemi gosteren onay penceresi.
// Cikis kodu 10: izin verildi. Diger her sey: reddedildi.
// Kullanim: qml onay.qml -- <baslik> <icerik>
import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls

Window {
    id: win

    readonly property var args: Qt.application.arguments
    readonly property int start: args.indexOf("--")
    readonly property string heading: start >= 0 ? args[start + 1] : ""
    readonly property string body: start >= 0 ? args[start + 2] : ""
    readonly property bool en: start >= 0 && args[start + 3] === "en"
    readonly property string family: "FantasqueSansM Nerd Font"
    // Yanlislikla tiklamaya karsi dugme gecikmeli acilir
    property bool waited: false
    // Icerigin sonu gorulmeden izin verilemez
    property bool seen: false

    function checkSeen() {
        if (flick.height > 0 && flick.contentY + flick.height >= flick.contentHeight - 4)
            seen = true;
    }

    width: 660
    height: 440
    minimumWidth: 480
    minimumHeight: 320
    visible: true
    title: win.en ? "Claude is asking for permission" : "Claude izin istiyor"
    color: "#1d1b16"
    flags: Qt.Dialog | Qt.WindowStaysOnTopHint
    onClosing: Qt.exit(1)
    Component.onCompleted: {
        if (start < 0 || !body)
            Qt.exit(1);
        requestActivate();
        deny.forceActiveFocus();
    }

    Shortcut {
        sequence: "Escape"
        onActivated: Qt.exit(1)
    }
    Timer {
        interval: 1200
        running: true
        onTriggered: { win.waited = true; win.checkSeen(); }
    }

    component Choice: Rectangle {
        id: choice
        property string label
        property color tone
        signal picked()
        implicitWidth: caption.implicitWidth + 36
        implicitHeight: 34
        activeFocusOnTab: enabled
        opacity: enabled ? 1 : 0.4
        color: (mouse.containsMouse || activeFocus) && enabled ? Qt.rgba(tone.r, tone.g, tone.b, 0.22) : "transparent"
        border.width: activeFocus ? 2 : 1
        border.color: tone
        Keys.onReturnPressed: picked()
        Keys.onEnterPressed: picked()
        Keys.onSpacePressed: picked()
        Text {
            id: caption
            anchors.centerIn: parent
            text: choice.label
            color: "#e8dfc4"
            font.family: win.family
            font.pixelSize: 14
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: choice.picked()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.width: 2
        border.color: "#d3ae78"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 10

        Text {
            Layout.fillWidth: true
            text: win.heading
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            color: "#d3ae78"
            font.family: win.family
            font.pixelSize: 16
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#12110d"
            border.width: 1
            border.color: "#51462f"

            Flickable {
                id: flick
                anchors.fill: parent
                anchors.margins: 8
                clip: true
                contentWidth: width
                contentHeight: content.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                onContentYChanged: win.checkSeen()
                ScrollBar.vertical: ScrollBar { policy: flick.contentHeight > flick.height ? ScrollBar.AlwaysOn : ScrollBar.AsNeeded }

                TextEdit {
                    id: content
                    width: flick.width - 14
                    readOnly: true
                    selectByMouse: false
                    text: win.body
                    textFormat: TextEdit.PlainText
                    wrapMode: TextEdit.WrapAnywhere
                    color: "#e8dfc4"
                    font.family: "FantasqueSansM Nerd Font Mono"
                    font.pixelSize: 13
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            Text {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: win.seen ? (win.en ? "If you're not sure what it will do, decline." : "Ne yapacağından emin değilsen reddet.")
                               : (win.en ? "Scroll to the end to be able to allow." : "İzin verebilmek için sonuna kadar kaydır.")
                color: "#a69e89"
                font.family: win.family
                font.pixelSize: 12
            }
            Choice {
                id: deny
                label: win.en ? "Decline" : "Reddet"
                tone: "#d78f79"
                onPicked: Qt.exit(1)
            }
            Choice {
                label: win.en ? "Allow" : "İzin ver"
                tone: "#a8b887"
                enabled: win.waited && win.seen
                onPicked: if (enabled) Qt.exit(10)
            }
        }
    }
}
