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
        color: Tema.cream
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
        Controls.ScrollBar.vertical: OScroll {}

        Column {
            id: page
            width: tab.width - 16
            spacing: 6

            Label {
                color: Tema.bronze
                text: Dil.t("Maskotun adı")
            }
            OField {
                id: name
                width: parent.width
                placeholder: Dil.t("Bir isim ver, Enter'a bas")
                maximumLength: 20
                text: tab.life.name
                onTextChanged: tab.typing()
                onAccepted: tab.life.rename(text)
                onFinished: if (text !== tab.life.name) tab.life.rename(text)
                onEscaped: tab.escaped()
                onInputFocus: active => tab.inputFocus(active)
            }

            Label {
                color: Tema.bronze
                text: Dil.t("Sana ne diyeyim?")
            }
            OField {
                id: ownerField
                width: parent.width
                placeholder: Dil.t("Adın, Enter'a bas (boşsa: dostum)")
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
                color: Tema.bronze
                text: Dil.t("Beraberliğimiz")
            }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                text: Dil.f("{gun}. gün · {sure} birlikte · bahçede {n} çiçek", { gun: tab.life.days(tab.now), sure: tab.life.span(tab.life.minutes), n: tab.life.flowers })
                    + (tab.life.trees ? Dil.f(", {n} ağaç", { n: tab.life.trees }) : "")
            }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: (tab.life.ripe ? Dil.t("Saksıdaki çiçek açtı, toplanmayı bekliyor")
                    : Dil.f("Saksıdaki çiçek: %{y} · {sure} kaldı", { y: Math.floor(100 * tab.life.growth / tab.life.goal), sure: tab.life.span(tab.life.goal - tab.life.growth) }))
                    + (tab.life.kind ? Dil.t("\nGidişat: ") + Dil.t(Cicek.turAdi[tab.life.kind]) : "")
            }
            Rectangle {
                width: parent.width
                height: 4
                color: Qt.alpha(Tema.cream, 0.18)
                Rectangle {
                    height: parent.height
                    width: parent.width * Math.min(1, tab.life.growth / tab.life.goal)
                    color: "#8fa35c"
                }
            }
            OButton {
                label: Dil.f("Çiçek albümü ({n})", { n: tab.life.flowers })
                onClicked: tab.album = true
            }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: Dil.t("Ziyaretçiler: ") + tab.life.visitors.map(v => v.name
                    + (tab.life.guests.includes(v.id) ? " ✓" : " " + Dil.f("({n}. ağaçta)", { n: v.trees }))).join(" · ")
            }

            Label {
                topPadding: 4
                color: Tema.bronze
                text: Dil.t("Bu hafta: odak turları")
            }
            Row {
                id: weekChart
                width: parent.width
                height: 62
                spacing: 6
                readonly property var days: {
                    const out = [];
                    let top = 1;
                    for (let i = 6; i >= 0; i--) {
                        const at = tab.now - i * 86400000;
                        const n = Tema.odakGunleri[Tema.gunAnahtari(at)] || 0;
                        top = Math.max(top, n);
                        out.push({ n: n, at: at });
                    }
                    return { list: out, top: top };
                }
                Repeater {
                    model: weekChart.days.list
                    delegate: Item {
                        id: dayCol
                        required property var modelData
                        width: (weekChart.width - 36) / 7
                        height: weekChart.height
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: dayBar.y - 14
                            visible: dayCol.modelData.n > 0
                            text: dayCol.modelData.n
                            color: Tema.cream
                            font.family: "FantasqueSansM Nerd Font"
                            font.pixelSize: 10
                        }
                        Rectangle {
                            id: dayBar
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: parent.width * 0.6
                            height: dayCol.modelData.n > 0 ? 4 + 30 * dayCol.modelData.n / weekChart.days.top : 2
                            y: 44 - height
                            color: dayCol.modelData.n > 0 ? Tema.bronze : Qt.alpha(Tema.cream, 0.25)
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 48
                            text: Qt.locale(Tema.dil === "en" ? "en_US" : "tr_TR").dayName(new Date(dayCol.modelData.at).getDay(), Locale.NarrowFormat)
                            color: Tema.muted
                            font.family: "FantasqueSansM Nerd Font"
                            font.pixelSize: 10
                        }
                    }
                }
            }

            Label {
                topPadding: 4
                color: Tema.bronze
                text: Dil.t("Ödüller")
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
                        label: !unlocked ? Dil.f("{ad} · {n} çiçek", { ad: modelData.name, n: modelData.need })
                            : modelData.name + (tab.life.tone[modelData.id] ? " (" + tab.life.toneName(modelData.id) + ")" : "")
                        onClicked: tab.life.toggleWorn(modelData.id)
                    }
                }
            }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: (tab.life.nextReward() ? Dil.t("Sıradaki: ") + tab.life.nextReward() + ".\n" : "")
                    + Dil.t("Tıkla: tak, rengi varsa sıradaki renk, sonra çıkar.")
                    + (tab.life.festiveAllowed && tab.life.festiveDay(tab.now)
                       ? Dil.t(" Yılbaşı beresi açıkken başlıklar görünmez.") : "")
            }

            Label { topPadding: 4; color: Tema.bronze; text: Dil.t("Sevdiğin sanatçılar") }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: Dil.t("Bunlardan biri çalınca maskot özel bir söz söyler.")
            }
            Repeater {
                model: Tema.sanatcilar
                delegate: Item {
                    id: artistRow
                    required property string modelData
                    width: page.width
                    height: 26
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 100
                        elide: Text.ElideRight
                        text: artistRow.modelData
                        color: Tema.cream
                        font.family: "FantasqueSansM Nerd Font"
                        font.pixelSize: 12
                    }
                    OButton {
                        anchors.right: parent.right
                        width: 92
                        label: Dil.t("Kaldır")
                        onClicked: Tema.sanatciSil(artistRow.modelData)
                    }
                }
            }
            Row {
                width: page.width
                spacing: 6
                OField {
                    id: artistField
                    width: parent.width - 98
                    maximumLength: 40
                    placeholder: Dil.t("Sanatçı adı")
                    onInputFocus: active => tab.inputFocus(active)
                    onAccepted: { Tema.sanatciEkle(text); text = ""; tab.typing(); }
                }
                OButton {
                    width: 92
                    label: Dil.t("Ekle")
                    onClicked: { Tema.sanatciEkle(artistField.text); artistField.text = ""; }
                }
            }

            Label { topPadding: 4; color: Tema.bronze; text: Dil.t("Doğum günün") }
            Row {
                width: page.width
                spacing: 6
                OField {
                    id: birthField
                    width: 120
                    maximumLength: 5
                    placeholder: Dil.t("GG.AA (ör. 14.03)")
                    text: Tema.dogum
                    onInputFocus: active => tab.inputFocus(active)
                    onAccepted: { Tema.dogumYaz(text); text = Tema.dogum; tab.typing(); }
                    onFinished: { Tema.dogumYaz(text); text = Tema.dogum; }
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 126
                    wrapMode: Text.Wrap
                    color: Tema.muted
                    text: Dil.t("O gün maskot seni kutlar.")
                }
            }

            Label { topPadding: 4; color: Tema.bronze; text: Dil.t("Başarımlar") }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: Dil.f("Odak turu: {a}, bitirilen iş: {b}, seri: {c}", { a: Tema.sayac.odak, b: Tema.sayac.is, c: Tema.seri })
            }
            Repeater {
                model: Tema.basarimListesi
                delegate: Item {
                    id: achRow
                    required property var modelData
                    readonly property bool done: !!Tema.basarimlar[modelData.id]
                    width: page.width
                    height: 22
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        elide: Text.ElideRight
                        text: (achRow.done ? "★ " : "☆ ") + (achRow.done || !achRow.modelData.gizli ? Dil.t(achRow.modelData.ad) : "???") + (achRow.done ? "" : achRow.modelData.gizli ? "  ·  ???" : "  ·  " + Dil.t(achRow.modelData.ipucu))
                        color: achRow.done ? Tema.cream : Tema.muted
                        font.family: "FantasqueSansM Nerd Font"
                        font.pixelSize: 12
                    }
                }
            }

            Label {
                topPadding: 4
                color: Tema.bronze
                text: Dil.t("Başarım ödülleri")
            }
            Flow {
                width: parent.width
                spacing: 6
                Repeater {
                    model: tab.life.specials
                    delegate: OButton {
                        required property var modelData
                        readonly property bool unlocked: tab.life.seen.includes(modelData.id)
                        readonly property var ach: Tema.basarimListesi.find(b => b.id === modelData.ach)
                        primary: tab.life.worn.includes(modelData.id)
                        opacity: unlocked ? 1 : 0.45
                        enabled: unlocked
                        label: unlocked ? modelData.name : ach.gizli ? "??? · " + Dil.t(ach.ipucu) : modelData.name + " · " + Dil.t(ach.ipucu)
                        onClicked: tab.life.toggleWorn(modelData.id)
                    }
                }
            }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: Dil.t("Başarım kazandıkça açılır. Tıkla: tak, tekrar tıkla: çıkar.")
            }

            Label {
                topPadding: 4
                color: Tema.bronze
                text: Dil.f("Kendi sözlerin: {n} satır", { n: tab.life.custom.length })
            }
            Flow {
                width: parent.width
                spacing: 6
                OButton {
                    label: Dil.t("Sözlerimi düzenle")
                    onClicked: tab.editLines()
                }
                OButton {
                    label: Dil.t("Öğrendiklerini düzenle")
                    onClicked: tab.editLearned()
                }
            }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: Dil.t("Her satıra bir söz yaz ve kaydet. Maskot en geç bir dakika içinde görür.")
            }
            OSwitch {
                label: Dil.t("Sohbetten kendiliğinden söz öğrensin")
                checked: tab.life.learn
                onToggled: v => tab.life.allowLearning(v)
            }
            OSwitch {
                label: Dil.t("Mola başında küçük öneriler (su, gerinme)")
                checked: Tema.molaOneri
                onToggled: v => Tema.degistir("molaOneri", v)
            }
            OSwitch {
                label: Dil.t("Mevsim süsleri (mevsimler, yılbaşı, Cadılar Bayramı)")
                checked: tab.life.festiveAllowed
                onToggled: v => tab.life.allowFestive(v)
            }
        }
    }
}
