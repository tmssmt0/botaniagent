import QtQuick
import QtQuick.Controls as Controls

// Odak (pomodoro) sekmesi
Flickable {
    id: tab
    required property MascotFocus timer
    signal escaped()
    signal typing()
    signal inputFocus(bool active)
    signal acted()

    clip: true
    contentHeight: page.height
    boundsBehavior: Flickable.StopAtBounds
    Controls.ScrollBar.vertical: OScroll {}

    readonly property var today: timer.today(timer.now)
    readonly property var week: timer.week(timer.now)
    readonly property int busiest: Math.max(1, ...week.map(d => d.count))

    function blur() {
        task.blur();
    }
    function run(action) {
        if (action === "toggle")
            timer.toggle(Date.now());
        else if (action === "skip")
            timer.skip(Date.now());
        else
            timer.stop();
        acted();
    }
    function spent(minutes) {
        const h = Math.floor(minutes / 60), m = minutes % 60;
        return h === 0 ? m + Dil.t(" dk") : h + Dil.t(" sa") + (m ? " " + m + Dil.t(" dk") : "");
    }

    component Label: Text {
        textFormat: Text.PlainText
        color: Tema.cream
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 12
    }

    Column {
        id: page
        width: tab.width - 16
        spacing: 8

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            color: Tema.bronze
            text: tab.timer.name(tab.timer.phase)
                + (tab.timer.phase === "calisma" ? Dil.t(" · tur ") + (tab.timer.done + 1) + "/" + tab.timer.rounds : "")
                + (tab.timer.active && !tab.timer.running ? (tab.timer.waiting ? Dil.t(" · bekliyor") : Dil.t(" · duraklatıldı")) : "")
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: tab.timer.clock
            font.pixelSize: 56
        }
        // Bu dongude biten turlar
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            Repeater {
                model: tab.timer.rounds
                delegate: Rectangle {
                    required property int index
                    width: 10
                    height: 10
                    radius: 3
                    color: index < tab.timer.done ? "#d95d48" : "transparent"
                    border.width: 1
                    border.color: "#d95d48"
                }
            }
        }
        Rectangle {
            width: parent.width
            height: 4
            color: Qt.alpha(Tema.cream, 0.18)
            Rectangle {
                height: parent.height
                width: parent.width * tab.timer.fraction
                color: tab.timer.phase === "calisma" ? Tema.bronze : "#8fa35c"
            }
        }
        OField {
            id: task
            width: parent.width
            placeholder: Dil.t("Ne üzerinde çalışıyorsun?")
            maximumLength: 80
            text: tab.timer.task
            onTextChanged: {
                if (tab.timer.task !== text) {
                    tab.timer.task = text;
                    tab.typing();
                }
            }
            onFinished: tab.timer.changed()
            onAccepted: {
                tab.timer.changed();
                if (!tab.timer.running)
                    tab.run("toggle");
            }
            onEscaped: tab.escaped()
            onInputFocus: active => tab.inputFocus(active)
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8
            OButton {
                primary: true
                label: tab.timer.running ? Dil.t("Duraklat") : !tab.timer.active ? Dil.t("Başlat")
                    : tab.timer.waiting ? (tab.timer.phase === "calisma" ? Dil.t("Tura başla") : Dil.t("Molayı başlat")) : Dil.t("Devam et")
                onClicked: tab.run("toggle")
            }
            OButton {
                visible: tab.timer.active
                label: tab.timer.phase === "calisma" ? Dil.t("Molaya geç") : Dil.t("Molayı atla")
                onClicked: tab.run("skip")
            }
            OButton {
                visible: tab.timer.active
                label: Dil.t("Bitir")
                onClicked: tab.run("stop")
            }
        }

        Label {
            width: parent.width
            topPadding: 6
            color: Tema.bronze
            text: Dil.f("Bugün {n} tur · {sure} · seri {gun} gün", { n: tab.today.count, sure: tab.spent(tab.today.minutes), gun: tab.timer.streak(tab.timer.now) })
        }
        // Son yedi gun
        Row {
            width: parent.width
            height: 62
            Repeater {
                model: tab.week
                delegate: Item {
                    required property var modelData
                    required property int index
                    width: page.width / 7
                    height: 62
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: bar.y - 13
                        visible: parent.modelData.count > 0
                        text: parent.modelData.count
                        font.pixelSize: 10
                    }
                    Rectangle {
                        id: bar
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 18
                        height: Math.max(2, 32 * parent.modelData.count / tab.busiest)
                        y: 46 - height
                        color: parent.index === 6 ? Tema.bronze : Qt.alpha(Tema.bronze, 0.45)
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 48
                        text: parent.modelData.label
                        color: Tema.muted
                        font.pixelSize: 10
                    }
                }
            }
        }

        Label {
            topPadding: 6
            color: Tema.bronze
            text: Dil.t("Ayarlar")
        }
        OStep {
            width: parent.width
            label: Dil.t("Çalışma")
            value: tab.timer.work + Dil.t(" dk")
            onStep: d => tab.timer.setValue("work", tab.timer.work + d * (tab.timer.work + d <= 5 ? 1 : 5))
        }
        OStep {
            width: parent.width
            label: Dil.t("Kısa mola")
            value: tab.timer.shortBreak + Dil.t(" dk")
            onStep: d => tab.timer.setValue("shortBreak", tab.timer.shortBreak + d)
        }
        OStep {
            width: parent.width
            label: Dil.t("Uzun mola")
            value: tab.timer.longBreak + Dil.t(" dk")
            onStep: d => tab.timer.setValue("longBreak", tab.timer.longBreak + d * (tab.timer.longBreak + d <= 5 ? 1 : 5))
        }
        OStep {
            width: parent.width
            label: Dil.t("Uzun moladan önceki tur")
            value: tab.timer.rounds
            onStep: d => tab.timer.setValue("rounds", tab.timer.rounds + d)
        }
        OSwitch {
            label: Dil.t("Mola kendiliğinden başlasın")
            checked: tab.timer.autoBreak
            onToggled: v => tab.timer.setValue("autoBreak", v)
        }
        OSwitch {
            label: Dil.t("Sonraki tur kendiliğinden başlasın")
            checked: tab.timer.autoWork
            onToggled: v => tab.timer.setValue("autoWork", v)
        }
        OSwitch {
            label: Dil.t("Tur ve hatırlatmalarda ses çal")
            checked: tab.timer.sound
            onToggled: v => tab.timer.setValue("sound", v)
        }
        OSwitch {
            label: Dil.t("Çalışırken bildirimleri sustur")
            checked: tab.timer.quiet
            onToggled: v => tab.timer.setValue("quiet", v)
        }
    }
}
