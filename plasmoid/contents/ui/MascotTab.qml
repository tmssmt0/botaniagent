import QtQuick
import QtQuick.Controls as Controls
import "cicek.js" as Cicek

// Maskot sekmesi: isim, beraberlik ozeti, cicek albumu, oduller, soz dosyasi
Item {
    id: tab
    property bool album: false         // sayfanin yerine album acik
    onVisibleChanged: if (!visible) album = false
    required property MascotLife life
    property double now: Date.now()
    signal escaped()
    signal typing()
    signal inputFocus(bool active)
    signal editLines()
    signal editLearned()

    function blur() {
        name.blur();
        ownerField.blur();
    }

    component Label: Text {
        textFormat: Text.PlainText
        color: "#e8dfc4"
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 12
    }

    MascotAlbum {
        anchors.fill: parent
        visible: tab.album
        life: tab.life
        now: tab.now
        onClosed: tab.album = false
    }
    Flickable {
        anchors.fill: parent
        visible: !tab.album
        clip: true
        contentHeight: page.height
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar {}

        Column {
            id: page
            width: tab.width - 12
            spacing: 6

            Label {
                color: "#d3ae78"
                text: "Maskotun adı"
            }
            OField {
                id: name
                width: parent.width
                placeholder: "Bir isim ver, Enter'a bas"
                maximumLength: 20
                text: tab.life.name
                onTextChanged: tab.typing()
                onAccepted: tab.life.rename(text)
                onFinished: if (text !== tab.life.name) tab.life.rename(text)
                onEscaped: tab.escaped()
                onInputFocus: active => tab.inputFocus(active)
            }

            Label {
                color: "#d3ae78"
                text: "Sana ne diyeyim?"
            }
            OField {
                id: ownerField
                width: parent.width
                placeholder: "Adın, Enter'a bas (boşsa: dostum)"
                maximumLength: 20
                text: tab.life.owner
                onTextChanged: tab.typing()
                onAccepted: tab.life.renameOwner(text)
                onFinished: if (text !== tab.life.owner) tab.life.renameOwner(text)
                onEscaped: tab.escaped()
                onInputFocus: active => tab.inputFocus(active)
            }

            Label {
                topPadding: 4
                color: "#d3ae78"
                text: "Beraberliğimiz"
            }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                text: tab.life.days(tab.now) + ". gün · " + tab.life.span(tab.life.minutes) + " birlikte · bahçede "
                    + tab.life.flowers + " çiçek" + (tab.life.trees ? ", " + tab.life.trees + " ağaç" : "")
            }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: "#a69e89"
                text: (tab.life.ripe ? "Saksıdaki çiçek açtı, toplanmayı bekliyor"
                    : "Saksıdaki çiçek: %" + Math.floor(100 * tab.life.growth / tab.life.goal) + " · "
                        + tab.life.span(tab.life.goal - tab.life.growth) + " kaldı")
                    + (tab.life.kind ? "\nGidişat: " + Cicek.turAdi[tab.life.kind] : "")
            }
            Rectangle {
                width: parent.width
                height: 4
                color: Qt.rgba(232 / 255, 223 / 255, 196 / 255, 0.18)
                Rectangle {
                    height: parent.height
                    width: parent.width * Math.min(1, tab.life.growth / tab.life.goal)
                    color: "#8fa35c"
                }
            }
            OButton {
                label: "Çiçek albümü (" + tab.life.flowers + ")"
                onClicked: tab.album = true
            }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: "#a69e89"
                text: "Ziyaretçiler: " + tab.life.visitors.map(v => v.name
                    + (tab.life.guests.includes(v.id) ? " ✓" : " (" + v.trees + ". ağaçta)")).join(" · ")
            }

            Label {
                topPadding: 4
                color: "#d3ae78"
                text: "Ödüller"
            }
            Flow {
                width: parent.width
                spacing: 6
                Repeater {
                    model: tab.life.rewards
                    delegate: OButton {
                        required property var modelData
                        readonly property bool unlocked: tab.life.seen.includes(modelData.id)
                        primary: tab.life.worn.includes(modelData.id)
                        opacity: unlocked ? 1 : 0.45
                        enabled: unlocked
                        label: !unlocked ? modelData.name + " · " + modelData.need + " çiçek"
                            : modelData.name + (tab.life.tone[modelData.id] ? " (" + tab.life.toneName(modelData.id) + ")" : "")
                        onClicked: tab.life.toggleWorn(modelData.id)
                    }
                }
            }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: "#a69e89"
                text: (tab.life.nextReward() ? "Sıradaki: " + tab.life.nextReward() + ".\n" : "")
                    + "Tıkla: tak, rengi varsa sıradaki renk, sonra çıkar."
                    + (tab.life.festiveAllowed && tab.life.festiveDay(tab.now)
                       ? " Yılbaşı beresi açıkken başlıklar görünmez." : "")
            }

            Label {
                topPadding: 4
                color: "#d3ae78"
                text: "Kendi sözlerin: " + tab.life.custom.length + " satır"
            }
            Flow {
                width: parent.width
                spacing: 6
                OButton {
                    label: "Sözlerimi düzenle"
                    onClicked: tab.editLines()
                }
                OButton {
                    label: "Öğrendiklerini düzenle"
                    onClicked: tab.editLearned()
                }
            }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: "#a69e89"
                text: "Her satıra bir söz yaz ve kaydet. Maskot en geç bir dakika içinde görür."
            }
            OSwitch {
                label: "Sohbetten kendiliğinden söz öğrensin"
                checked: tab.life.learn
                onToggled: v => tab.life.allowLearning(v)
            }
            OSwitch {
                label: "Yılbaşı süsü (1 Aralık – 7 Ocak)"
                checked: tab.life.festiveAllowed
                onToggled: v => tab.life.allowFestive(v)
            }
        }
    }
}
