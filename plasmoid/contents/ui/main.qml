import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.taskmanager as TaskManager
import org.kde.notification
import org.kde.notificationmanager as Notices
import "hatirlatma.js" as Zaman
import "surum.js" as Surum

PlasmoidItem {
    id: root

    readonly property color bronze: Tema.bronze
    readonly property color cream: Tema.cream
    readonly property color muted: Tema.muted
    readonly property color danger: "#d78f79"
    // Kartin zemin saydamligi (1 = opak)
    readonly property color card: Qt.alpha(Tema.ink, Tema.kartOpaklik)
    readonly property string family: "FantasqueSansM Nerd Font"

    property string session: ""
    property string pending: ""

    // Kart kapaliyken yalnizca maskot durur
    property bool open: false
    property bool unread: false
    signal focusInput()
    signal blurInput()

    // 0 sohbet, 1 hatirlatma, 2 odak, 3 maskot, 4 yapilacaklar
    property int tab: 0
    function setOpen(value) {
        // Yanit geldiyse kart sohbetle acilir
        if (value && unread)
            tab = 0;
        open = value;
        if (value) {
            if (tab === 0)
                unread = false;
            Qt.callLater(focusInput);
        } else {
            blurInput();
        }
    }
    function showTab(index) {
        if (index !== tab)
            blurInput();
        tab = index;
        if (index === 0)
            unread = false;
        if (open)
            Qt.callLater(focusInput);
        else
            setOpen(true);
        stillHere();
    }
    // Yazi alani etkinken masaustu klavye girdisini kabul eder
    function wantKeyboard(active) {
        Plasmoid.status = active ? PlasmaCore.Types.AcceptingInputStatus : PlasmaCore.Types.PassiveStatus;
    }

    // Bir sure yazilmazsa kart kapanir. Fare karttayken, is surerken veya dosya secilirken kapanmaz.
    // Konusma varsa okumaya zaman kalsin diye sure uzundur. Yazilan taslak ve sohbet silinmez.
    property bool pointerOnCard: false
    readonly property int idleLimit: tab === 0 && messages.count > 0 ? 120000 : 60000
    function stillHere() {
        if (idle.running)
            idle.restart();
    }
    onAttachmentsChanged: stillHere()
    Timer {
        id: idle
        interval: root.idleLimit
        running: root.open && root.pending === "" && root.picking === "" && !root.pointerOnCard
        onTriggered: root.setOpen(false)
    }

    Calar { id: nowPlaying }
    readonly property bool musicPlaying: nowPlaying.music
    // Toplanan cicegin hatirasina yazilir
    readonly property string songNow: musicPlaying && nowPlaying.player && nowPlaying.player.track
        ? (nowPlaying.player.artist ? nowPlaying.player.artist + " – " : "") + nowPlaying.player.track : ""

    // Etkin bir pencere maskotu tamamen ortuyorsa animasyon durur
    property rect mascotArea: Qt.rect(0, 0, 0, 0)
    property bool covered: false
    TaskManager.VirtualDesktopInfo { id: desktops }
    TaskManager.ActivityInfo { id: activities }
    TaskManager.TasksModel {
        id: tasks
        filterByVirtualDesktop: true
        virtualDesktop: desktops.currentDesktop
        filterByActivity: true
        activity: activities.currentActivity
        groupMode: TaskManager.TasksModel.GroupDisabled
    }
    Instantiator {
        id: taskList
        model: tasks
        delegate: QtObject {
            required property var model
            readonly property bool minimized: model.IsMinimized === true
            readonly property bool active: model.IsActive === true
            readonly property bool fullscreen: model.IsFullScreen === true
            readonly property rect area: model.Geometry !== undefined ? model.Geometry : Qt.rect(0, 0, 0, 0)
        }
    }
    function checkCovered() {
        let anyActive = false;
        let hidden = false;
        const m = mascotArea;
        for (let i = 0; i < taskList.count; i++) {
            const w = taskList.objectAt(i);
            if (!w || w.minimized)
                continue;
            anyActive = anyActive || w.active;
            const a = w.area;
            if (a.x <= m.x && a.y <= m.y && a.x + a.width >= m.x + m.width && a.y + a.height >= m.y + m.height)
                hidden = true;
        }
        // Hicbir pencere etkin degilse masaustu gorunuyor sayilir ("masaustunu goster")
        covered = hidden && anyActive;
    }
    Timer {
        interval: 2000
        running: !root.open
        repeat: true
        triggeredOnStart: true
        onTriggered: root.checkCovered()
    }

    // Maskotun hafizasi; yeniden baslatmada korunur
    MascotLife {
        id: life
        song: root.songNow
        onChanged: if (root.lifeLoaded) Plasmoid.configuration.mascot = save()
    }
    property bool lifeLoaded: false
    readonly property MascotLife mascotLife: life
    // Ilk acilis: kayit yoksa karsilama gosterilir (eski kullanicilarda sessizce kapanir)
    property bool welcome: false
    Component.onCompleted: {
        const fresh = !Plasmoid.configuration.karsilandi && Plasmoid.configuration.mascot === "" && Plasmoid.configuration.gorunum === "";
        if (!Plasmoid.configuration.karsilandi && !fresh)
            Plasmoid.configuration.karsilandi = true;
        welcome = fresh;
        if (fresh)
            Qt.callLater(() => root.setOpen(true));
        Tema.yukle(Plasmoid.configuration.gorunum);
        life.load(Plasmoid.configuration.mascot, Date.now());
        lifeLoaded = true;
        Plasmoid.configuration.mascot = life.save();
        agenda.load(Plasmoid.configuration.reminders);
        pomodoro.load(Plasmoid.configuration.pomodoro, Date.now());
        pomodoroLoaded = true;
        syncQuiet();
        readLines();
        todoList.load(Plasmoid.configuration.todos);
        todoLoaded = true;
        loadChat();
        firstCheck.start();
        backup.connectSource(backupCommand + "oku");
    }
    // Tasima yedegi: ayar ve hafizayi dosyaya aktarir / dosyadan yukler (sohbet gecmisi haric)
    readonly property string moveCommand: "\"$HOME/.local/bin/botaniagent-tasi\" "
    property string backupStatus: ""
    property var pendingImport: null
    property string pendingName: ""
    function exportBackup() {
        const data = JSON.stringify({ surum: 1, tarih: new Date().toISOString().slice(0, 10), mascot: life.save(),
                                      todos: todoList.save(), reminders: agenda.save(), pomodoro: pomodoro.save(), gorunum: Tema.kaydet() });
        const b64 = Qt.btoa(unescape(encodeURIComponent(data)));
        if (b64.length > 90000) {
            backupStatus = Dil.t("Yedek çok büyük, aktarılamadı.");
            return;
        }
        backupStatus = Dil.t("Dosya penceresi açıldı...");
        mover.connectSource(moveCommand + "yaz '" + b64 + "' # " + Date.now());
    }
    // Sohbeti metin dosyasi olarak aktarir (en yeni mesajlar sigdigi kadar)
    function exportChat() {
        const names = { me: Dil.t("Sen"), claude: "Claude", action: "·", error: "!" };
        const lines = [];
        let size = 0, cut = false;
        for (let i = messages.count - 1; i >= 0; i--) {
            const item = messages.get(i);
            const text = (item.who === "action" || item.who === "error" ? names[item.who] + " " : "**" + (names[item.who] || item.who) + ":** ") + item.body;
            const bytes = unescape(encodeURIComponent(text)).length + 2;
            if (size + bytes > 60000) {
                cut = true;
                break;
            }
            size += bytes;
            lines.unshift(text);
        }
        if (lines.length === 0) {
            backupStatus = Dil.t("Dışa aktarılacak sohbet yok.");
            return;
        }
        const head = "# " + Dil.t("Botaniagent sohbeti") + " – " + new Date().toISOString().slice(0, 10) + "\n\n"
            + (cut ? "_" + Dil.t("Eski mesajlar sığmadı; en yeniler yazıldı.") + "_\n\n" : "");
        backupStatus = Dil.t("Dosya penceresi açıldı...");
        mover.connectSource(moveCommand + "metin '" + Qt.btoa(unescape(encodeURIComponent(head + lines.join("\n\n") + "\n"))) + "' # " + Date.now());
    }
    // Bahce kartini PNG olarak aktarir: gecici yol alinir, kart cizilip kaydedilir, sonra kaydet penceresi acilir
    property string cardPath: ""
    function exportGarden() {
        backupStatus = Dil.t("Kart hazırlanıyor...");
        mover.connectSource(moveCommand + "gecici # " + Date.now());
    }
    function startCard(path) {
        cardPath = String(path || "");
        if (!/^\/[A-Za-z0-9_\/.-]+\.png$/.test(cardPath)) {
            backupStatus = Dil.t("Dosya işlemi başarısız.");
            return;
        }
        cardLoader.active = true;
        cardTimer.restart();
    }
    function saveCard() {
        const item = cardLoader.item;
        const ok = !!item && item.grabToImage(result => {
            cardLoader.active = false;
            if (result.saveToFile(root.cardPath))
                mover.connectSource(root.moveCommand + "resim '" + root.cardPath + "' # " + Date.now());
            else
                root.backupStatus = Dil.t("Dosya işlemi başarısız.");
        });
        if (!ok) {
            cardLoader.active = false;
            backupStatus = Dil.t("Dosya işlemi başarısız.");
            mover.connectSource(moveCommand + "resim '" + cardPath + "' # " + Date.now());
        }
    }
    Timer {
        id: cardTimer
        interval: 700
        onTriggered: root.saveCard()
    }
    Loader {
        id: cardLoader
        active: false
        x: -4000
        sourceComponent: Rectangle {
            width: cardScene.width + 24
            height: cardScene.height + 46
            color: Tema.ink
            MascotScene {
                id: cardScene
                x: 12
                y: 12
                life: root.mascotLife
                paused: true
            }
            Text {
                x: 12
                y: cardScene.height + 20
                width: parent.width - 24
                elide: Text.ElideRight
                color: Tema.cream
                font.family: "FantasqueSansM Nerd Font"
                font.pixelSize: 12
                textFormat: Text.PlainText
                text: root.mascotLife.name + (root.mascotLife.name ? " · " : "") + root.mascotLife.summary(Date.now())
            }
        }
    }
    function importBackup() {
        pendingImport = null;
        backupStatus = Dil.t("Dosya penceresi açıldı...");
        mover.connectSource(moveCommand + "oku # " + Date.now());
    }
    function cancelImport() {
        pendingImport = null;
        backupStatus = "";
    }
    // Onaylaninca yedegin icerigi bugunku ayar ve hafizanin yerine gecer
    function applyImport() {
        const v = pendingImport;
        pendingImport = null;
        if (!v)
            return;
        Plasmoid.configuration.gorunum = v.gorunum;
        Tema.yukle(v.gorunum);
        life.load(v.mascot, Date.now());
        Plasmoid.configuration.mascot = life.save();
        agenda.load(v.reminders);
        pomodoro.load(v.pomodoro, Date.now());
        todoList.load(v.todos);
        Plasmoid.configuration.todos = todoList.save();
        Plasmoid.configuration.reminders = agenda.save();
        Plasmoid.configuration.pomodoro = pomodoro.save();
        Plasmoid.configuration.gorunum = Tema.kaydet();
        backupStatus = Dil.t("Yedek yüklendi.");
    }
    P5Support.DataSource {
        id: mover
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source);
            let r = null;
            try {
                r = JSON.parse(String(data.stdout).trim());
            } catch (e) {
                root.backupStatus = Dil.t("Dosya işlemi başarısız.");
                return;
            }
            if (r.durum === "iptal") {
                root.backupStatus = "";
            } else if (r.durum === "hata") {
                root.backupStatus = Dil.t("Hata: ") + String(r.neden || "").slice(0, 80);
            } else if (source.indexOf(" gecici ") >= 0) {
                root.startCard(r.yol);
            } else if (source.indexOf(" metin ") >= 0) {
                root.backupStatus = Dil.t("Sohbet yazıldı: ") + String(r.dosya || "").split("/").pop();
            } else if (source.indexOf(" resim ") >= 0) {
                root.backupStatus = Dil.t("Kart yazıldı: ") + String(r.dosya || "").split("/").pop();
            } else if (source.indexOf(" yaz ") >= 0) {
                root.backupStatus = Dil.t("Yedek yazıldı: ") + String(r.dosya || "").split("/").pop();
            } else if (r.veri) {
                root.pendingImport = r.veri;
                root.pendingName = String(r.dosya || "");
                root.backupStatus = "";
            }
        }
    }

    // Gerekli araclar ve tani raporu
    readonly property string diagCommand: "\"$HOME/.local/bin/botaniagent-tani\" "
    property var missingTools: []
    property string diagStatus: ""
    readonly property var toolReasons: ({ claude: "sohbet", python3: "arka uç", kdialog: "dosya pencereleri",
        "pw-play": "sesler", pactl: "dans için ses akışı", curl: "sürüm denetimi", "xdg-open": "bağlantı açma", busctl: "tarayıcıdaki şarkı bilgisi" })
    readonly property string missingText: missingTools.map(n => n + " (" + Dil.t(toolReasons[n] || "") + ")").join(", ")
    readonly property string welcomeWarning: missingTools.length === 0 ? ""
        : missingTools.includes("claude") ? Dil.t("Claude Code bulunamadı: sohbet çalışmaz. Kurulum adımları için README'ye bak.")
        : Dil.t("Bazı araçlar eksik; ayrıntı Ayar sekmesinde.")
    function checkTools() {
        diag.connectSource(diagCommand + "kontrol # " + Date.now());
    }
    function copyDiag() {
        const v = String(appVersion || "").replace(/[^0-9A-Za-z._-]/g, "") || "?";
        diagStatus = "";
        diag.connectSource(diagCommand + "rapor " + v + " " + Tema.dil + " # " + Date.now());
    }
    P5Support.DataSource {
        id: diag
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source);
            let r = null;
            try {
                r = JSON.parse(String(data.stdout).trim());
            } catch (e) {
                return;
            }
            if (source.indexOf(" kontrol ") >= 0)
                root.missingTools = Array.isArray(r.eksik) ? r.eksik.filter(x => typeof x === "string").slice(0, 12) : [];
            else
                root.diagStatus = r.durum === "tamam" ? Dil.t("Tanı bilgisi panoya kopyalandı.") : Dil.t("Panoya kopyalanamadı.");
        }
    }
    Timer {
        interval: 3000
        running: true
        onTriggered: root.checkTools()
    }

    // Surum denetimi: GitHub etiketlerine bakar (yalnizca depo adresi metadata'da varsa)
    readonly property string appVersion: String(Plasmoid.metaData.version || "")
    readonly property string repoName: Surum.depoAdi(Plasmoid.metaData.website)
    property string latestVersion: ""
    readonly property bool updateAvailable: latestVersion !== "" && Surum.yeniMi(appVersion, latestVersion)
    function checkUpdate() {
        if (!Tema.guncelleme || repoName === "")
            return;
        updater.connectSource("curl -fsS --max-time 8 -H 'Accept: application/vnd.github+json' 'https://api.github.com/repos/"
            + repoName + "/tags?per_page=30' 2>/dev/null # " + Date.now());
    }
    function reportBug() {
        copyDiag();
        if (repoName !== "")
            opener.connectSource("xdg-open 'https://github.com/" + repoName + "/issues/new?template=hata.yml' # " + Date.now());
    }
    function openReleases() {
        if (repoName !== "")
            opener.connectSource("xdg-open 'https://github.com/" + repoName + "/releases' # " + Date.now());
    }
    P5Support.DataSource {
        id: opener
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => disconnectSource(source)
    }
    P5Support.DataSource {
        id: updater
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source);
            root.latestVersion = Surum.enYeni(String(data.stdout));
            if (root.updateAvailable && Tema.guncelGorulen !== root.latestVersion) {
                life.tell(Dil.f("Yeni sürüm çıktı: {v}. Ayar sekmesinden bakabilirsin.", { v: root.latestVersion }));
                Tema.guncelGoruldu(root.latestVersion);
            }
        }
    }
    Timer {
        interval: 12 * 3600 * 1000
        running: Tema.guncelleme && root.repoName !== ""
        repeat: true
        onTriggered: root.checkUpdate()
    }
    Timer {
        interval: 20000
        running: true
        onTriggered: root.checkUpdate()
    }

    // Yedek (bahce, yapilacaklar, hatirlatmalar): acilista gerekirse geri yukler, sonra saatte bir yazar
    readonly property string backupCommand: "\"$HOME/.local/bin/botaniagent-yedek\" "
    property string backupHour: ""
    property bool backupChecked: false
    function backUp(now) {
        const hour = Qt.formatDateTime(new Date(now), "yyyy-MM-dd HH");
        if (!backupChecked || backupHour === hour)
            return;
        backupHour = hour;
        backup.connectSource(backupCommand + "al # " + hour);
    }
    // Listeler yalnizca bahce geri yuklendiyse (kayit kaybolmus veya eskiyse) yedekten alinir
    function restoreBackup(text, now) {
        let saved = null;
        try {
            saved = JSON.parse(text);
        } catch (e) {
            return;
        }
        if (!saved || !life.restore(saved.mascot, now))
            return;
        if (saved.todos) {
            todoList.load(saved.todos);
            Plasmoid.configuration.todos = todoList.save();
        }
        if (saved.reminders) {
            agenda.load(saved.reminders);
            Plasmoid.configuration.reminders = agenda.save();
        }
    }
    P5Support.DataSource {
        id: backup
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source);
            if (!source.endsWith("oku"))
                return;
            root.restoreBackup(String(data.stdout).trim(), Date.now());
            root.backupChecked = true;
        }
    }
    readonly property MascotReminders mascotAgenda: agenda
    readonly property MascotFocus mascotTimer: pomodoro
    property double now: Date.now()

    // Kullanicinin soz dosyasi ve sohbetten ogrenilen sozler
    readonly property string linesFile: "\"$HOME/.config/botaniagent/sozler.txt\""
    readonly property string learnedFile: "\"$HOME/.config/botaniagent/ogrenilen.txt\""
    function readLines() {
        lines.connectSource("for f in " + linesFile + " " + learnedFile
            + "; do head -c 65536 \"$f\"; echo; done 2>/dev/null");
    }
    P5Support.DataSource {
        id: lines
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source);
            life.readCustom(data.stdout);
        }
    }
    function editFile(file) {
        shell.connectSource("systemd-run --user --quiet --collect kate " + file + " # " + Date.now());
    }

    // Pil: yalnizca azaldiginda maskot yorulur
    property int batteryPercent: -1
    property string batteryState: ""
    readonly property bool batteryLow: batteryState === "Discharging" && batteryPercent >= 0 && batteryPercent <= 20
    property bool wasLow: false
    function readBattery(text) {
        const parts = String(text).trim().split("\n");
        batteryPercent = parts.length >= 2 ? Number(parts[0]) : -1;
        batteryState = parts.length >= 2 ? parts[1] : "";
        if (batteryLow) {
            wasLow = true;
        } else if (wasLow && batteryState !== "Discharging") {
            wasLow = false;
            life.charged();
        }
    }
    P5Support.DataSource {
        id: battery
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source);
            root.readBattery(data.stdout);
        }
    }
    Timer {
        interval: 30000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: battery.connectSource('for b in /sys/class/power_supply/BAT*; do cat "$b/capacity" "$b/status"; break; done 2>/dev/null')
    }

    Connections {
        target: Tema
        function onChanged() { Plasmoid.configuration.gorunum = Tema.kaydet(); }
    }
    // Bildirim ve ses: pencereler maskotu orterken de haber ulassin
    Component {
        id: noticeMaker
        Notification {
            componentName: "plasma_workspace"
            eventId: "notification"
            iconName: "appointment-reminder"
            autoDelete: true
        }
    }
    function notify(title, body, urgent) {
        const safe = String(body).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
        if (!Tema.bildirim && !urgent)
            return;
        const notice = noticeMaker.createObject(root, { title: title, text: safe,
            urgency: urgent ? Notification.CriticalUrgency : Notification.NormalUrgency });
        notice.sendEvent();
    }
    P5Support.DataSource {
        id: player
        engine: "executable"
        connectedSources: []
        onNewData: source => disconnectSource(source)
    }
    // Acik bildirimler; balondan cevap verilince kapatilir
    property var notices: ({})
    function dismiss(key) {
        const notice = notices[key];
        delete notices[key];
        try {
            if (notice)
                notice.close();
        } catch (e) {
            // kendiliginden kapanip silinmis bildirim
        }
    }
    Component {
        id: remindMaker
        Notification {
            id: remind
            property int reminder: 0
            componentName: "plasma_workspace"
            eventId: "notification"
            iconName: "appointment-reminder"
            urgency: Tema.kalici ? Notification.CriticalUrgency : Notification.NormalUrgency
            autoDelete: true
            actions: [
                NotificationAction { label: Dil.t("Tamam"); onActivated: root.answerReminder(remind.reminder, "tamam") },
                NotificationAction { label: Dil.t("10 dk sonra"); onActivated: root.answerReminder(remind.reminder, "10") },
                NotificationAction { label: Dil.t("1 saat sonra"); onActivated: root.answerReminder(remind.reminder, "60") }
            ]
        }
    }
    function announceReminder(item, late) {
        const safe = item.text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
        const notice = remindMaker.createObject(root, { reminder: item.id,
            title: late ? Dil.t("Gecikmiş hatırlatma") : Dil.t("Hatırlatma"), text: safe });
        notices["r" + item.id] = notice;
        notice.sendEvent();
    }
    // Yalnizca hala calan hatirlatma cevaplanir
    function answerReminder(id, choice) {
        if (!agenda.items.some(r => r.id === id && r.ringing))
            return;
        if (choice === "tamam")
            agenda.done(id, Date.now());
        else
            agenda.snooze(id, Number(choice), Date.now());
        dismiss("r" + id);
    }
    // Maskot konusurken kisa tik (ayardan acilir)
    function talkSound() {
        if (Tema.ses && Tema.konusmaSesi)
            player.connectSource(Tema.sesKomutu(String(Qt.resolvedUrl("../sounds/tik.wav")).replace("file://", "")) + " # " + Date.now());
    }
    function chime(name) {
        if (pomodoro.sound && Tema.ses)
            player.connectSource(Tema.sesKomutu(Tema.sesYolu(name)) + " # " + Date.now());
    }

    // Hatirlatmalar
    MascotReminders {
        id: agenda
        onChanged: Plasmoid.configuration.reminders = save()
        onFired: (item, late) => {
            root.announceReminder(item, late);
            root.chime("alarm-clock-elapsed");
        }
        onNagged: list => {
            for (const item of list) {
                root.dismiss("r" + item.id);
                root.announceReminder(item, false);
            }
            root.chime("alarm-clock-elapsed");
        }
    }
    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: {
            root.now = Date.now();
            agenda.check(root.now);
            todoList.expire(root.now);
        }
    }

    // Pomodoro
    property bool pomodoroLoaded: false
    property var focusAlert: null
    MascotFocus {
        id: pomodoro
        onChanged: if (root.pomodoroLoaded) {
            Plasmoid.configuration.pomodoro = save();
            root.syncQuiet();
        }
        onWorkDone: { life.focusDone(); root.progress("odak"); }
        onPhaseEnded: (finished, next, started) => root.phaseOver(finished, next, started)
        onRoundClosed: task => root.askAfterFocus(task)
    }
    Timer {
        interval: 500
        running: pomodoro.running
        repeat: true
        triggeredOnStart: true
        onTriggered: pomodoro.tick(Date.now())
    }
    function phaseOver(finished, next, started) {
        let title, body, buttons;
        if (next === "") {
            title = Dil.t("Tur yarıda kaldı");
            body = Dil.t("Bilgisayar uyurken süre geçti, saymadım.");
            buttons = [{ id: "tamam", label: Dil.t("Tamam") }];
        } else if (finished === "calisma") {
            title = Dil.t("Tur bitti!");
            body = pomodoro.name(next) + Dil.t(" zamanı: ") + pomodoro.minutesOf(next) + Dil.t(" dk") + (started ? Dil.t(" (başladı)") : "") + ".";
            buttons = started ? [{ id: "tamam", label: Dil.t("Tamam") }, { id: "atla", label: Dil.t("Molayı atla") }]
                              : [{ id: "basla", label: Dil.t("Molayı başlat") }, { id: "bitir", label: Dil.t("Bitir") }];
        } else {
            title = Dil.t("Mola bitti!");
            body = started ? Dil.t("Yeni tur başladı, hadi bakalım.") : Dil.t("Hazır olunca yeni tura başlayalım.");
            buttons = started ? [{ id: "tamam", label: Dil.t("Tamam") }]
                              : [{ id: "basla", label: Dil.t("Tura başla") }, { id: "bitir", label: Dil.t("Bitir") }];
        }
        focusAlert = { title: title, body: body, buttons: buttons, passing: started };
        notify(title, body, false);
        chime("completion-success");
    }
    // Sonraki tur kendiliginden basladiysa uyari bir sure sonra kaybolur
    Timer {
        interval: 30000
        running: !!root.focusAlert && root.focusAlert.passing
        onTriggered: root.focusAlert = null
    }

    // Yapilacaklar ve maskotun sorulari
    property bool todoLoaded: false
    readonly property MascotTodo mascotTodo: todoList
    MascotTodo {
        id: todoList
        focused: pomodoro.phase === "calisma" && !pomodoro.waiting ? pomodoro.task : ""
        onFocusedChanged: {
            const held = holdFocused();
            if (held)
                root.dismiss("t" + held);
        }
        onChanged: if (root.todoLoaded) Plasmoid.configuration.todos = save()
        onFinished: (text, cleared) => root.taskFinished(text, cleared)
    }
    MascotReport {
        id: reporter
        todo: todoList
        reminders: agenda
        timer: pomodoro
        life: root.mascotLife
    }
    property var report: null        // gosterilen ozet veya karne
    property string askTitle: ""
    property bool celebrating: false
    // Gizli: ↑ ↑ ↓ ↓ ← → ← → B A (sohbet kutusuna yazarken)
    readonly property var konamiKeys: [Qt.Key_Up, Qt.Key_Up, Qt.Key_Down, Qt.Key_Down, Qt.Key_Left, Qt.Key_Right,
                                       Qt.Key_Left, Qt.Key_Right, Qt.Key_B, Qt.Key_A]
    property int konamiStep: 0
    // Tus dizisi tamamlandiysa true; son "a" yazilmasin diye
    function konami(key) {
        if ([Qt.Key_Shift, Qt.Key_Control, Qt.Key_Alt, Qt.Key_Meta].includes(key))
            return false;
        if (key === konamiKeys[konamiStep])
            konamiStep++;
        else
            konamiStep = key === konamiKeys[0] ? 1 : 0;
        if (konamiStep < konamiKeys.length)
            return false;
        konamiStep = 0;
        celebrating = true;
        party.interval = 10000;
        party.restart();
        life.tell(Dil.sozler.konami[Math.floor(Math.random() * Dil.sozler.konami.length)]);
        if (Tema.ses)
            player.connectSource(Tema.sesKomutu(String(Qt.resolvedUrl("../sounds/gizli.wav")).replace("file://", "")) + " # " + Date.now());
        progress("konami");
        return true;
    }
    Timer {
        id: party
        onTriggered: root.celebrating = false
    }
    // Fare ustundeyken anilacak en eski is
    readonly property var oldTask: {
        const open = todoList.pending(root.now).slice().sort((a, b) => a.added - b.added);
        return open.length ? { text: open[0].text, days: todoList.waitDays(open[0], root.now) } : null;
    }
    function ding(name) {
        if (todoList.sound && Tema.ses)
            player.connectSource(Tema.sesKomutu(Tema.sesYolu(name)) + " # " + Date.now());
    }
    Component {
        id: askMaker
        Notification {
            id: ask
            property int task: 0
            componentName: "plasma_workspace"
            eventId: "notification"
            iconName: "checkbox"
            autoDelete: true
            actions: [
                NotificationAction { label: Dil.t("✓ Yaptım"); onActivated: root.answerNotice(ask.task, "yaptim") },
                NotificationAction { label: Dil.t("✗ Henüz değil"); onActivated: root.answerNotice(ask.task, "degil") }
            ]
        }
    }
    // Calisma turu kapanan is hemen sorulur
    function askAfterFocus(task) {
        const now = Date.now(), previous = todoList.asking;
        const item = todoList.askAfterFocus(task, now);
        if (!item)
            return;
        if (previous)
            dismiss("t" + previous);
        // Mola kendiliginden basladiysa "tur bitti" uyarisinin yerini soru alir
        if (focusAlert && focusAlert.passing)
            focusAlert = null;
        root.now = now;
        announceTask(item, now, Dil.t("Odak bitti! Bu iş bitti mi?"));
    }
    function announceTask(item, now, title) {
        const lines = Dil.sozler.soru[todoList.tier(item, now)];
        askTitle = title || lines[Math.floor(Math.random() * lines.length)];
        const safe = item.text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
        dismiss("t" + item.id);   // ayni isin eski bildirimi birikmesin
        const notice = askMaker.createObject(root, { task: item.id, title: askTitle, text: safe });
        notices["t" + item.id] = notice;
        if (Tema.bildirim)
            notice.sendEvent();
        ding("message-new-instant");
    }
    function answerTask(id, choice) {
        const now = Date.now();
        if (choice === "yaptim")
            todoList.done(id, now);
        else if (choice === "degil")
            todoList.notYet(id, now);
        else if (choice === "yarin")
            todoList.tomorrow(id, now);
        else if (choice === "vazgec")
            todoList.remove(id);
        dismiss("t" + id);
        root.now = now;
    }
    // Bildirimden gelen cevap: soru karttan zaten cevaplandiysa "henuz degil" iki kez sayilmaz
    function answerNotice(id, choice) {
        if (choice === "yaptim" || todoList.asking === id)
            answerTask(id, choice);
    }
    // Odak turu veya is bitti: sayaclari, seriyi ve basarimlari gunceller
    // Eski basarimlarin odulleri eksikse sessizce verilir
    function syncAchievements() {
        for (const id of Object.keys(Tema.basarimlar))
            life.grantAch(id);
    }
    Timer {
        interval: 4000
        running: true
        onTriggered: root.syncAchievements()
    }
    function progress(kind) {
        const earned = Tema.ilerle(kind, Date.now());
        for (const b of earned) {
            life.tell(Dil.f("Başarım: {ad}!", { ad: Dil.t(b.ad) }));
            const gift = life.grantAch(b.id);
            if (gift)
                life.tell(Dil.sozler.odul.replace("{odul}", gift));
            celebrating = true;
            party.interval = 8000;
            party.restart();
            chime("completion-success");
        }
    }
    function taskFinished(text, cleared) {
        const now = Date.now();
        progress("is");
        life.taskDone(now, text);
        if (cleared) {
            life.listCleared(now, todoList.doneOn(now), Math.random());
            life.tell(Dil.sozler.kutlama[Math.floor(Math.random() * Dil.sozler.kutlama.length)]);
            ding("completion-success");
        }
        celebrating = true;
        party.interval = cleared ? 8000 : 2500;
        party.restart();
    }
    // Odak turunda, rahatsiz etmeyin acikken veya tam ekranda soru ve ozet bekler
    function canDisturb(now) {
        const until = noticeSettings.notificationsInhibitedUntil;
        if (pomodoro.working || alertInfo || report || (until && until.getTime() > now))
            return false;
        for (let i = 0; i < taskList.count; i++) {
            const w = taskList.objectAt(i);
            if (w && w.active && w.fullscreen && !w.minimized)
                return false;
        }
        return true;
    }
    function showReport(content, now) {
        if (!content)
            return false;
        report = Object.assign({ day: todoList.summaryKey(now) }, content);
        notify(content.title, Dil.t("Maskotun yanında seni bekliyor."), false);
        ding("message-new-instant");
        return true;
    }
    // Arada kendiliginden ciceklerden bahseder; susulmasi gereken anlarda beklemede kalir
    signal flowerMuse(double now)
    function museMaybe(now) {
        if (life.museDue(now) && canDisturb(now))
            flowerMuse(now);
    }
    // Dakikada bir, ekran kilitli degilken
    function checkDay(now) {
        root.now = now;
        if (report && report.day !== todoList.summaryKey(now))
            report = null;
        if (!canDisturb(now))
            return;
        const week = reporter.weekDue(now, todoList.weekDay);
        if (week) {
            todoList.weekDay = week;
            todoList.changed();
            if (showReport(reporter.weekly(week), now))
                return;
        }
        const day = todoList.summaryKey(now);
        if (new Date(now).getHours() >= 5 && todoList.summaryDay !== day) {
            todoList.summaryDay = day;
            todoList.changed();
            if (showReport(reporter.daily(now), now)) {
                // Ozetin hemen ardindan soru sorulmaz
                todoList.lastAsk = now;
                return;
            }
        }
        const item = todoList.ask(now);
        if (item)
            announceTask(item, now);
    }
    Timer {
        id: firstCheck
        interval: 8000
        onTriggered: lockState.connectSource(root.lockCommand + " # ilk")
    }

    // Once hatirlatmalar, sonra tur uyarisi, en son yapilacak sorusu
    readonly property var alertInfo: {
        const ringing = agenda.ringing;
        if (ringing.length === 0) {
            if (focusAlert)
                return focusAlert;
            const open = todoList.items.find(i => i.id === todoList.asking);
            if (!open)
                return null;
            return {
                todo: open.id,
                tier: todoList.tier(open, root.now),
                title: root.askTitle,
                body: open.text,
                buttons: [{ id: "yaptim", label: Dil.t("✓ Yaptım") }, { id: "degil", label: Dil.t("✗ Henüz değil") },
                          { id: "yarin", label: Dil.t("Yarın sor") }, { id: "vazgec", label: Dil.t("Vazgeçtim") }]
            };
        }
        const item = ringing[0], due = agenda.dueAt(item);
        const late = root.now - due > 5 * 60000;
        return {
            reminder: item.id,
            title: (late ? Dil.t("Gecikmiş: ") + Dil.zaman(due, root.now) : Dil.t("Hatırlatma"))
                + (ringing.length > 1 ? "  (+" + (ringing.length - 1) + ")" : ""),
            body: item.text,
            buttons: [{ id: "tamam", label: Dil.t("Tamam") }, { id: "10", label: Dil.t("10 dk sonra") },
                      { id: "60", label: Dil.t("1 saat sonra") }]
        };
    }
    function answer(choice) {
        const info = alertInfo;
        if (!info)
            return;
        if (info.todo !== undefined) {
            answerTask(info.todo, choice);
            return;
        }
        if (info.reminder !== undefined) {
            answerReminder(info.reminder, choice);
            return;
        }
        focusAlert = null;
        if (choice === "basla")
            pomodoro.start(Date.now());
        else if (choice === "atla")
            pomodoro.skip(Date.now());
        else if (choice === "bitir")
            pomodoro.stop();
    }

    // Istege bagli: calisirken bildirimleri sustur. Kullanicinin daha uzun susturmasina dokunmaz
    Notices.Settings { id: noticeSettings }
    function syncQuiet() {
        const stamp = noticeSettings.notificationsInhibitedUntil;
        const current = stamp && !isNaN(stamp.getTime()) ? stamp.getTime() : 0;
        const ours = pomodoro.quietSet > 0 && Math.abs(current - pomodoro.quietSet) < 2000;
        const wanted = pomodoro.quiet && pomodoro.working ? pomodoro.endsAt : 0;
        if (wanted) {
            if ((ours && Math.abs(current - wanted) < 2000) || (!ours && current > wanted))
                return;
            if (!ours)
                pomodoro.quietBefore = current;
            pomodoro.quietSet = wanted;
            noticeSettings.notificationsInhibitedUntil = new Date(wanted);
            noticeSettings.save();
        } else if (pomodoro.quietSet) {
            if (ours) {
                noticeSettings.notificationsInhibitedUntil = pomodoro.quietBefore > Date.now()
                    ? new Date(pomodoro.quietBefore) : undefined;
                noticeSettings.save();
            }
            pomodoro.quietSet = 0;
            pomodoro.quietBefore = 0;
        } else {
            return;
        }
        Plasmoid.configuration.pomodoro = pomodoro.save();
    }
    // Beraber gecen sure dakikada bir sayilir; ekran kilitliyken sayilmaz
    readonly property string lockCommand: "qdbus6 org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver.GetActive"
    P5Support.DataSource {
        id: lockState
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source);
            if (String(data.stdout).trim() === "true")
                return;
            // " # ilk" acilistaki tek seferlik denetim; beraber gecen sureye sayilmaz
            if (!source.endsWith(" # ilk")) {
                life.minute(Date.now(), { music: root.musicPlaying, focus: pomodoro.working,
                                          task: pomodoro.working ? pomodoro.task : "" });
                root.backUp(Date.now());
            }
            root.checkDay(Date.now());
            root.museMaybe(Date.now());
        }
    }
    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: {
            lockState.connectSource(root.lockCommand);
            root.readLines();
        }
    }

    // Model secimi; yeniden baslatmada korunur
    readonly property var models: [
        { key: "haiku", name: "Haiku", hint: Dil.t("En hızlısı, limiti en az harcar. Tarayıcı kapalı") },
        { key: "sonnet", name: "Sonnet", hint: Dil.t("Günlük işler (varsayılan)") },
        { key: "opus", name: "Opus", hint: Dil.t("Zor işler, limiti daha hızlı harcar") }
    ]
    readonly property string model: models.some(m => m.key === Plasmoid.configuration.model)
        ? Plasmoid.configuration.model : "sonnet"
    readonly property int modelIndex: models.findIndex(m => m.key === model)

    function stepModel(step) {
        Plasmoid.configuration.model = models[(modelIndex + step + models.length) % models.length].key;
    }

    // Claude plan kullanimi
    readonly property color warn: "#d7a06c"
    property var limits: []
    property string usageError: ""
    property double usageStamp: 0
    readonly property string usageCommand: "BOTANIAGENT_DIL=" + Tema.dil + " $HOME/.local/bin/botaniagent-usage"

    function level(percent) {
        return percent >= 85 ? danger : percent >= 60 ? warn : bronze;
    }
    property double usageAsked: 0     // son sorgunun zamani; 0: ilk acilista sorulur
    function refreshUsage() {
        // Suren sorgu varsa ayni kaynak ikinci kez baslamaz
        usageAsked = Date.now();
        usage.connectSource(usageCommand);
    }
    function refreshStaleUsage() {
        if (Date.now() - usageAsked >= 5 * 60000 - 1000)
            refreshUsage();
    }
    function usageDetails() {
        const lines = limits.map(l => l.ad + ": %" + l.yuzde
            + (l.sifirlanma ? Dil.t("  (sıfırlanma ") + l.sifirlanma + ")" : ""));
        if (usageStamp > 0)
            lines.push(Dil.t("güncellendi ") + Qt.formatDateTime(new Date(usageStamp * 1000), "HH:mm") + Dil.t(" · yenilemek için tıkla"));
        if (usageError)
            lines.push(usageError);
        return lines.length ? lines.join("\n") : Dil.t("Kullanım yükleniyor…");
    }

    P5Support.DataSource {
        id: usage
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source);
            try {
                const result = JSON.parse(data.stdout);
                root.limits = result.sinirlar;
                root.usageStamp = result.zaman;
                root.usageError = result.hata;
            } catch (e) {
                root.usageError = Dil.t("Kullanım betiği çalışmadı");
            }
        }
    }
    // Gosterge yalnizca acik kartta gorunur; kart kapaliyken sorgu yapilmaz
    Timer {
        interval: 60000
        running: root.open
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshStaleUsage()
    }
    // Yeniden baslatmadan sonra ilk acilista son bilinen rakam hemen gorunsun
    P5Support.DataSource {
        engine: "executable"
        connectedSources: []
        Component.onCompleted: connectSource("cat \"$HOME/.cache/botaniagent-usage.json\" 2>/dev/null")
        onNewData: (source, data) => {
            disconnectSource(source);
            if (root.usageStamp > 0)
                return;
            try {
                const last = JSON.parse(data.stdout);
                root.limits = last.sinirlar;
                root.usageStamp = last.zaman;
            } catch (e) {
                // Henuz kayit yok; kart acilinca sorulur
            }
        }
    }

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    ListModel { id: messages }

    // Sohbet yeniden baslatmada korunur: son 40 mesaj (en fazla 30 bin karakter)
    property bool chatLoaded: false
    property double chatStamp: 0
    property bool restored: false      // surdurulen oturum onceki acilistan kaldi
    function saveChat() {
        if (!chatLoaded)
            return;
        const list = [];
        let size = 0;
        for (let i = messages.count - 1; i >= 0 && list.length < 40; i--) {
            const item = messages.get(i), body = item.body.slice(0, 4000);
            size += body.length;
            if (size > 30000)
                break;
            list.unshift({ who: item.who, body: body });
        }
        Plasmoid.configuration.chat = list.length
            ? JSON.stringify({ session: session, stamp: chatStamp, messages: list }) : "";
    }
    function loadChat() {
        let data = null;
        try {
            data = JSON.parse(Plasmoid.configuration.chat || "null");
        } catch (e) {
            console.warn("sohbet kaydi okunamadi");
        }
        if (data && Array.isArray(data.messages)) {
            for (const item of data.messages.slice(-40)) {
                if (item && typeof item.body === "string" && ["me", "claude", "action", "error"].includes(item.who))
                    messages.append({ who: item.who, body: item.body });
            }
            session = /^[0-9a-fA-F-]{36}$/.test(data.session) ? data.session : "";
            chatStamp = Number.isFinite(data.stamp) ? data.stamp : 0;
            restored = session !== "";
        }
        chatLoaded = true;
        if (messages.count > 0 && messages.get(messages.count - 1).who === "me")
            messages.append({ who: "error", body: Dil.t("Panel yeniden başladığı için bu mesajın yanıtı yarıda kaldı.") });
    }
    Connections {
        target: messages
        function onCountChanged() { Qt.callLater(root.saveChat); }
    }

    P5Support.DataSource {
        id: shell
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source);
            // Yeni sohbet baslatildiysa eski yanit yok sayilir
            if (source !== root.pending)
                return;
            root.pending = "";
            if (root.open)
                root.refreshUsage();
            else
                root.usageAsked = 0;
            let result;
            try {
                result = JSON.parse(data.stdout);
            } catch (e) {
                result = { hata: Dil.t("Sohbet betiği çalışmadı") };
            }
            // Yapilan ve engellenen isler yanittan once listelenir
            for (const line of result.islemler || [])
                messages.append({ who: "action", body: line });
            root.chatStamp = Date.now();
            if (result.hata) {
                // Eski oturum surdurulemiyorsa sonraki mesaj yeni konusma acar
                if (root.restored)
                    root.session = "";
                root.restored = false;
                messages.append({ who: "error", body: result.hata });
            } else {
                root.restored = false;
                root.session = result.oturum;
                messages.append({ who: "claude", body: result.yanit });
                root.applyCard(result);
            }
            // Kart kapaliyken gelen yaniti maskot haber verir
            if (!root.open || root.tab !== 0)
                root.unread = true;
        }
    }

    // Claude'un hatirlatmalari yonetebilmesi icin kartin durumu
    function cardInfo() {
        return JSON.stringify({
            ogren: life.learn,
            hatirlatmalar: agenda.items.map(r => ({ id: r.id, an: agenda.dueAt(r), tekrar: r.repeat, metin: r.text })),
            yapilacaklar: todoList.items.map(i => ({ id: i.id, metin: i.text,
                                                     gun: todoList.future(i, Date.now()) ? i.day : "" }))
        });
    }
    // Sohbetten gelen hatirlatma ve sozler; yapilan her sey sohbette listelenir
    function applyCard(result) {
        const now = Date.now();
        const note = text => messages.append({ who: "action", body: text });
        const fail = text => messages.append({ who: "error", body: text });
        for (const id of result.silinecek || []) {
            const item = agenda.items.find(r => r.id === id);
            if (item) {
                agenda.remove(id);
                note(Dil.t("🗑 hatırlatma silindi: ") + item.text);
            }
        }
        for (const r of result.hatirlatmalar || []) {
            const added = agenda.addAt(r.an, r.tekrar, r.metin, now);
            if (added.error)
                fail(added.error);
            else
                note(Dil.t("⏰ hatırlatma eklendi: ") + Dil.zaman(added.at, now)
                    + (added.repeat ? " (" + Dil.tekrarAdi(added.repeat, added.at, added.day) + ")" : "") + " · " + added.text);
        }
        for (const id of result.bitti || []) {
            const item = todoList.find(id);
            if (item) {
                note(Dil.t("✅ bitti: ") + item.text);
                todoList.done(id, now);
            }
        }
        for (const id of result.vazgecilen || []) {
            const item = todoList.find(id);
            if (item) {
                todoList.remove(id);
                note(Dil.t("🗑 listeden çıkarıldı: ") + item.text);
            }
        }
        for (const t of result.yapilacak || []) {
            const added = todoList.add(t.metin, now, t.gun);
            if (added.error)
                fail(added.error);
            else
                note(Dil.t("📝 listeye eklendi: ") + added.text + (added.day
                    ? " (" + Dil.zaman(todoList.dateOf(added.day), now).replace(/ \d\d:\d\d$/, "") + ")" : ""));
        }
        for (const line of result.ogrenilen || []) {
            note(Dil.t("💬 maskot yeni söz öğrendi: ") + line);
            life.tell(line);
        }
        for (const line of result.unutulan || [])
            note(Dil.t("💬 maskot şu sözü unuttu: ") + line);
        for (const warning of result.uyarilar || [])
            fail(warning);
        if ((result.ogrenilen || []).length || (result.unutulan || []).length)
            readLines();
        root.now = now;
    }

    // Mesajla gonderilecek dosyalarin yollari
    property var attachments: []
    property string picking: ""
    readonly property string helper: "$HOME/.local/bin/botaniagent-ek"

    function fileName(path) {
        return path.replace(/\/+$/, "").split("/").pop();
    }
    function addFiles(paths) {
        const next = attachments.slice();
        for (const path of paths) {
            if (path.startsWith("/") && !/[\n\r]/.test(path) && !next.includes(path) && next.length < 8)
                next.push(path);
        }
        attachments = next;
    }
    function addUrls(urls) {
        tab = 0;
        // Yalnizca bu bilgisayardaki dosyalar eklenir
        addFiles(urls.map(u => u.toString()).filter(u => u.startsWith("file://"))
            .map(u => decodeURIComponent(u.slice(7))));
    }
    function removeFile(path) {
        attachments = attachments.filter(p => p !== path);
    }
    function pick(what) {
        if (picking)
            return;
        picking = helper + " " + what + " # " + Date.now();
        picker.connectSource(picking);
    }

    P5Support.DataSource {
        id: picker
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source);
            root.picking = "";
            const lines = String(data.stdout).split("\n").filter(line => line !== "");
            if (!source.includes(" pano ")) {
                root.addFiles(lines);
                return;
            }
            if (lines.length && lines[0] !== "EKSIK") {
                root.addFiles(lines);
                return;
            }
            // Duz metin (veya pano araci yok): normal yapistirma
            root.pasteText(lines[0] === "EKSIK");
        }
    }
    signal pasteText(bool toolMissing)

    function send(text) {
        let message = text.trim();
        if ((!message && attachments.length === 0) || pending)
            return false;
        let shown = message;
        if (attachments.length) {
            if (!message)
                message = Dil.t("Eklediklerime bak.");
            shown = (shown ? shown + "\n" : "") + attachments.map(p => "📎 " + fileName(p)).join("\n");
            message += Dil.t("\n\nEkli dosyalar:\n") + attachments.join("\n");
        }
        // Uzun aradan sonra yeni Claude konusmasi: eski konusmayi tasimak bosuna limit harcar
        const stale = session !== "" && chatStamp > 0 && Date.now() - chatStamp > 86400000;
        if (stale)
            session = "";
        chatStamp = Date.now();
        messages.append({ who: "me", body: shown });
        if (stale)
            messages.append({ who: "action", body: Dil.t("· uzun ara: Claude yeni bir konuşmaya başladı") });
        attachments = [];
        // Mesaj base64 ile gonderilir; kabuk tarafindan yorumlanamaz
        const id = /^[0-9a-fA-F-]{36}$/.test(session) ? session : "-";
        pending = "BOTANIAGENT_DIL=" + Tema.dil + " $HOME/.local/bin/botaniagent-chat " + Qt.btoa(message) + " " + id + " " + model + " "
            + Qt.btoa(cardInfo()) + " # " + Date.now();
        shell.connectSource(pending);
        life.care(Date.now());
        return true;
    }
    function reset() {
        // Suren bir is varsa durdurulur
        if (pending)
            shell.disconnectSource(pending);
        pending = "";
        session = "";
        restored = false;
        chatStamp = 0;
        attachments = [];
        messages.clear();
    }
    component Action: MouseArea {
        property int code
        property string hint
        implicitWidth: 26
        implicitHeight: 24
        hoverEnabled: true
        Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(parent.code)
            color: parent.containsMouse ? root.bronze : root.muted
            font.family: root.family
            font.pixelSize: 16
        }
        Controls.ToolTip.visible: containsMouse
        Controls.ToolTip.text: hint
        Controls.ToolTip.delay: 500
    }

    component Arrow: MouseArea {
        property int step
        implicitWidth: 14
        implicitHeight: 24
        hoverEnabled: true
        onClicked: root.stepModel(step)
        Text {
            anchors.centerIn: parent
            text: parent.step < 0 ? "‹" : "›"
            color: parent.containsMouse ? root.cream : root.bronze
            font.family: root.family
            font.pixelSize: 18
        }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: 300
        Layout.minimumHeight: 320
        Layout.preferredWidth: 384
        Layout.preferredHeight: 464

        // Balonun sag kenarinin karttan uzakligi: maskotun govdesi ve balon ucu kadar
        readonly property int bubbleGap: 104

        // Kapali hal: muzik kartinin hemen altinda maskot. Tiklayinca kart acilir
        FocusPill {
            id: pill
            timer: root.mascotTimer
            anchors.right: parent.right
            anchors.top: parent.top
            visible: !root.open && !card.visible && root.mascotTimer.active
            onOpened: root.showTab(2)
            onActed: root.focusAlert = null
        }
        SummaryCard {
            z: 4
            report: root.report
            todo: root.mascotTodo
            visible: !!root.report && !root.alertInfo
            anchors.right: parent.right
            // Kapaliyken maskotun solunda konusma balonu, kart acikken sekmelerin altinda
            y: root.open ? 70 : scene.y + 36
            anchors.rightMargin: root.open ? 12 : parent.bubbleGap
            width: root.open ? parent.width - 24 : Math.min(270, parent.width - parent.bubbleGap - 4)
            tail: !root.open
            tailY: scene.y + 84 - y
            maxHeight: parent.height - y - 4
            onDone: id => root.answerTask(id, "yaptim")
            onNotYet: id => root.answerTask(id, "degil")
            onClosed: root.report = null
        }
        AlertCard {
            z: 5
            info: root.alertInfo
            visible: !!root.alertInfo
            anchors.right: parent.right
            // Kapaliyken maskotun solunda konusma balonu, kart acikken sekmelerin altinda
            y: root.open ? 70 : scene.y + 36
            anchors.rightMargin: root.open ? 12 : parent.bubbleGap
            width: root.open ? parent.width - 24 : Math.min(270, parent.width - parent.bubbleGap - 4)
            tail: !root.open
            tailY: scene.y + 84 - y
            onChosen: id => root.answer(id)
        }
        MascotScene {
            id: scene
            life: root.mascotLife
            onSpoke: root.talkSound()
            anchors.right: parent.right
            anchors.top: pill.visible ? pill.bottom : parent.top
            anchors.topMargin: pill.visible ? 4 : 0
            visible: !root.open && !card.visible
            focusMode: root.mascotTimer.working ? "calisma" : root.mascotTimer.resting ? "mola"
                : root.mascotTimer.active && !root.mascotTimer.waiting ? "duraklat" : ""
            remainingText: root.mascotTimer.clock
            alarm: !!root.alertInfo && root.alertInfo.todo === undefined
            question: root.alertInfo && root.alertInfo.todo !== undefined ? root.alertInfo.tier
                : root.report ? 0 : -1
            celebrating: root.celebrating
            task: root.oldTask
            batteryLevel: root.batteryLow ? root.batteryPercent : -1
            nextReminder: root.mascotAgenda.nextText(root.now)
            thinking: root.pending !== ""
            unread: root.unread
            music: root.musicPlaying
            artist: root.musicPlaying && nowPlaying.player && nowPlaying.player.artist ? String(nowPlaying.player.artist) : ""
            paused: root.covered
            onClicked: root.setOpen(true)

            Connections {
                target: root
                // Kart kapaninca soz dosyasi tazelenir
                function onOpenChanged() { if (!root.open) root.readLines(); }
                function onFlowerMuse(now) {
                    if (!root.covered && scene.canSay && scene.say(root.mascotLife.musing(now)))
                        root.mascotLife.lastMuse = now;
                }
            }

            function report() {
                const p = scene.mapToGlobal(0, 0);
                root.mascotArea = Qt.rect(p.x, p.y, width, height);
            }
            onVisibleChanged: if (visible) Qt.callLater(report)
            onXChanged: Qt.callLater(report)
            onYChanged: Qt.callLater(report)
            Component.onCompleted: Qt.callLater(report)

            // Maskotun ustune birakilan dosya kartla birlikte acilir
            DropArea {
                anchors.fill: parent
                onDropped: event => {
                    if (event.hasUrls) {
                        root.addUrls(event.urls);
                        event.accept(Qt.CopyAction);
                        root.setOpen(true);
                    }
                }
            }
        }

        Rectangle {
            id: card
            anchors.fill: parent
            // Maskotun oldugu kosecikten buyuyerek acilir
            transformOrigin: Item.TopRight
            scale: root.open ? 1 : 0.15
            opacity: root.open ? 1 : 0
            visible: opacity > 0
            enabled: root.open
            Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: 180 } }
            color: root.card
            radius: Tema.kose
            border.width: 2
            border.color: drop.containsDrag ? root.cream : root.bronze

            Karsilama {
                z: 50
                anchors.fill: parent
                visible: root.welcome
                life: root.mascotLife
                warning: root.welcomeWarning
                onFinished: {
                    root.welcome = false;
                    Plasmoid.configuration.karsilandi = true;
                    root.wantKeyboard(false);
                }
                onInputFocus: active => root.wantKeyboard(active)
            }
            HoverHandler { id: cardHover }
            Binding {
                target: root
                property: "pointerOnCard"
                value: cardHover.hovered || drop.containsDrag
            }

            // Dosya yoneticisinden surukleyip birakma
            DropArea {
                id: drop
                anchors.fill: parent
                onDropped: event => {
                    if (event.hasUrls) {
                        root.addUrls(event.urls);
                        event.accept(Qt.CopyAction);
                    }
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    // Baslik satiri karti genisletip alttaki alanlari disari itemez
                    Layout.minimumWidth: 0
                    spacing: 8
                    Mascot {
                        visible: messages.count > 0
                        pixel: 3
                        thinking: root.pending !== ""
                        onClicked: root.setOpen(false)
                    }
                    Text {
                        // Sohbette yer dar: maskot gorunurken ad yazilmaz
                        visible: root.pending !== "" || root.tab !== 0 || messages.count === 0
                        text: root.pending ? Dil.t("çalışıyor…") : "Claude"
                        color: root.bronze
                        font.family: root.family
                        font.pixelSize: 15
                    }
                    // Kullanim: ilk iki sinir (oturum ve hafta)
                    MouseArea {
                        id: meters
                        // Kart daraltilirsa dugmelere yer kalsin
                        visible: card.width >= 370
                        Layout.leftMargin: 4
                        implicitWidth: meterRow.implicitWidth
                        implicitHeight: 24
                        hoverEnabled: true
                        onClicked: root.refreshUsage()
                        Controls.ToolTip.visible: containsMouse
                        Controls.ToolTip.text: root.usageDetails()
                        Controls.ToolTip.delay: 300

                        Row {
                            id: meterRow
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 8
                            opacity: root.usageError ? 0.55 : 1

                            Repeater {
                                model: root.limits.slice(0, 2)
                                delegate: Column {
                                    id: meter
                                    required property var modelData
                                    required property int index
                                    spacing: 1
                                    Text {
                                        text: (meter.index === 0 ? Dil.t("5sa %") : Dil.t("hafta %")) + meter.modelData.yuzde
                                        color: meter.modelData.yuzde >= 60 ? root.level(meter.modelData.yuzde) : root.muted
                                        font.family: root.family
                                        font.pixelSize: 11
                                    }
                                    Rectangle {
                                        width: parent.width
                                        height: 2
                                        color: Qt.alpha(Tema.cream, 0.22)
                                        Rectangle {
                                            height: parent.height
                                            width: parent.width * Math.min(100, meter.modelData.yuzde) / 100
                                            color: root.level(meter.modelData.yuzde)
                                        }
                                    }
                                }
                            }
                            Text {
                                visible: root.limits.length === 0
                                text: root.usageError ? Dil.t("kullanım ?") : "…"
                                color: root.muted
                                font.family: root.family
                                font.pixelSize: 11
                            }
                        }
                    }
                    // Model secici: sonraki mesajdan itibaren gecerli
                    Row {
                        // Calisirken yer acilir
                        visible: root.pending === "" && root.tab === 0
                        Layout.leftMargin: 4

                        Arrow { step: -1 }
                        MouseArea {
                            // Sabit genislik: ad degisince oklar kaymaz
                            width: 46
                            height: 24
                            hoverEnabled: true
                            onClicked: root.stepModel(1)
                            Controls.ToolTip.visible: containsMouse
                            Controls.ToolTip.text: root.models[root.modelIndex].hint
                            Controls.ToolTip.delay: 400
                            Text {
                                anchors.centerIn: parent
                                text: root.models[root.modelIndex].name
                                color: root.cream
                                font.family: root.family
                                font.pixelSize: 12
                            }
                        }
                        Arrow { step: 1 }
                    }
                    Item { Layout.fillWidth: true }
                    Action {
                        visible: root.tab === 0
                        code: 0xF0450
                        hint: Dil.t("Yeni sohbet")
                        onClicked: root.reset()
                    }
                    Action {
                        code: 0xF0140
                        hint: Dil.t("Kapat (Esc)")
                        onClicked: root.setOpen(false)
                    }
                }

                // Sekmeler; kart darsa alt satira gecer
                Flow {
                    Layout.fillWidth: true
                    spacing: 2

                    Repeater {
                        // page: sekme numarasi (gorunme sirasindan bagimsiz)
                        model: [
                            { page: 0, label: Dil.t("Sohbet") + (root.unread ? " •" : "") },
                            { page: 4, label: Dil.t("Liste") + (root.mascotTodo.items.length ? " " + root.mascotTodo.items.length : "") },
                            { page: 1, label: Dil.t("Hatırlatma#sekme") + (root.mascotAgenda.items.length ? " " + root.mascotAgenda.items.length : "") },
                            { page: 2, label: root.mascotTimer.active ? Dil.t("Odak ") + root.mascotTimer.clock : Dil.t("Odak") },
                            { page: 3, label: Dil.t("Maskot") },
                            { page: 5, label: Dil.t("Ayar") + (root.updateAvailable ? " •" : "") }
                        ]
                        delegate: MouseArea {
                            id: tabButton
                            required property var modelData
                            width: label.implicitWidth + 8
                            height: 22
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.showTab(modelData.page)
                            Text {
                                id: label
                                anchors.centerIn: parent
                                text: tabButton.modelData.label
                                color: root.tab === tabButton.modelData.page ? root.cream
                                    : tabButton.containsMouse ? root.bronze : root.muted
                                font.family: root.family
                                font.pixelSize: 12
                            }
                            Rectangle {
                                anchors.bottom: parent.bottom
                                width: parent.width
                                height: 2
                                color: root.bronze
                                visible: root.tab === tabButton.modelData.page
                            }
                        }
                    }
                }

                TodoTab {
                    id: todoPage
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: root.tab === 4
                    todo: root.mascotTodo
                    now: root.now
                    onEscaped: root.setOpen(false)
                    onTyping: root.stillHere()
                    onInputFocus: active => root.wantKeyboard(active)
                    onFocusOn: text => {
                        root.focusAlert = null;
                        root.mascotTimer.focusOn(text, Date.now());
                        root.showTab(2);
                    }
                    Connections {
                        target: root
                        function onFocusInput() { if (root.tab === 4) todoPage.focusField(); }
                        function onBlurInput() { todoPage.blur(); }
                    }
                }
                ReminderTab {
                    id: reminderPage
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: root.tab === 1
                    reminders: root.mascotAgenda
                    now: root.now
                    onEscaped: root.setOpen(false)
                    onTyping: root.stillHere()
                    onInputFocus: active => root.wantKeyboard(active)
                    Connections {
                        target: root
                        function onFocusInput() { if (root.tab === 1) reminderPage.focusField(); }
                        function onBlurInput() { reminderPage.blur(); }
                    }
                }
                FocusTab {
                    id: focusPage
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: root.tab === 2
                    timer: root.mascotTimer
                    onEscaped: root.setOpen(false)
                    onTyping: root.stillHere()
                    onActed: {
                        root.focusAlert = null;
                        root.stillHere();
                    }
                    onInputFocus: active => root.wantKeyboard(active)
                    Connections {
                        target: root
                        function onBlurInput() { focusPage.blur(); }
                    }
                }
                AyarTab {
                    id: settingsPage
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: root.tab === 5
                    onEscaped: root.setOpen(false)
                    onTyping: root.stillHere()
                    onInputFocus: active => root.wantKeyboard(active)
                    onPlay: root.chime("message-new-instant")
                    appVersion: root.appVersion
                    latestVersion: root.latestVersion
                    updateAvailable: root.updateAvailable
                    canCheck: root.repoName !== ""
                    backupStatus: root.backupStatus
                    importName: root.pendingImport ? root.pendingName : ""
                    onExportRequested: root.exportBackup()
                    onImportRequested: root.importBackup()
                    onChatRequested: root.exportChat()
                    onCardRequested: root.exportGarden()
                    onImportConfirmed: root.applyImport()
                    onImportCancelled: root.cancelImport()
                    onCheckRequested: root.checkUpdate()
                    onOpenRequested: root.openReleases()
                    onBugRequested: root.reportBug()
                    onWelcomeRequested: root.welcome = true
                    missingText: root.missingText
                    diagStatus: root.diagStatus
                    onDiagRequested: root.copyDiag()
                }
                MascotTab {
                    id: mascotPage
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: root.tab === 3
                    life: root.mascotLife
                    now: root.now
                    onEscaped: root.setOpen(false)
                    onTyping: root.stillHere()
                    onInputFocus: active => root.wantKeyboard(active)
                    onEditLines: root.editFile(root.linesFile)
                    onEditLearned: root.editFile(root.learnedFile)
                    Connections {
                        target: root
                        function onBlurInput() { mascotPage.blur(); }
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: root.tab === 0

                    Column {
                        anchors.centerIn: parent
                        visible: messages.count === 0
                        spacing: 14
                        Mascot {
                            anchors.horizontalCenter: parent.horizontalCenter
                            pixel: 9
                            onClicked: root.setOpen(false)
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Dil.t("Selam! Ne yapalım?")
                            color: root.cream
                            font.family: root.family
                            font.pixelSize: 15
                        }
                    }

                    ListView {
                        id: list
                        anchors.fill: parent
                        clip: true
                        spacing: 8
                        model: messages
                        boundsBehavior: Flickable.StopAtBounds
                        onCountChanged: Qt.callLater(positionViewAtEnd)
                        Controls.ScrollBar.vertical: OScroll {}

                        delegate: Item {
                            id: entry
                            required property string who
                            required property string body
                            readonly property bool mine: who === "me"
                            width: ListView.view.width - 16
                            height: bubble.height

                            Rectangle {
                                id: bubble
                                anchors.right: entry.mine ? parent.right : undefined
                                width: Math.min(measure.implicitWidth, entry.width * 0.9 - 16) + 16
                                height: content.height + 12
                                color: entry.mine ? Qt.alpha(Tema.panel, 0.75)
                                                  : Qt.alpha(Tema.cream, 0.07)
                                border.width: 1
                                border.color: Qt.alpha(Tema.bronze, entry.mine ? 0.6 : 0.25)

                                // Balon genisligi icin olcum
                                Text {
                                    id: measure
                                    visible: false
                                    text: entry.body
                                    textFormat: Text.PlainText
                                    font: content.font
                                }
                                TextEdit {
                                    id: content
                                    x: 8
                                    y: 6
                                    width: parent.width - 16
                                    readOnly: true
                                    selectByMouse: true
                                    textFormat: TextEdit.PlainText
                                    wrapMode: TextEdit.Wrap
                                    text: entry.body
                                    color: entry.who === "error" ? root.danger
                                        : entry.who === "action" ? root.muted : root.cream
                                    selectionColor: root.bronze
                                    selectedTextColor: Tema.ink
                                    font.family: root.family
                                    font.pixelSize: entry.who === "action" ? 11 : 13
                                }
                            }
                        }
                    }
                }

                // Eklenen dosyalar
                Flow {
                    Layout.fillWidth: true
                    visible: root.tab === 0 && root.attachments.length > 0
                    spacing: 6

                    Repeater {
                        model: root.attachments
                        delegate: Rectangle {
                            id: file
                            required property string modelData
                            width: fileLabel.width + 16
                            height: fileLabel.implicitHeight + 8
                            color: Qt.alpha(Tema.panel, 0.75)
                            border.width: 1
                            border.color: Qt.alpha(Tema.bronze, 0.6)

                            Text {
                                id: fileLabel
                                anchors.centerIn: parent
                                width: Math.min(implicitWidth, 200)
                                text: root.fileName(file.modelData) + "  ✕"
                                textFormat: Text.PlainText
                                elide: Text.ElideMiddle
                                color: root.cream
                                font.family: root.family
                                font.pixelSize: 11
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.removeFile(file.modelData)
                                Controls.ToolTip.visible: containsMouse
                                Controls.ToolTip.text: file.modelData + Dil.t("\nkaldırmak için tıkla")
                                Controls.ToolTip.delay: 400
                            }
                        }
                    }
                }

                RowLayout {
                Layout.fillWidth: true
                visible: root.tab === 0
                spacing: 4

                Action {
                    Layout.alignment: Qt.AlignBottom
                    Layout.bottomMargin: 4
                    code: 0xF03E2
                    hint: Dil.t("Dosya ekle (sürükleyip bırakabilirsin)")
                    onClicked: root.pick("dosya")
                }
                Action {
                    Layout.alignment: Qt.AlignBottom
                    Layout.bottomMargin: 4
                    code: 0xF0E51
                    hint: Dil.t("Ekran görüntüsü ekle\nsağ tık: 5 saniye sonra")
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => root.pick(mouse.button === Qt.RightButton ? "ekran 5" : "ekran")
                }

                Action {
                    Layout.alignment: Qt.AlignBottom
                    Layout.bottomMargin: 4
                    code: 0xF0192
                    hint: Dil.t("Panodakini ekle (Ctrl+V)")
                    onClicked: root.pick("pano")
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Math.min(input.implicitHeight + 14, 90)
                    color: Qt.rgba(0, 0, 0, 0.3)
                    border.width: 1
                    border.color: input.activeFocus ? root.bronze : Qt.alpha(Tema.bronze, 0.4)
                    clip: true

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        x: 8
                        visible: input.text === "" && input.preeditText === ""
                        text: Dil.t("Bir şey yaz, Enter'a bas")
                        color: root.muted
                        font.family: root.family
                        font.pixelSize: 13
                    }
                    TextEdit {
                        id: input
                        x: 8
                        width: parent.width - 16
                        // Uzun metinde imlec satiri gorunur kalir
                        y: Math.min(7, parent.height - implicitHeight - 7)
                        wrapMode: TextEdit.Wrap
                        textFormat: TextEdit.PlainText
                        color: root.cream
                        selectionColor: root.bronze
                        selectedTextColor: Tema.ink
                        font.family: root.family
                        font.pixelSize: 13
                        activeFocusOnPress: true
                        Connections {
                            target: root
                            function onFocusInput() { if (root.tab === 0) input.forceActiveFocus(); }
                        }
                        Keys.onEscapePressed: root.setOpen(false)
                        onTextChanged: root.stillHere()
                        onPreeditTextChanged: root.stillHere()
                        onCursorPositionChanged: root.stillHere()
                        Connections {
                            target: root
                            function onBlurInput() { input.focus = false; }
                        }
                        onActiveFocusChanged: root.wantKeyboard(activeFocus)
                        Connections {
                            target: root
                            function onPasteText(toolMissing) {
                                const before = input.text;
                                input.paste();
                                if (toolMissing && input.text === before)
                                    messages.append({ who: "error",
                                        body: "Kopyalanan görsel veya dosyayı alabilmem için wl-clipboard kurulmalı." });
                            }
                        }
                        // Enter gonderir, Shift+Enter yeni satir; Ctrl+V dosya ve gorsel de ekler
                        Keys.onPressed: event => {
                            if (root.konami(event.key)) {
                                event.accepted = true;
                                if (/b$/i.test(text))
                                    text = text.slice(0, -1);
                                return;
                            }
                            if (event.matches(StandardKey.Paste)) {
                                event.accepted = true;
                                root.pick("pano");
                                return;
                            }
                            if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                                    && !(event.modifiers & Qt.ShiftModifier)) {
                                event.accepted = true;
                                if (root.send(text))
                                    text = "";
                            }
                        }
                    }
                }
                }
            }
        }
    }
}
