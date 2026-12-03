import QtQuick

// Tek satirlik yazi alani
Rectangle {
    id: field
    property alias text: input.text
    property alias maximumLength: input.maximumLength
    property string placeholder: ""
    readonly property bool editing: input.activeFocus
    signal accepted()
    signal escaped()
    signal finished()                   // odak alandan ciktiginda
    signal inputFocus(bool active)

    function focusField() {
        input.forceActiveFocus();
    }
    function blur() {
        input.focus = false;
    }

    implicitHeight: 28
    color: Qt.rgba(0, 0, 0, 0.3)
    border.width: 1
    border.color: input.activeFocus ? "#d3ae78" : Qt.rgba(211 / 255, 174 / 255, 120 / 255, 0.4)
    clip: true

    Text {
        anchors.verticalCenter: parent.verticalCenter
        x: 8
        width: parent.width - 16
        visible: input.text === "" && input.preeditText === ""
        text: field.placeholder
        elide: Text.ElideRight
        color: "#a69e89"
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 13
    }
    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        verticalAlignment: TextInput.AlignVCenter
        color: "#e8dfc4"
        selectionColor: "#d3ae78"
        selectedTextColor: "#1d1b16"
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 13
        selectByMouse: true
        activeFocusOnPress: true
        onAccepted: field.accepted()
        Keys.onEscapePressed: field.escaped()
        onActiveFocusChanged: {
            field.inputFocus(activeFocus);
            if (!activeFocus)
                field.finished();
        }
    }
}
