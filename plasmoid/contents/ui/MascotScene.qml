import QtQuick
import "cicek.js" as Cicek

// Kart kapaliyken masaustunde duran maskot. Tamamen yerel cizim; Claude'a istek gitmez.
// Durumlar: alarm, kutlama, soru, darildi, sevilme, selam (fare ustundeyken), calisiyor, haber, odak, uyku, yorgun, hasat,
// bekle ve kendi kendine yaptiklari (yuru, kahve, kitap, kelebek, esne, zipla, bahce, sula, dans, ziyaret).
// ziyaret: kus, salyangoz veya kedi saksiyla maskotun arasina ugrar (agac sayisina gore).
// Muzik calarken her uyanik durumda kulaklik takilidir ve notalar ucusur; dans arada bir gelir.
// Cicek, bahce ve sozler MascotLife'tan gelir.
Item {
    id: scene

    required property MascotLife life
    property bool thinking: false
    property bool unread: false
    property bool music: false
    property string artist: ""
    // Pencere ortunce veya kart acikken animasyon tamamen durur
    property bool paused: false
    // Yalnizca deneme icin durum zorlama
    property string forced: ""
    // Odak turu: "", "calisma", "mola", "duraklat"
    property string focusMode: ""
    property string remainingText: ""
    // Hatirlatma veya tur sonu uyarisi bekliyor
    property bool alarm: false
    // "Yaptin mi" sorusu bekliyorsa dramatiklik derecesi (0-3), yoksa -1
    property int question: -1
    property bool celebrating: false
    property var task: null            // fare ustunde anilacak bekleyen is
    // Baslik takisi veya bere varken isaretler daha yukari cizilir
    readonly property bool tall: occasion !== "" || seasonHat !== "" || life.headItem !== ""
    property int batteryLevel: -1     // yalnizca pil azken yuzde, yoksa -1
    property string nextReminder: ""
    property double today: Date.now()
    readonly property string occasion: life.occasion(today)   // "yilbasi" | "cadi" | ""
    // Mevsim sapkasi yalnizca basina baska bir sey takili degilse gorunur
    readonly property string seasonHat: occasion === "" && life.headItem === "" ? life.periodic(today) : ""
    readonly property bool festive: occasion === "yilbasi"
    readonly property bool halloween: occasion === "cadi"
    // Bahce dahil, cizimin kapladigi yukseklik
    readonly property int contentHeight: rows * pixel + gardenRows * rowHeight
    signal clicked()
    signal spoke()
    onSpeechChanged: if (speech !== "") spoke()

    property int frame: 0
    property double lastTouch: Date.now()
    property bool sleepy: false

    // Kendi kendine yaptigi sey
    property string activity: "bekle"
    property int step: 0              // etkinlikte gecen kare
    property int length: 60           // etkinligin kare sayisi
    property int harvestStep: 0
    readonly property int harvestFrames: 40
    readonly property var lengths: ({
        yuru: 32, kahve: 40, kitap: 50, kelebek: 44, esne: 16, zipla: 20, bahce: 24, sula: 34, kestir: 50, dans: 24, ziyaret: 70
    })

    // Fare ustundeyken selam verir, saga sola okşanırsa sevinir
    readonly property bool hovered: mouse.containsMouse
    readonly property bool overGarden: hovered && life.flowers > 0 && mouse.mouseY + mouse.y > rows * pixel
    property int helloFrame: 0
    property int petFrames: 0
    property string greeting: ""
    property var strokes: []
    property real lastX: 0
    property int lastDirection: 0
    // Kendiliginden cicek sozu (fare ustunde degilken kisa sure gorunur)
    property string muse: ""
    property bool watched: false       // toplama sirasinda fare ustune geldi
    readonly property bool canSay: visible && !hovered && focusMode !== "duraklat"
        && !["alarm", "kutlama", "soru", "darildi", "calisiyor", "haber", "odak", "uyku", "yorgun"].includes(mood)
    readonly property string speech: alarm || question >= 0 ? "" : hovered ? greeting : muse
    // Odak turu yokken toplama fare ustune gelince de surer
    readonly property bool harvesting: life.ripe && focusMode !== "calisma" && !thinking && !unread
        && batteryLevel < 0 && !(sleepy && !music && focusMode === "")
    onCanSayChanged: if (!canSay) muse = ""
    onHarvestingChanged: if (harvesting && hovered) greeting = life.harvestLine(Date.now())
    function say(text) {
        if (!canSay || !text)
            return false;
        muse = text;
        // Uzun soz okunacak kadar kalir
        museTimer.interval = Math.max(12000, text.length * 110);
        museTimer.restart();
        return true;
    }
    Timer {
        id: museTimer
        interval: 12000
        onTriggered: scene.muse = ""
    }

    function between(low, high) {
        return low + Math.floor(Math.random() * (high - low + 1));
    }
    // Su an ugrayan: "kus", "salyangoz", "kedi"
    property string visitor: ""
    readonly property string season: Cicek.mevsim(today)
    onSeasonChanged: bed.requestPaint()
    function begin(name) {
        visitor = name === "ziyaret" && life.guests.length ? life.guests[between(0, life.guests.length - 1)] : "";
        activity = name;
        step = 0;
        length = name === "bekle" ? between(40, 90) : lengths[name];
    }
    // Saate ve ilgiye gore bir sonraki isi secer
    function choose() {
        const dancing = music ? [["dans", 14]] : [];
        if (focusMode === "mola")
            return pickWeighted([["kahve", 30], ["esne", 25], ["yuru", 20], ["zipla", 15], ["sula", 10]].concat(dancing));
        const hour = new Date().getHours();
        const lonely = Date.now() - lastTouch > 20 * 60000;
        const list = [["sula", 22], ["yuru", 18], ["kelebek", 12], ["zipla", 8], ["bahce", 10],
                      ["kitap", 10], ["kahve", hour >= 6 && hour < 12 ? 22 : 7],
                      ["esne", hour >= 21 || hour < 8 ? 18 : 6]];
        if (!music)
            list.push(["kestir", lonely ? 25 : 3]);
        if (life.guests.length)
            list.push(["ziyaret", 14]);
        return pickWeighted(list.concat(dancing));
    }
    function pickWeighted(list) {
        let roll = Math.random() * list.reduce((sum, item) => sum + item[1], 0);
        return (list.find(item => (roll -= item[1]) < 0) || list[0])[0];
    }
    function touch() {
        lastTouch = Date.now();
        sleepy = false;
    }
    // Saga sola hizli gidip gelme okşama sayilir
    function stroke(x, now) {
        if (Math.abs(x - lastX) < 4)
            return;
        const direction = x > lastX ? 1 : -1;
        lastX = x;
        if (direction === lastDirection)
            return;
        lastDirection = direction;
        strokes = strokes.filter(at => now - at < 1500).concat([now]);
        if (strokes.length < 5)
            return;
        if (petFrames === 0) {
            greeting = life.petted();
            life.care(now);
        }
        petFrames = 14;
    }

    onHoveredChanged: {
        const asleep = mood === "uyku";
        touch();
        petFrames = 0;
        strokes = [];
        if (hovered) {
            helloFrame = 0;
            // Bakarken ziyaretci kacmaz
            if (activity !== "ziyaret")
                begin("bekle");
            // Uyari varken balon yerine uyari karti konusur; haberler bekler
            greeting = alarm || question >= 0 ? ""
                : life.greet({ unread: unread, thinking: thinking, music: music, artist: artist, asleep: asleep,
                               focus: focusMode, clock: remainingText, battery: batteryLevel,
                               next: nextReminder, task: task, visitor: visitor, harvesting: harvesting }, Date.now());
        }
        canvas.requestPaint();
    }
    // Fare altindaki bahce satiri ("cicek", "agac" veya "") ve sutunu (sagdan sola)
    readonly property string overPlot: !overGarden ? ""
        : plots[Math.floor((mouse.mouseY + mouse.y - rows * pixel) / rowHeight)] || ""
    readonly property int overColumn: Math.floor((columns * pixel - 9 - mouse.mouseX - mouse.x) / 22)
    // Fare altindaki cicek (garden sirasi) ve agac, yoksa -1
    readonly property int flowerIndex: overPlot === "cicek" && overColumn >= 0 && overColumn < life.bed.length
        ? life.trees * perRow + overColumn : -1
    readonly property int treeIndex: overPlot === "agac" && overColumn >= 0 && overColumn < Math.min(life.trees, perRow)
        ? firstTree + overColumn : -1
    function describeGarden() {
        if (overGarden)
            greeting = flowerIndex >= 0 ? life.flowerText(flowerIndex, Date.now())
                : treeIndex >= 0 ? life.treeText(treeIndex, Date.now()) : life.summary(Date.now());
    }
    onOverGardenChanged: describeGarden()
    onFlowerIndexChanged: describeGarden()
    onTreeIndexChanged: describeGarden()
    onFocusModeChanged: {
        begin("bekle");
        if (focusMode === "mola" && Tema.molaOneri)
            tipTimer.restart();
        else
            tipTimer.stop();
    }
    // Mola baslayinca kisa bir sure sonra tek bir oneri soyler
    Timer {
        id: tipTimer
        interval: 2500
        onTriggered: scene.say(scene.life.pick(Dil.sozler.molaOneri))
    }
    onAlarmChanged: canvas.requestPaint()
    onQuestionChanged: canvas.requestPaint()
    onCelebratingChanged: canvas.requestPaint()
    onFestiveChanged: canvas.requestPaint()
    // Muzik acilip kapaninca yaptigi ise devam eder, yalnizca kulaklik takilir veya cikar.
    // Istisna: muziksiz dans edilmez, muzik baslayinca da kestirmeden uyanir
    onMusicChanged: {
        if (activity === (music ? "kestir" : "dans"))
            begin("bekle");
        canvas.requestPaint();
    }

    readonly property string mood: forced !== "" ? forced
        : alarm ? "alarm"
        : celebrating ? "kutlama"
        : question >= 0 ? (question >= 2 ? "darildi" : "soru")
        : harvesting ? "hasat"
        : hovered ? (petFrames > 0 ? "sevilme" : "selam")
        : thinking ? "calisiyor" : unread ? "haber"
        : focusMode === "calisma" ? "odak"
        : sleepy && !music && focusMode === "" ? "uyku"
        : batteryLevel >= 0 ? "yorgun"
        : activity === "kestir" ? "uyku"
        : activity

    readonly property int pixel: 6
    readonly property int columns: 34
    readonly property int rows: 19
    // Bahce zemin cizgisinin altinda: ustte agac olmayi bekleyen cicekler, altinda agaclar
    readonly property int perRow: life.bedSize
    readonly property int maxRows: 2
    readonly property int rowHeight: 28
    readonly property var plots: (life.bed.length ? ["cicek"] : []).concat(life.trees ? ["agac"] : [])
    readonly property int gardenRows: plots.length
    // Cok agac olunca en yeni perRow tanesi gorunur
    readonly property int firstTree: Math.max(0, life.trees - perRow)
    implicitWidth: columns * pixel
    implicitHeight: rows * pixel + maxRows * rowHeight

    // F: saksidaki cicegin rengi; son ikisi nadir (altin, turkuaz)
    readonly property var blooms: Cicek.renkler
    readonly property var colors: ({
        "X": "#d97757", "o": Tema.ink, "b": Tema.bronze, "k": Tema.ink, "c": Tema.cream,
        "t": "#a5673f", "T": "#7f4c2f", "g": "#8fa35c", "w": "#9cc3d6", "m": Tema.muted, "n": "#51627a",
        "r": "#d95d48", "y": "#cdbb7e", "z": "#5f5a68", "e": "#ffd21f"
    })

    function tick() {
        frame = (frame + 1) % 100000;
        // Gece bir dakika dokunulmazsa uyur; gunduz arada kendisi kestirir
        sleepy = new Date().getHours() < 7 && Date.now() - lastTouch > 60000;
        today = Date.now();
        const now = mood;
        if (now === "selam" || now === "sevilme") {
            helloFrame += 1;
            if (petFrames > 0)
                petFrames -= 1;
        } else if (now === "hasat") {
            harvestStep += 1;
            watched = watched || hovered;
            if (harvestStep >= harvestFrames) {
                harvestStep = 0;
                begin("bekle");
                life.harvest(Date.now());
                if (watched)
                    life.witness(Date.now());
                watched = false;
                if (hovered)
                    greeting = life.takeNews() || life.musing(Date.now());
            }
        } else if (!["calisiyor", "haber", "odak", "alarm", "yorgun", "soru", "darildi", "kutlama"].includes(now)) {
            step += 1;
            if (step >= length)
                begin(activity === "bekle" ? choose() : "bekle");
        }
        canvas.requestPaint();
    }
    onMoodChanged: canvas.requestPaint()
    // Kart kapaninca uyanik baslar
    onVisibleChanged: if (visible) { touch(); begin("bekle"); }
    onPausedChanged: if (!paused) canvas.requestPaint()
    Component.onCompleted: begin("bekle")

    Connections {
        target: scene.life
        function onGardenChanged() { bed.requestPaint(); }
        function onStageChanged() { canvas.requestPaint(); }
        function onWornChanged() { canvas.requestPaint(); }
        function onToneChanged() { canvas.requestPaint(); }
        function onKindChanged() { canvas.requestPaint(); }
    }

    Timer {
        interval: scene.mood === "uyku" ? 900 : scene.mood === "yorgun" ? 700
            : scene.mood === "odak" ? 500 : scene.mood === "bekle" ? (scene.music ? 300 : 400)
            : scene.mood === "kitap" || scene.mood === "kahve" ? 300 : 220
        running: scene.visible && (!scene.paused || scene.hovered)
        repeat: true
        onTriggered: scene.tick()
    }

    Canvas {
        id: canvas
        width: scene.columns * scene.pixel
        height: scene.rows * scene.pixel
        antialiasing: false
        // Son cizilen govdenin yeri; notalar onun cevresinde ucar
        property real headX: 19
        property real headY: 10

        // Cizilen odulun rengi ("A" isaretleri)
        property string accent: "#d95d48"

        // Metin cizimini hucre hucre boyar
        function sprite(ctx, art, x, y, color) {
            const p = scene.pixel;
            for (let r = 0; r < art.length; r++) {
                for (let c = 0; c < art[r].length; c++) {
                    const mark = art[r].charAt(c);
                    if (mark === ".")
                        continue;
                    ctx.fillStyle = color || (mark === "F" ? scene.blooms[scene.life.tint]
                        : mark === "A" ? accent : scene.colors[mark]);
                    ctx.fillRect((x + c) * p, (y + r) * p, p, p);
                }
            }
        }
        // Odulu kendi rengiyle (veya secilen renkle) cizer
        function prize(ctx, id, fallback, art, x, y, flat) {
            accent = scene.life.colorOf(id, fallback);
            if (flat)
                sprite(ctx, art, x, y);
            else
                shaded(ctx, art, x, y);
        }
        // Acik zeminde okunabilsin diye golgeli cizim
        function shaded(ctx, art, x, y) {
            sprite(ctx, art, x + 0.34, y + 0.34, "rgba(29,27,22,0.75)");
            sprite(ctx, art, x, y);
        }

        // eyes: -1 sola, 0 duz, 1 saga bakar; null kapali. legs: -1 yok, 0 duz, 1 acik
        function body(ctx, x, y, eyes, legs, bare) {
            const art = [
                "..XXXXXXXX..",
                "..XXXXXXXX..",
                "XXXXXXXXXXXX",
                "XXXXXXXXXXXX",
                "..XXXXXXXX..",
                "..XXXXXXXX.."
            ];
            if (legs === 0)
                art.push("..X.X..X.X..", "..X.X..X.X..");
            else if (legs === 1)
                art.push(".X.X....X.X.", ".X.X....X.X.");
            if (scene.life.worn.includes("pelerin")) {
                // Etegi dalgalanir
                prize(ctx, "pelerin", "#c0392b", ["...AAAAAAAA...", "..AAAAAAAAAA..", ".AAAAAAAAAAAA.", "AAAAAAAAAAAAAA",
                      scene.frame % 4 < 2 ? "AAA..AAAA..AAA" : "A..AAA..AAA..A"], x - 1, y + 3);
            }
            sprite(ctx, art, x, y);
            const p = scene.pixel;
            ctx.fillStyle = scene.colors.o;
            for (const ex of [3, 8]) {
                if (eyes === null)
                    ctx.fillRect((x + ex) * p - 1, (y + 2) * p + 1, p + 2, 2);
                else
                    ctx.fillRect((x + ex + eyes) * p, (y + 1) * p, p, p * 2);
            }
            wear(ctx, x, y, bare, eyes);
            if (scene.music && scene.mood !== "uyku")
                headphones(ctx, x, y);
            canvas.headX = x;
            canvas.headY = y;
        }
        // Bant baslik takisi varken cizilmez, kulakliklar yanlarda kalir
        function headphones(ctx, x, y) {
            if (!scene.tall)
                shaded(ctx, ["..kkkkkk..", ".k......k."], x + 1, y - 2);
            shaded(ctx, ["b", "b", "b"], x + 1.3, y);
            shaded(ctx, ["b", "b", "b"], x + 9.7, y);
        }
        // Basin iki yanindan sirayla yukselen notalar; soldaki ziyaretcinin ustune binmesin diye kapatilabilir
        function notes(ctx, f, onlyRight) {
            const note = [".cc", ".c.", "cc."];
            const x = Math.round(headX), y = headY;
            if (!onlyRight && f % 12 < 8)
                shaded(ctx, note, x - 4, y - (f % 12) * 0.7);
            if ((f + 6) % 12 < 8)
                shaded(ctx, note, x + 11, y - 2 - ((f + 6) % 12) * 0.7);
        }
        // Takili oduller; baslik takilari bazi durumlarda (bare) ve bere varken cizilmez
        function wear(ctx, x, y, bare, eyes) {
            const worn = scene.life.worn;
            const p = scene.pixel;
            if (worn.includes("gozluk")) {
                ctx.fillStyle = scene.life.colorOf("gozluk", scene.colors.c);
                for (const ex of [3, 8]) {
                    // Cerceve bakisla birlikte kayar
                    const left = Math.round((x + ex + (eyes || 0) - 0.5) * p), top = Math.round((y + 0.5) * p);
                    ctx.fillRect(left, top, 2 * p, 2);
                    ctx.fillRect(left, top + 3 * p - 2, 2 * p, 2);
                    ctx.fillRect(left, top, 2, 3 * p);
                    ctx.fillRect(left + 2 * p - 2, top, 2, 3 * p);
                }
                ctx.fillRect(Math.round((x + (eyes || 0) + 4.5) * p), Math.round((y + 1.5) * p), 3 * p, 2);
            }
            if (worn.includes("gunes")) {
                const frame = scene.life.colorOf("gunes", scene.colors.k);
                ctx.fillStyle = frame;
                ctx.fillRect(Math.round((x + 2) * p), Math.round((y + 1) * p), 8 * p, 3);
                for (const ex of [3, 8]) {
                    const left = Math.round((x + ex + (eyes || 0) - 0.75) * p), top = Math.round((y + 1) * p);
                    ctx.fillStyle = frame;
                    ctx.fillRect(left, top, 2.5 * p, 2 * p);
                    ctx.fillStyle = "#2b3140";
                    ctx.fillRect(left + 2, top + 2, 2.5 * p - 4, 2 * p - 4);
                    ctx.fillStyle = scene.colors.c;
                    ctx.fillRect(left + 3, top + 3, 3, 3);
                }
            }
            if (worn.includes("atki")) {
                prize(ctx, "atki", scene.colors.g, ["AAAAAAAAAA"], x + 1, y + 4, true);
                prize(ctx, "atki", scene.colors.g, ["A", "A"], x + 8, y + 5, true);
            }
            if (worn.includes("kalem"))
                prize(ctx, "kalem", "#f2c14e", ["A", "A", "A", "k"], x + 10, y - 1);
            if (worn.includes("yildiz"))
                prize(ctx, "yildiz", "#ffd21f", [".A.", "AAA", ".A."], x + 1, y + 3);
            if (worn.includes("elmas"))
                prize(ctx, "elmas", "#7fd7ff", [".A.", "AAA", ".A."], x + 8, y + 3);
            if (worn.includes("madalya"))
                prize(ctx, "madalya", "#ffd21f", ["rr", "AA", "AA"], x + 5, y + 4);
            if (worn.includes("papyon"))
                prize(ctx, "papyon", "#d95d48", ["AA.AA", "AAAAA", "AA.AA"], x + 3.5, y + 4);
            if (bare)
                return;
            if (scene.festive) {
                santa(ctx, x, y);
                return;
            }
            if (scene.halloween) {
                witch(ctx, x, y);
                return;
            }
            if (scene.seasonHat === "bahar")
                prize(ctx, "bahar", "#8fa35c", ["..F.c.F.c..", ".AAAAAAAAAA."], x, y - 1);
            else if (scene.seasonHat === "yaz")
                shaded(ctx, ["...yyyyyy...", "..yyyyyyyy..", "..rrrrrrrr..", "yyyyyyyyyyyy"], x, y - 3);
            else if (scene.seasonHat === "kis")
                shaded(ctx, ["....cc....", "..nnnnnn..", "..nnnnnn..", "cccccccccc"], x + 1, y - 3);
            else if (scene.seasonHat === "sonbahar")
                prize(ctx, "sonbahar", "#d9822b", ["....A.A.....", "...AAAAA.r..", "..AAAAAAArr."], x, y - 2);
            const item = scene.life.headItem;
            if (item === "fiyonk")
                prize(ctx, item, scene.colors.r, [".AA.AA.", "AAAbAAA", ".AA.AA."], x + 5, y - 3);
            else if (item === "sapka")
                prize(ctx, item, scene.colors.b, ["..kkkkkk..", "..kkkkkk..", "..AAAAAA..", "kkkkkkkkkk"], x + 1, y - 4);
            else if (item === "tac")
                prize(ctx, item, scene.colors.b, ["A..AA..A", "AA.AA.AA", "AAAAAAAA", "ArAAAArA"], x + 2, y - 4);
            else if (item === "bant") {
                prize(ctx, item, "#d95d48", ["AAAAAAAA"], x + 2, y);
                prize(ctx, item, "#d95d48", ["AA", "A."], x + 10, y);
            } else if (item === "mario") {
                prize(ctx, item, "#d62d2d", ["..AAAAAA..", ".AAAAAAAA.", "AAAAccAAAA", "kkkkkkkkkk"], x + 1, y - 3);
            } else if (item === "link") {
                prize(ctx, item, "#3f9b3f", ["........AA", ".....AAAAA", "...AAAAAAA", "..AAAAAAAA", "kkkkkkkkkk"], x + 1, y - 4);
            } else if (item === "ates") {
                prize(ctx, item, "#ff8a3d", scene.frame % 4 < 2 ? ["..A..", "..AA.", ".AAA.", "AAAAA"]
                                                                : [".A...", ".AA..", ".AAA.", "AAAAA"], x + 3, y - 4);
            } else if (item === "hale")
                prize(ctx, item, "#fff0a8", [".AAAAAA.", "A......A", ".AAAAAA."], x + 2, y - 4);
        }
        // Cadilar Bayrami sapkasi
        function witch(ctx, x, y) {
            prize(ctx, "cadi", "#7a3fb0", ["....AA....", "...AAAA...", "..AAAAAA..", "..kkkkkk..", "AAAAAAAAAAAA"], x, y - 4);
        }
        // Yilbasi beresi
        function santa(ctx, x, y) {
            shaded(ctx, ["........cc..", "....rrrrcc..", "..rrrrrr....", ".cccccccccc."], x, y - 3);
        }

        // Saksidaki cicek; toplandiginda elde tasinir. Acmis hali turune gore degisir
        function bloom(ctx, stage, x, y) {
            const open = {
                "": [".F.F..", "..b...", ".FgF..", "..gg..", ".gg..."],
                "nota": ["..FF..", "..F.F.", "FFF...", "FFg...", ".gg..."],
                "odak": [".FFF..", "F.b.F.", ".FFF..", "..gg..", ".gg..."],
                "gece": ["..FF..", ".F...c", ".F....", "..FF..", ".gg..."]
            };
            const art = stage === 4 ? open[scene.life.kind] : [
                ["......", "......", "......", "......", "..T..."],
                ["......", "......", "......", ".g.g..", "..g..."],
                ["......", "......", ".g.g..", "..g...", "..gg.."],
                ["......", "..F...", "..g...", ".gg...", "..gg.."]
            ][stage];
            shaded(ctx, art, x, y);
        }
        function pot(ctx, x, y, empty) {
            if (!empty)
                bloom(ctx, scene.life.stage, x, y - 5);
            shaded(ctx, ["TTTTTTT", ".ttttt.", ".ttttt.", "..ttt.."], x - 1, y);
            if (scene.festive || scene.halloween) {
                // Saksida yanip sonen isiklar
                const lights = scene.halloween ? ["#f0913a", "#7a3fb0", "#f0913a", "#8fa35c"] : ["#e6c85c", "#93bcdd", "#d95d48", Tema.cream];
                for (let i = 0; i < 3; i++) {
                    ctx.fillStyle = lights[(scene.frame / 2 + i) % 4 | 0];
                    ctx.fillRect((x + i * 2) * scene.pixel, (y + 1) * scene.pixel + 1, scene.pixel - 2, scene.pixel - 2);
                }
            }
        }
        // Ziyaretci: saksiyla maskotun arasina, zeminin ustune gelir; t etkinligin karesi (0-70)
        function guest(ctx, who, t, f, ground) {
            const p = scene.pixel;
            if (who === "kus") {
                let art, x = 12, y = ground - 5;
                if (t < 16 || t >= 52) {
                    // Soldan ucarak gelir, sonra yine ucup gider
                    art = f % 2 ? ["ww....", ".ww...", "..wwkb", "..cc..", "......"]
                                : ["......", "......", "..wwkb", ".wcc..", "ww...."];
                    x = t < 16 ? -6 + t * 1.125 : 12 - (t - 52) * 1.1;
                    y = t < 16 ? 2 + t * 0.69 : ground - 5 - (t - 52) * 0.8;
                } else if (t % 8 >= 3 && t % 8 < 6) {
                    art = ["......", "w.....", "wwww..", ".wccwk", "..t.tb"];
                } else {
                    art = ["...ww.", "...wkb", "wwwww.", ".wcc..", "..t.t."];
                }
                shaded(ctx, art, x, y);
            } else if (who === "salyangoz") {
                // Saksinin onunden agir agir gecer; basta ve sonda kabugundadir
                if (t < 6 || t >= 60)
                    shaded(ctx, ["..TT..", ".TbbT.", ".yTTy."], 13 - Math.max(0, Math.min(t, 60) - 6) * 0.2, ground - 3);
                else
                    shaded(ctx, ["k.k...", "y.yTT.", "yyTbbT", "yyyTTy"], 13 - (t - 6) * 0.2, ground - 4);
            } else if (who === "kedi") {
                const top = ground - 6;
                if (t >= 20 && t < 52) {
                    // Oturur, kuyrugunu sallar, goz kirpar
                    const eyes = f % 14 < 2 ? "...zzzzz" : "...zezez";
                    shaded(ctx, f % 8 < 4 ? ["...z...z", "...zzzzz", "z..zzzzz", "z..zzrzz", ".z.zzzz.", "..zzzzz."]
                                          : ["...z...z", "...zzzzz", "...zzzzz", "...zzrzz", "...zzzz.", "zzzzzzz."],
                           11, top);
                    sprite(ctx, [eyes.replace(/z/g, ".")], 11, top + 2);
                    if (t >= 30 && t < 46)
                        heart(ctx, 12, top - 5 - f % 2);
                } else {
                    const walk = ["z....z.z", "z....zzz", ".z...zez", ".zzzzzzz", "..zzzzz.",
                                  t % 2 ? "..z...z." : "...z.z.."];
                    const leaving = t >= 52;
                    shaded(ctx, leaving ? walk.map(row => row.split("").reverse().join("")) : walk,
                           leaving ? 11 - (t - 52) * 1.1 : -8 + t * 0.95, top);
                }
            }
        }
        function heart(ctx, x, y) {
            shaded(ctx, [".r.r.", "rrrrr", ".rrr.", "..r.."], x, y);
        }
        function sleeping(ctx, x, y, f) {
            const breath = f % 4 < 2 ? 0 : 1;
            body(ctx, x, y + 2 + breath * 0.34, null, -1, true);
            if (scene.festive) {
                santa(ctx, x, y + 2 + breath * 0.34);
            } else if (scene.halloween) {
                witch(ctx, x, y + 2 + breath * 0.34);
            } else {
                // Gece sapkasi
                shaded(ctx, ["......nnn...", "....nnnnnn..", "..cccccccccc"], x, y - 1 + breath * 0.34);
                shaded(ctx, ["cc", "cc"], x + 9, y - 1 + breath * 0.34);
            }
            const z = ["ccc", ".c.", "ccc"], small = ["cc", ".c", "cc"];
            const s = f % 6;
            shaded(ctx, small, x + 12, y - 1 - s % 3);
            if (s > 1)
                shaded(ctx, z, x + 9, y - 6 - (s % 2));
            if (s > 3)
                shaded(ctx, z, x + 5, y - 9);
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const p = scene.pixel, f = scene.frame, t = scene.step, mood = scene.mood;
            const ground = scene.rows - 1;
            const picked = mood === "hasat" && scene.harvestStep >= 12;
            // Zemin golgesi
            ctx.fillStyle = "rgba(29,27,22,0.38)";
            ctx.fillRect(2 * p, ground * p, (scene.columns - 4) * p, p / 2);
            pot(ctx, 5, ground - 4, picked);

            let x = 19;
            const y = ground - 8;
            const blink = f % 14 === 0;

            if (mood === "alarm") {
                // Zil caliyor: ziplar, tepesinde sallanan zil
                const hop = [0, 1, 2, 1][f % 4];
                body(ctx, x, y - hop, 0, hop > 0 ? 1 : 0, true);
                const shake = f % 2 === 0 ? -0.5 : 0.5;
                shaded(ctx, ["...b...", "..bbb..", ".bbbbb.", ".bbbbb.", "bbbbbbb", "...k..."],
                       x + 2.5 + shake, y - hop - 7);
                if (f % 2 === 0) {
                    shaded(ctx, ["c.", ".c"], x - 1, y - hop - 6);
                    shaded(ctx, [".c", "c."], x + 11, y - hop - 6);
                }
            } else if (mood === "soru") {
                // Merakla bakar, yaninda soru isareti yanip soner
                const hop = f % 8 < 2 ? 1 : 0;
                body(ctx, x, y - hop, f % 14 === 9 ? null : -1, hop);
                if (f % 6 < 5)
                    shaded(ctx, [".ccc.", "c...c", "...c.", "..c..", ".....", "..c.."],
                           x + 3.5, y - (scene.tall ? 10 : 8) - f % 2 * 0.5);
            } else if (mood === "darildi") {
                // Catik kaslar, kavusmus kollar, tepesinde kara bulut
                const shake = f % 2 === 0 ? -0.34 : 0.34;
                const angry = scene.question >= 3;
                x += angry ? shake : 0;
                body(ctx, x, y, -1, angry && f % 4 < 2 ? 1 : 0);
                sprite(ctx, ["k.....k", ".k...k."], x + 2.5, y - 0.2);
                sprite(ctx, ["TTTTTTTTTT"], x + 1, y + 4);
                sprite(ctx, ["TTT....TTT"], x + 1, y + 3.5);
                const sky = y - (scene.tall ? 9 : 7);
                shaded(ctx, ["..mmm...", ".mmmmmm.", "mmmmmmmm"], x + 2, sky);
                if (angry && f % 6 < 2)
                    shaded(ctx, [".b", "b.", "bb", ".b"], x + 11, sky + 1);
                else
                    shaded(ctx, ["w.........w", ".w.......w."], x + 0.5, sky + 2 + f % 3);
            } else if (mood === "kutlama") {
                // Sevincle ziplar, her yana konfeti
                const hop = [0, 2, 4, 2][f % 4];
                body(ctx, x, y - hop, hop > 1 ? null : 0, hop > 0 ? 1 : 0);
                shaded(ctx, ["X", "X"], x - 1, y - hop - 1);
                shaded(ctx, ["X", "X"], x + 12, y - hop - 1);
                for (let i = 0; i < 18; i++) {
                    ctx.fillStyle = scene.blooms[1 + i % 7];
                    ctx.fillRect(((i * 11 + f * (i % 3)) % 32 + 1) * p, ((i * 5 + f * (1 + i % 2)) % 17) * p,
                                 p - 2, p - 2);
                }
            } else if (mood === "odak") {
                // Dizustu basinda calisir; arada goz kirpar, yazdikca kollari oynar
                body(ctx, x, y, f % 16 === 9 ? null : f % 24 < 12 ? 0 : -1, 0);
                if (!scene.tall && !scene.music)
                    shaded(ctx, ["rrrrrrrr"], x + 2, y);
                shaded(ctx, ["mmmmmmmmmm", "mmmmbbmmmm", "mmmmmmmmmm"], x + 1, y + 4);
                shaded(ctx, ["kkkkkkkkkkkk"], x, y + 7);
                shaded(ctx, ["X"], x - 1, y + 5 + f % 2);
                shaded(ctx, ["X"], x + 12, y + 6 - f % 2);
                for (let i = 0; i < 2; i++)
                    shaded(ctx, ["c"], x - 3 - i * 2, y + 4 - (f + i * 3) % 6);
            } else if (mood === "yorgun") {
                // Pil az: coker, tepesinde yanip sonen bos pil
                body(ctx, x, y + 2, null, -1);
                if (f % 4 < 3)
                    shaded(ctx, ["mmmmmmm.", "mr....mm", "mr....mm", "mmmmmmm."], x + 2, y - 7);
            } else if (mood === "selam") {
                // Once ziplar, sonra imleci gozleriyle izler; basinda unlem
                const hop = scene.helloFrame < 4 ? [1, 2, 1, 0][scene.helloFrame] : 0;
                const cursor = (mouse.mouseX + mouse.x) / p;
                const look = cursor < x + 2 ? -1 : cursor > x + 10 ? 1 : 0;
                body(ctx, x, y - hop, scene.helloFrame % 14 === 9 ? null : look, hop > 0 ? 1 : 0);
                shaded(ctx, ["bb", "bb", "bb", "..", "bb"], x + 5, y - (scene.tall ? 10 : 7) - hop);
            } else if (mood === "sevilme") {
                // Gozler kapali, saga sola salinir, kalpler yukselir
                const sway = f % 2 === 0 ? -0.34 : 0.34;
                body(ctx, x + sway, y, null, 0);
                heart(ctx, x - 3, y - 2 - f % 4);
                heart(ctx, x + 4, y - 8 + f % 3);
                heart(ctx, x + 10, y - 3 - (f + 2) % 4);
            } else if (mood === "uyku") {
                sleeping(ctx, x, y, f);
            } else if (mood === "dans") {
                // Arada bir: saga sola ziplayarak dans
                const sway = [-1, 0, 1, 0][f % 4];
                const hop = f % 2;
                x += sway;
                body(ctx, x, y - hop, f % 8 < 4 ? null : 0, hop);
            } else if (mood === "sula") {
                // Saksiya yurur, sular, geri doner
                const walk = t < 8 ? t / 8 : t > 26 ? Math.max(0, (scene.lengths.sula - t) / 8) : 1;
                x = Math.round(19 - 4 * walk);
                body(ctx, x, y, -1, walk < 1 ? f % 2 : 0);
                const pouring = t >= 9 && t <= 25;
                const can = pouring ? ["....mm..", "m..mmmm.", ".mmmmm.m", "..mmmmm.", "...mmm.."]
                                    : [".....mm.", "m...mmmm", ".mmmmmm.", "...mmmm.", "...mmmm."];
                // Dokerken surahiyi cicegin ustune kaldirir
                shaded(ctx, can, x - 6, pouring ? y - 2 : y + 1);
                if (pouring) {
                    for (let i = 0; i < 3; i++)
                        shaded(ctx, ["w"], x - 7 - (i % 2), y + (f + i * 2) % 5);
                }
            } else if (mood === "hasat") {
                // Saksiya gider, cicegi koparir, havaya kaldirip sevinir, bahceye goturur
                const h = scene.harvestStep;
                const walk = h < 10 ? h / 10 : h > 30 ? Math.max(0, (scene.harvestFrames - h) / 10) : 1;
                x = Math.round(19 - 5 * walk);
                const hop = picked && h <= 30 ? [0, 1, 2, 1][h % 4] : 0;
                body(ctx, x, y - hop, picked ? null : -1, walk < 1 ? f % 2 : hop > 0 ? 1 : 0);
                if (picked) {
                    bloom(ctx, 4, x + 4, y - hop - 6);
                    if (h <= 30) {
                        shaded(ctx, [".c.", "ccc", ".c."], x - 1, y - 6 - h % 2);
                        shaded(ctx, [".b.", "bbb", ".b."], x + 11, y - 4 + h % 2);
                    }
                }
            } else if (mood === "yuru") {
                // Once sola, sonra saga gidip yerine doner
                const route = t < 8 ? 19 - t * 0.7 : t < 20 ? 13.4 + (t - 8) * 0.72 : 22 - (t - 20) * 0.25;
                x = Math.round(t >= 31 ? 19 : route);
                const heading = t < 8 || t >= 20 ? -1 : 1;
                body(ctx, x, y - t % 2 * 0.34, heading, t % 2);
            } else if (mood === "kahve") {
                const sip = t % 20 >= 12 && t % 20 < 17;
                body(ctx, x, y, sip ? null : -1, 0);
                const mug = ["cccc.", "crrccc", "crrc.c", "ccccc.", "cccc.."];
                const cx = sip ? x - 2 : x - 5, cy = sip ? y + 2 : y + 3;
                shaded(ctx, mug, cx, cy);
                if (!sip) {
                    shaded(ctx, ["m"], cx + 1 + t % 2, cy - 2 - t % 3);
                    shaded(ctx, ["m"], cx + 2 - t % 2, cy - 3 - (t + 1) % 3);
                }
            } else if (mood === "kitap") {
                body(ctx, x, y, t % 12 < 6 ? 0 : -1, 0);
                const turning = t % 12 === 11;
                shaded(ctx, ["nccccnnccccn", "nckkcnnckkcn", "nccccnnccccn", "nckkcnnckkcn", "nnnnnnnnnnnn"],
                       x, y + 3);
                if (turning)
                    shaded(ctx, ["c", "c", "c"], x + 5, y + 1);
            } else if (mood === "kelebek") {
                const bx = 4 + (t / scene.lengths.kelebek) * 27;
                const by = 4 + Math.sin(t / 3) * 3;
                const look = bx < x + 3 ? -1 : bx > x + 9 ? 1 : 0;
                body(ctx, x, y - (t % 11 === 0 ? 1 : 0), look, 0);
                shaded(ctx, t % 2 === 0 ? ["b.k.b", "bbkbb", "b.k.b"] : [".bkb.", ".bkb.", "..k.."],
                       Math.round(bx), Math.round(by));
            } else if (mood === "esne") {
                const open = t > 2 && t < 13;
                body(ctx, x, y - (open ? 0.34 : 0), open ? null : 0, 0);
                if (open) {
                    // Agzi acik, kollari yukarida
                    ctx.fillStyle = scene.colors.o;
                    ctx.fillRect((x + 5) * p, (y + 3.5) * p, 2 * p, (t > 5 && t < 11 ? 2 : 1) * p);
                    shaded(ctx, ["X", "X"], x, y);
                    shaded(ctx, ["X", "X"], x + 11, y);
                }
            } else if (mood === "zipla") {
                const hop = [0, 1, 3, 4, 3, 1, 0, 0][t % 8];
                body(ctx, x, y - hop, hop > 2 ? null : 0, hop > 0 ? 1 : 0);
            } else if (mood === "bahce") {
                body(ctx, x, y, t % 10 === 9 ? null : -1, 0);
                if (t > 3)
                    heart(ctx, x - 2, y - 3 - Math.floor(t / 4) % 5);
            } else if (mood === "ziyaret") {
                body(ctx, x, y, blink ? null : -1, 0);
            } else if (mood === "calisiyor") {
                body(ctx, x, y, f % 8 < 4 ? -1 : 1, f % 2);
                for (let i = 0; i <= f % 3; i++)
                    shaded(ctx, ["cc", "cc"], x + 2 + i * 3, y - (scene.tall ? 7 : 5));
            } else if (mood === "haber") {
                const hop = [0, 1, 2, 1, 0, 0][f % 6];
                body(ctx, x, y - hop, 0, hop > 0 ? 1 : 0);
                shaded(ctx, [".ccccc.", "cckkkcc", "cckkkcc", "ccckccc", "ccccccc", "ccckccc", ".ccccc.", "..c...."],
                       x + 3, y - 10);
            } else {
                // Beklerken goz kirpar ve arada etrafa bakar; muzikte hafifce salinir, gozlerini yumar
                const look = f % 40 < 24 ? 0 : f % 40 < 32 ? -1 : 1;
                const sway = scene.music ? [0, 0.34, 0, -0.34][f % 4] : 0;
                body(ctx, x + sway, y, blink || (scene.music && f % 24 < 8) ? null : look, 0);
            }
            const visiting = scene.activity === "ziyaret" && ["ziyaret", "selam", "sevilme"].includes(mood);
            if (visiting)
                guest(ctx, scene.visitor, scene.step, f, ground);
            if (scene.music && !["uyku", "alarm", "soru", "darildi", "kutlama", "haber", "selam", "yorgun",
                                 "calisiyor"].includes(mood))
                notes(ctx, f, visiting);
        }
    }

    // Toplanan cicekler ve agaclar; yalnizca bahce degisince yeniden cizilir
    Canvas {
        id: bed
        y: scene.rows * scene.pixel
        width: scene.columns * scene.pixel
        height: scene.maxRows * scene.rowHeight
        antialiasing: false
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const life = scene.life, c = 4, slot = 22;
            // Sagdan sola dizilir
            for (let row = 0; row < scene.plots.length; row++) {
                const flowers = scene.plots[row] === "cicek";
                const count = flowers ? life.bed.length : Math.min(life.trees, scene.perRow);
                for (let i = 0; i < count; i++) {
                    const left = width - 8 - (i + 1) * slot + 2, top = row * scene.rowHeight + 2;
                    if (flowers) {
                        const index = life.trees * scene.perRow + i, memory = life.memories[index];
                        Cicek.cicekCiz(ctx, life.garden.charAt(index), memory ? memory.k : "", left, top, c);
                    } else {
                        const from = (scene.firstTree + i) * scene.perRow;
                        const group = life.garden.slice(from, from + scene.perRow);
                        Cicek.agacCiz(ctx, scene.season, group, left, top, c);
                    }
                }
            }
        }
    }

    // Konusma balonu: fare ustundeyken, bir de arada kendiliginden cicek sozu
    Rectangle {
        id: bubble
        visible: scene.speech !== ""
        // Maskotun solunda; sigmazsa sola dogru tasar, uzun soz alt satira gecer
        x: 18 * scene.pixel - width
        y: Math.max(0, 8 * scene.pixel - height)
        width: Math.ceil(Math.min(measure.implicitWidth, 260)) + 20
        height: words.implicitHeight + 14
        color: Tema.cream
        border.width: 2
        border.color: Tema.ink

        // Balon genisligi icin olcum
        Text {
            id: measure
            visible: false
            text: scene.speech
            textFormat: Text.PlainText
            font: words.font
        }
        Text {
            id: words
            x: 10
            y: 7
            width: parent.width - 20
            text: scene.speech
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            color: Tema.ink
            font.family: "FantasqueSansM Nerd Font"
            font.pixelSize: 14
        }
        // Balonun maskota bakan ucu
        Rectangle {
            x: parent.width - 2
            anchors.verticalCenter: parent.verticalCenter
            width: scene.pixel
            height: scene.pixel
            color: Tema.ink
        }
    }

    MouseArea {
        id: mouse
        // Yalnizca maskot, saksi ve bahcenin oldugu serit tiklanir
        x: 2 * scene.pixel
        y: 7 * scene.pixel
        width: scene.width - 4 * scene.pixel
        height: scene.rows * scene.pixel - y + scene.gardenRows * scene.rowHeight
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: event => {
            if (!scene.overGarden)
                scene.stroke(event.x, Date.now());
        }
        onClicked: {
            scene.touch();
            scene.clicked();
        }
    }
}
