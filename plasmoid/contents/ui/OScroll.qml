import QtQuick
import QtQuick.Controls as Controls

// Ince kaydirma cubugu; icerik sagdan en az 16 px bosluk birakir ki yazilarin ustune binmesin
Controls.ScrollBar {
    id: bar
    implicitWidth: 6
    padding: 0
    minimumSize: 0.1
    contentItem: Rectangle {
        implicitWidth: 6
        radius: 3
        color: Tema.bronze
        opacity: bar.size >= 1.0 ? 0 : bar.pressed ? 0.9 : bar.active ? 0.6 : 0.35
    }
    background: Item {}
}
