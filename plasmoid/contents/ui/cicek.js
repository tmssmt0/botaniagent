.pragma library

// Bahce ve albumdeki cicek ve agac cizimleri (5x6 hucre)
var turAdi = { nota: "nota çiçeği", odak: "odak çiçeği", gece: "gece çiçeği" };

// Son ikisi nadir renk (altin, turkuaz)
var renkler = ["#e8dfc4", "#e39c8a", "#e6c85c", "#93bcdd", "#bd9fd6", "#d95d48", "#ffd21f", "#4ff0d8"];
var renkAdi = ["krem", "pembe", "sarı", "mavi", "mor", "kırmızı", "altın", "turkuaz"];

var cicekler = {
    "": [".F.F.", "..b..", ".F.F.", "..g..", ".gg..", "..g.."],
    "nota": ["..FF.", "..F.F", "..F..", "FFF..", "FFg..", "..g.."],
    "odak": [".FFF.", "F.b.F", ".FFF.", "..g..", ".gg..", "..g.."],
    "gece": ["..FF.", ".F...", ".F..c", "..FF.", "..g..", ".gg.."]
};
// Agac mevsime gore degisir; F tomurcuklari yine kendi ciceklerinin renginde
var agaclar = {
    "ilkbahar": { art: [".HGH.", "GFHFG", "HGFGH", "FHGHF", "..t..", ".ttt."], renk: { G: "#8fb356", H: "#f2b6c8" } },
    "yaz": { art: [".GGG.", "GFGFG", "GGFGG", "FGGGF", "..t..", ".ttt."], renk: { G: "#6f8f45" } },
    "sonbahar": { art: [".OOY.", "OFYFO", "YOFOY", "FOYOF", "..t..", "Yttt."], renk: { O: "#c8702c", Y: "#e0a93b" } },
    "kis": { art: [".WWW.", "WFWFW", "GGFGG", "FGGGF", "..t..", "WtttW"], renk: { G: "#4f6b52", W: "#eef3f7" } }
};
function mevsim(at) {
    var ay = new Date(at).getMonth();
    return ay < 2 || ay === 11 ? "kis" : ay < 5 ? "ilkbahar" : ay < 8 ? "yaz" : "sonbahar";
}

var _isaret = { b: "#d3ae78", c: "#e8dfc4", g: "#8fa35c", t: "#a5673f" };

// F isaretleri sirayla flowers dizisindeki renklerle boyanir (agacta her tomurcuk ayri bir cicek)
function ciz(ctx, art, left, top, size, flowers, own) {
    var shades = [true, false];
    for (var s = 0; s < 2; s++) {
        var nth = 0;
        for (var r = 0; r < art.length; r++) {
            for (var k = 0; k < art[r].length; k++) {
                var mark = art[r].charAt(k);
                if (mark === ".")
                    continue;
                var colour = Number(flowers[0]);
                if (mark === "F") {
                    colour = Number(flowers[(nth * 2) % flowers.length]);
                    nth++;
                }
                ctx.fillStyle = shades[s] ? "rgba(29,27,22,0.75)"
                    : mark === "F" ? renkler[colour]
                    : mark === "b" && (colour === 2 || colour === 6) ? _isaret.t
                    : own && own[mark] ? own[mark] : _isaret[mark];
                var shift = shades[s] ? 1 : 0;
                ctx.fillRect(left + k * size + shift, top + r * size + shift, size, size);
            }
        }
    }
}
// Bir cicek: renk 0-7, tur "", "nota", "odak", "gece"; nadirin yaninda minik parilti
function cicekCiz(ctx, colour, kind, left, top, size) {
    if (Number(colour) >= 6)
        parilti(ctx, left + size * 4.5, top - 2);
    ciz(ctx, cicekler[kind] || cicekler[""], left, top, size, [colour]);
}
// group: agaci olusturan ciceklerin renkleri
function agacCiz(ctx, season, group, left, top, size) {
    var tree = agaclar[season] || agaclar.yaz;
    ciz(ctx, tree.art, left, top, size, group, tree.renk);
    if (/[67]/.test(group))
        parilti(ctx, left + size * 4.5, top - 2);
}
function parilti(ctx, left, top) {
    ctx.fillStyle = "#e8dfc4";
    ctx.fillRect(left, top, 2, 6);
    ctx.fillRect(left - 2, top + 2, 6, 2);
}
