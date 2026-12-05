import QtQuick
import QtQuick.Controls as Controls
import org.kde.plasma.plasma5support as P5Support
import "muzik.js" as Muzik

// Ayar sekmesi: gorunum, ses ve bildirim
Item {
    id: tab
    signal escaped()
    signal typing()
    signal inputFocus(bool active)
    signal play()
    signal exportRequested()
    signal chatRequested()
    signal cardRequested()
    signal importRequested()
    signal importConfirmed()
    signal importCancelled()
    signal checkRequested()
    signal openRequested()
    signal bugRequested()
    signal welcomeRequested()
    signal diagRequested()
    property string missingText: ""
    property string diagStatus: ""
    property string appVersion: ""
    property string latestVersion: ""
    property bool updateAvailable: false
    property bool canCheck: false
    property string backupStatus: ""
    property string importName: ""

    component Label: Text {
        textFormat: Text.PlainText
        color: Tema.cream
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 12
    }

    Flickable {
        anchors.fill: parent
        clip: true
        contentHeight: page.height
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: OScroll {}

        Column {
            id: page
            width: tab.width - 16
            spacing: 6

            Label { color: Tema.bronze; text: Dil.t("Dil") + " / Language" }
            Row {
                spacing: 6
                Repeater {
                    model: Dil.diller
                    delegate: OButton {
                        required property var modelData
                        label: modelData.ad
                        primary: Tema.dil === modelData.kod
                        onClicked: Tema.degistir("dil", modelData.kod)
                    }
                }
            }

            Label { topPadding: 8; color: Tema.bronze; text: Dil.t("Görünüm") }
            Label { text: Dil.t("Renk teması"); color: Tema.muted }
            Flow {
                width: page.width
                spacing: 6
                Repeater {
                    model: Tema.sira
                    delegate: MouseArea {
                        id: swatch
                        required property string modelData
                        readonly property var colors: Tema.paletler[modelData]
                        width: 58
                        height: 40
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Tema.degistir("palet", modelData)
                        Rectangle {
                            anchors.fill: parent
                            radius: Tema.kose / 2
                            color: swatch.colors.ink
                            border.width: Tema.palet === swatch.modelData ? 2 : 1
                            border.color: Tema.palet === swatch.modelData || swatch.containsMouse
                                ? swatch.colors.cream : swatch.colors.muted
                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 7
                                spacing: 3
                                Rectangle { width: 10; height: 10; color: swatch.colors.bronze }
                                Rectangle { width: 10; height: 10; color: swatch.colors.cream }
                                Rectangle { width: 10; height: 10; color: swatch.colors.panel }
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 23
                                text: Dil.t(swatch.colors.ad)
                                color: swatch.colors.cream
                                font.family: "FantasqueSansM Nerd Font"
                                font.pixelSize: 11
                            }
                        }
                    }
                }
            }
            OSwitch {
                width: parent.width
                label: Dil.t("Cadılar Bayramı temasını kendiliğinden aç (20 Ekim – 1 Kasım)")
                checked: Tema.mevsimTema
                onToggled: v => Tema.degistir("mevsimTema", v)
            }
            OStep {
                width: parent.width
                label: Dil.t("Kart saydamlığı")
                value: "%" + Tema.opaklik
                onStep: d => Tema.degistir("opaklik", Tema.opaklik + d * 5)
            }
            OStep {
                width: parent.width
                label: Dil.t("Köşe yuvarlaklığı")
                value: Tema.kose + Dil.t(" px")
                onStep: d => Tema.degistir("kose", Tema.kose + d * 2)
            }

            Label { topPadding: 8; color: Tema.bronze; text: Dil.t("Dans") }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: Tema.gorulen.length ? Dil.t("Hangi uygulamalardan gelen sese dans etsin? Otomatik: müzik gibi görünenlere.")
                                          : Dil.t("Bir şey çal; sesi çalan uygulamalar burada görünür.")
            }
            Repeater {
                model: Tema.gorulen
                delegate: Item {
                    id: appRow
                    required property string modelData
                    width: page.width
                    height: 26
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 100
                        elide: Text.ElideRight
                        text: appRow.modelData
                        color: Tema.cream
                        font.family: "FantasqueSansM Nerd Font"
                        font.pixelSize: 12
                    }
                    OButton {
                        anchors.right: parent.right
                        width: 92
                        label: { const k = Tema.kip(appRow.modelData); return k === "hep" ? Dil.t("Hep") : k === "hic" ? Dil.t("Hiç") : Dil.t("Otomatik"); }
                        primary: Tema.kip(appRow.modelData) === "hep"
                        onClicked: Tema.kipDegistir(appRow.modelData)
                    }
                }
            }

            Label {
                visible: Tema.secili.length > 0
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: Dil.t("Seçtiğin uygulamalar (sesleri gelince hep dans):")
            }
            Repeater {
                model: Tema.secili
                delegate: Item {
                    id: pickedRow
                    required property string modelData
                    width: page.width
                    height: 26
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 100
                        elide: Text.ElideRight
                        text: pickedRow.modelData
                        color: Tema.cream
                        font.family: "FantasqueSansM Nerd Font"
                        font.pixelSize: 12
                    }
                    OButton {
                        anchors.right: parent.right
                        width: 92
                        label: Dil.t("Kaldır")
                        onClicked: Tema.seciliDegistir(pickedRow.modelData)
                    }
                }
            }
            OButton {
                id: addApp
                width: page.width
                label: addPanel.visible ? Dil.t("Listeyi kapat") : Dil.t("Uygulama ekle")
                onClicked: {
                    addPanel.visible = !addPanel.visible;
                    if (addPanel.visible) addReader.refresh();
                }
            }
            Column {
                id: addPanel
                visible: false
                width: page.width
                spacing: 4
                property var apps: []
                Label {
                    width: parent.width
                    wrapMode: Text.Wrap
                    color: Tema.muted
                    text: addPanel.apps.length ? Dil.t("Şu an sesi olan uygulamalar:") : Dil.t("Ses çıkaran uygulama yok. Ses çal ve yeniden aç.")
                }
                Repeater {
                    model: addPanel.apps
                    delegate: Item {
                        id: openRow
                        required property var modelData
                        width: page.width
                        height: 26
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 100
                            elide: Text.ElideRight
                            text: openRow.modelData.ad
                            color: Tema.cream
                            font.family: "FantasqueSansM Nerd Font"
                            font.pixelSize: 12
                        }
                        OButton {
                            anchors.right: parent.right
                            width: 92
                            label: Tema.seciliMi(openRow.modelData.ad) ? Dil.t("Eklendi") : Dil.t("Ekle")
                            primary: Tema.seciliMi(openRow.modelData.ad)
                            onClicked: Tema.seciliDegistir(openRow.modelData.ad)
                        }
                    }
                }
                P5Support.DataSource {
                    id: addReader
                    engine: "executable"
                    connectedSources: []
                    function refresh() { connectSource("pactl list sink-inputs 2>/dev/null # " + Date.now()); }
                    onNewData: (source, data) => {
                        disconnectSource(source);
                        addPanel.apps = Muzik.akislar(data.stdout);
                    }
                }
            }

            Label { topPadding: 8; color: Tema.bronze; text: Dil.t("Ses") }
            OSwitch {
                width: parent.width
                label: Dil.t("Sesleri aç")
                checked: Tema.ses
                onToggled: v => Tema.degistir("ses", v)
            }
            OSwitch {
                width: parent.width
                label: Dil.t("Maskot konuşurken kısa tık sesi")
                checked: Tema.konusmaSesi
                onToggled: v => Tema.degistir("konusmaSesi", v)
            }
            OStep {
                width: parent.width
                label: Dil.t("Ses seviyesi")
                value: "%" + Tema.seviye
                onStep: d => Tema.degistir("seviye", Tema.seviye + d * 10)
            }
            OButton {
                label: Dil.t("Sesi dene")
                onClicked: tab.play()
            }
            Label {
                width: parent.width
                elide: Text.ElideMiddle
                color: Tema.muted
                text: Tema.ozelSes ? Dil.t("Özel ses: ") + Tema.ozelSes.split("/").pop() : Dil.t("Özel ses: yok (sistem sesleri)")
            }
            Row {
                spacing: 6
                OButton {
                    label: Dil.t("Ses dosyası seç")
                    onClicked: filePicker.connectSource("kdialog --getopenfilename \"$HOME\" \"*.ogg *.oga *.wav *.mp3 *.flac *.opus|Audio\" 2>/dev/null # " + Date.now())
                }
                OButton {
                    visible: Tema.ozelSes !== ""
                    label: Dil.t("Kaldır")
                    onClicked: Tema.ozelSesSec("")
                }
            }
            P5Support.DataSource {
                id: filePicker
                engine: "executable"
                connectedSources: []
                onNewData: (source, data) => {
                    disconnectSource(source);
                    const yol = String(data.stdout).trim();
                    if (yol) {
                        Tema.ozelSesSec(yol);
                        tab.play();
                    }
                }
            }

            Label { topPadding: 8; color: Tema.bronze; text: Dil.t("Bildirimler") }
            OSwitch {
                width: parent.width
                label: Dil.t("Sistem bildirimleri (yapılacak soruları)")
                checked: Tema.bildirim
                onToggled: v => Tema.degistir("bildirim", v)
            }
            OSwitch {
                width: parent.width
                label: Dil.t("Hatırlatmalar ben kapatana kadar kalsın")
                checked: Tema.kalici
                onToggled: v => Tema.degistir("kalici", v)
            }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: Dil.t("Maskotun konuşma balonları bu ayardan etkilenmez. Hatırlatmalar her durumda bildirim olarak gelir.")
            }
            Label { topPadding: 8; color: Tema.bronze; text: Dil.t("Yedek") }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: Dil.t("Ayarlarını, bahçeni, listelerini ve başarımlarını bir dosyaya aktar; başka bilgisayarda yükle. Sohbet geçmişi aktarılmaz.")
            }
            Flow {
                width: parent.width
                spacing: 6
                OButton {
                    label: Dil.t("Yedeğe aktar")
                    onClicked: tab.exportRequested()
                }
                OButton {
                    label: Dil.t("Yedekten yükle")
                    onClicked: tab.importRequested()
                }
                OButton {
                    label: Dil.t("Sohbeti dışa aktar")
                    onClicked: tab.chatRequested()
                }
                OButton {
                    label: Dil.t("Bahçe kartını kaydet")
                    onClicked: tab.cardRequested()
                }
            }
            Label {
                visible: tab.importName !== ""
                width: parent.width
                wrapMode: Text.Wrap
                text: Dil.f("{ad} yüklenirse bugünkü bahçen, listelerin ve ayarların değişir. Emin misin?", { ad: tab.importName })
            }
            Flow {
                visible: tab.importName !== ""
                width: parent.width
                spacing: 6
                OButton {
                    primary: true
                    label: Dil.t("Evet, yükle")
                    onClicked: tab.importConfirmed()
                }
                OButton {
                    label: Dil.t("Vazgeç")
                    onClicked: tab.importCancelled()
                }
            }
            Label {
                visible: tab.backupStatus !== ""
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: tab.backupStatus
            }

            Label { topPadding: 8; color: Tema.bronze; text: Dil.t("Sürüm") }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                text: tab.updateAvailable ? Dil.f("Sürüm {v} · yeni sürüm var: {n}", { v: tab.appVersion, n: tab.latestVersion })
                    : Dil.f("Sürüm {v}", { v: tab.appVersion }) + (tab.canCheck && tab.latestVersion !== "" ? " · " + Dil.t("güncel") : "")
            }
            Flow {
                visible: tab.canCheck
                width: parent.width
                spacing: 6
                OButton {
                    visible: tab.updateAvailable
                    primary: true
                    label: Dil.t("Sürüm sayfasını aç")
                    onClicked: tab.openRequested()
                }
                OButton {
                    label: Dil.t("Şimdi denetle")
                    onClicked: tab.checkRequested()
                }
            }
            OSwitch {
                visible: tab.canCheck
                width: parent.width
                label: Dil.t("Yeni sürümü denetle (GitHub'a bağlanır)")
                checked: Tema.guncelleme
                onToggled: v => Tema.degistir("guncelleme", v)
            }
            Label { topPadding: 8; color: Tema.bronze; text: Dil.t("Araçlar ve tanı") }
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                color: tab.missingText !== "" ? Tema.cream : Tema.muted
                text: tab.missingText !== "" ? Dil.t("Eksik araçlar: ") + tab.missingText + ". " + Dil.t("Dağıtımının paket yöneticisinden kurabilirsin.")
                                             : Dil.t("Gerekli araçların hepsi kurulu.")
            }
            OButton {
                label: Dil.t("Tanı bilgisini kopyala")
                onClicked: tab.diagRequested()
            }
            OButton {
                visible: tab.canCheck
                label: Dil.t("Hata bildir (GitHub)")
                onClicked: tab.bugRequested()
            }
            Label {
                visible: tab.canCheck
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: Dil.t("Tanı bilgisini panoya kopyalar ve hata formunu açar; formdaki kutuya yapıştır. Kendiliğinden bir şey gönderilmez.")
            }
            Label {
                visible: tab.diagStatus !== ""
                width: parent.width
                wrapMode: Text.Wrap
                color: Tema.muted
                text: tab.diagStatus
            }
            OButton {
                label: Dil.t("Karşılamayı yeniden göster")
                onClicked: tab.welcomeRequested()
            }
            Item { width: 1; height: 8 }
        }
    }
    function blur() {}
}
