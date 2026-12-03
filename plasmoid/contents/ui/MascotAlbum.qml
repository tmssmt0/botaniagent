import QtQuick
import QtQuick.Controls as Controls
import "cicek.js" as Cicek
import "turler.js" as Turler

// Cicek albumu, iki sayfa: ansiklopedi (butun turler, acilan ve acilmayan) ve anilar
// (butun ciceklerin hatirasi, en yeni ustte, agac agac basliklarla)
Item {
    id: album
    required property MascotLife life
    property double now: Date.now()
    signal closed()
    property int page: 0               // 0 ansiklopedi, 1 anilar
    property string openId: ""         // ayrintisi acik tur

    // Sinirlar MascotLife.kindOf ve listCleared ile ayni
    readonly property var families: [
        { id: "sade", name: "Sade", hint: "Müzik, odak ve gece payı sınırın altında kalınca açar." },
        { id: "nota", name: "Nota", hint: "Büyürken sürenin en az %40'ında müzik çalsın." },
        { id: "odak", name: "Odak", hint: "Büyürken sürenin en az %15'i odak turunda geçsin." },
        { id: "gece", name: "Gece", hint: "Büyümenin en az %40'ı 22:00–06:00 arasında olsun." },
        { id: "nadir", name: "Nadir", hint: "İki iş bitirip listeyi boşaltınca nadir tohum çıkabilir." }
    ]
    // Tur kimligi: bahcede o turden olan cicek siralari
    readonly property var found: {
        const map = {};
        life.species.forEach((type, i) => map[type.id] = (map[type.id] || []).concat([i]));
        return map;
    }
    readonly property int foundCount: Object.keys(found).length
    // Aile basliklari ve altlarindaki turler
    readonly property var entries: {
        const list = [];
        for (const family of families) {
            const types = Turler.aile(family.id);
            list.push({ family: family, got: types.filter(t => found[t.id]).length, total: types.length });
            for (const type of types)
                list.push({ type: type, kind: ["nota", "odak", "gece"].includes(family.id) ? family.id : "",
                            at: found[type.id] || [] });
        }
        return list;
    }
    function firstSeen(indices) {
        const m = indices.length ? life.memories[indices[0]] : null;
        return m ? "İlk açışı: " + life.dayText(m.t, album.now) + " " + Qt.formatTime(new Date(m.t), "HH:mm")
                 : "İlk açışının tarihi yazılmamış.";
    }

    // Gosterilen cicek sirasi (garden), yeniden eskiye
    readonly property var order: Array.from({ length: life.flowers }, (unused, i) => life.flowers - 1 - i)

    function about(index) {
        const m = life.memories[index];
        if (!m)
            return "hatırası yok";
        const parts = [life.dayText(m.t, album.now) + " " + Qt.formatTime(new Date(m.t), "HH:mm")];
        if (m.p > 0)
            parts.push(m.p + " odak turu");
        if (m.s)
            parts.push("♪ " + m.s);
        return parts.join(" · ");
    }
    // Basligi: dolmus agac veya henuz buyuyen sira
    function heading(index) {
        const tree = Math.floor(index / life.bedSize);
        return tree < life.trees ? (tree + 1) + ". ağaç" : "Bahçede (" + life.bed.length + "/" + life.bedSize + ")";
    }

    component Label: Text {
        textFormat: Text.PlainText
        color: "#e8dfc4"
        font.family: "FantasqueSansM Nerd Font"
        font.pixelSize: 12
    }

    OButton {
        id: back
        label: "‹ Geri"
        onClicked: album.closed()
    }
    Row {
        anchors.left: back.right
        anchors.leftMargin: 6
        spacing: 4
        OButton {
            label: "Ansiklopedi"
            primary: album.page === 0
            onClicked: album.page = 0
        }
        OButton {
            label: "Anılar"
            primary: album.page === 1
            onClicked: album.page = 1
        }
    }
    Label {
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: back.verticalCenter
        color: "#d3ae78"
        text: album.page === 0 ? album.foundCount + "/" + Turler.liste.length + " tür"
            : album.life.flowers + " çiçek"
    }
    Label {
        anchors.centerIn: parent
        visible: album.page === 1 && album.life.flowers === 0
        color: "#a69e89"
        text: "Henüz çiçek yok."
    }
    ListView {
        id: encyclopedia
        anchors.fill: parent
        anchors.topMargin: back.height + 6
        visible: album.page === 0
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: album.visible ? album.entries : []
        Controls.ScrollBar.vertical: Controls.ScrollBar {}

        delegate: Column {
            id: entry
            required property var modelData
            readonly property var type: modelData.type || null
            readonly property bool known: !!type && modelData.at.length > 0
            readonly property bool expanded: known && album.openId === type.id
            width: ListView.view.width - 12

            Column {
                width: parent.width
                visible: !entry.type
                topPadding: 8
                bottomPadding: 2
                Label {
                    color: "#8fa35c"
                    font.pixelSize: 13
                    text: entry.type ? "" : entry.modelData.family.name + " çiçekleri · "
                        + entry.modelData.got + "/" + entry.modelData.total
                }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    font.pixelSize: 11
                    color: "#a69e89"
                    text: entry.type ? "" : entry.modelData.family.hint
                }
            }
            Item {
                width: parent.width
                visible: !!entry.type
                height: Math.max(32, about.implicitHeight + 6)
                Canvas {
                    width: 22
                    height: 22
                    anchors.verticalCenter: parent.verticalCenter
                    antialiasing: false
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.reset();
                        if (!entry.type)
                            return;
                        if (entry.known) {
                            const i = entry.modelData.at[0], m = album.life.memories[i];
                            Cicek.cicekCiz(ctx, album.life.garden.charAt(i), m ? m.k : "", 0, 2, 3);
                        } else {
                            // Henuz acmamis tur golge olarak durur
                            Cicek.cicekCiz(ctx, "0", entry.modelData.kind, 0, 2, 3);
                            ctx.globalCompositeOperation = "source-in";
                            ctx.fillStyle = "#5c5442";
                            ctx.fillRect(0, 0, width, height);
                        }
                    }
                }
                Column {
                    id: about
                    x: 28
                    width: parent.width - x
                    anchors.verticalCenter: parent.verticalCenter
                    Label {
                        width: parent.width
                        elide: Text.ElideRight
                        color: entry.known ? "#e8dfc4" : "#766e5b"
                        text: !entry.type ? "" : !entry.known ? "???" : entry.type.ad
                            + (entry.modelData.at.length > 1 ? "  ×" + entry.modelData.at.length : "")
                    }
                    Label {
                        width: parent.width
                        wrapMode: Text.WordWrap
                        font.pixelSize: 11
                        color: entry.known ? "#d3ae78" : "#766e5b"
                        text: !entry.type ? "" : entry.known ? "Anlamı: " + entry.type.anlam : "henüz açmadı"
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: entry.known
                    cursorShape: entry.known ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: album.openId = entry.expanded ? "" : entry.type.id
                }
            }
            Column {
                x: 28
                width: parent.width - x
                visible: entry.expanded
                spacing: 5
                bottomPadding: 8
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    font.pixelSize: 11
                    color: "#a69e89"
                    text: entry.expanded ? album.firstSeen(entry.modelData.at) + "\nBahçede: "
                        + entry.modelData.at.map(i => (i + 1) + ".").join(" ") + " çiçek" : ""
                }
                Repeater {
                    model: entry.expanded ? entry.type.sozler : []
                    Label {
                        required property string modelData
                        width: parent.width
                        wrapMode: Text.WordWrap
                        text: modelData
                    }
                }
            }
        }
    }
    ListView {
        id: list
        anchors.fill: parent
        anchors.topMargin: back.height + 6
        visible: album.page === 1
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: album.visible ? album.order : []
        Controls.ScrollBar.vertical: Controls.ScrollBar {}

        delegate: Column {
            id: row
            required property int modelData
            readonly property var memory: album.life.memories[modelData] || null
            readonly property bool first: modelData === album.life.flowers - 1
                || modelData % album.life.bedSize === album.life.bedSize - 1
            width: ListView.view.width - 12

            Label {
                visible: row.first
                topPadding: 6
                bottomPadding: 2
                color: "#8fa35c"
                text: row.first ? album.heading(row.modelData) : ""
            }
            Item {
                width: parent.width
                height: Math.max(32, words.implicitHeight + 6)
                Canvas {
                    id: icon
                    width: 22
                    height: 22
                    anchors.verticalCenter: parent.verticalCenter
                    antialiasing: false
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        Cicek.cicekCiz(ctx, album.life.garden.charAt(row.modelData), row.memory ? row.memory.k : "",
                                       0, 2, 3);
                    }
                }
                Column {
                    id: words
                    x: 28
                    width: parent.width - x
                    anchors.verticalCenter: parent.verticalCenter
                    Label {
                        width: parent.width
                        elide: Text.ElideRight
                        text: album.life.flowerName(row.modelData)
                    }
                    Label {
                        width: parent.width
                        visible: text !== ""
                        elide: Text.ElideRight
                        font.pixelSize: 11
                        color: "#a69e89"
                        text: album.about(row.modelData)
                    }
                }
            }
        }
    }
}
