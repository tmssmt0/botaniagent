import QtQuick
import QtTest

Rectangle {
    id: base
    width: 384; height: 464
    color: Tema.ink
    AyarTab { id: at; anchors.fill: parent; anchors.margins: 12 }
    TestCase {
        name: "ayar"; when: windowShown
        function find(item, test) {
            if (test(item)) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; i++) { const x = find(kids[i], test); if (x) return x; }
            return null;
        }
        function press(item) { verify(!!item, "oge yok"); mouseMove(item, item.width / 2, item.height / 2); mouseClick(item); }
        function test_1_varsayilan_ve_sinir() {
            Tema.yukle(""); compare(Tema.palet, "sicak"); compare(Tema.opaklik, 82); compare(Tema.kose, 0); compare(Tema.ses, true);
            Tema.yukle("bozuk{"); compare(Tema.palet, "sicak");
            Tema.yukle('{"palet":"yok","opaklik":5,"kose":99,"seviye":-4,"ses":false}');
            compare(Tema.palet, "sicak"); compare(Tema.opaklik, 40); compare(Tema.kose, 24); compare(Tema.seviye, 0); compare(Tema.ses, false);
            Tema.yukle(""); compare(Tema.sesKomutu("a.oga"), "pw-play --volume=1.00 'a.oga'");
        }
        function test_2_degistir_ve_kayit() {
            const spy = createTemporaryObject(spyC, base); Tema.yukle("");
            Tema.degistir("opaklik", 500); compare(Tema.opaklik, 100);
            Tema.degistir("palet", "gece"); compare(String(Tema.bronze), "#7fa6d9");
            const kayit = Tema.kaydet(); Tema.yukle(""); compare(Tema.palet, "sicak"); Tema.yukle(kayit); compare(Tema.palet, "gece"); compare(Tema.opaklik, 100);
            Tema.yukle("");
        }
        Component { id: spyC; Item {} }
        function test_4_dil() {
            Tema.yukle(""); compare(Tema.dil, "tr"); compare(Dil.t("Sohbet"), "Sohbet");
            Tema.degistir("dil", "en"); compare(Dil.t("Sohbet"), "Chat"); compare(Dil.t("Olmayan metin"), "Olmayan metin");
            compare(Dil.sozler.genel[0].indexOf("Hey"), 0); verify(Dil.sozler.tur.nota.indexOf("melod") > 0);
            verify(Dil.sozler.ziyaretci.kus.length === 3); verify(Dil.sozler.yeniZiyaretci.indexOf("visitor") > 0);
            const tt = { id: "mahcup-fener", aile: "sade", ad: "Mahcup Fener", anlam: "x", sozler: ["a"] };
            compare(Dil.turOf(tt).ad, "Shy Lantern"); verify(Dil.bag.anlam[0].indexOf("means") > 0); verify(Dil.acilis[0].indexOf("Bloomed") === 0);
            Tema.degistir("dil", "tr"); compare(Dil.sozler.genel[0], "Selam {sahip}!"); compare(Dil.turOf(tt).ad, "Mahcup Fener");
            Tema.yukle('{"palet":"gece"}'); compare(Tema.dil, "tr");
            Tema.yukle('{"dil":"en"}'); compare(Tema.dil, "en"); compare(JSON.parse(Tema.kaydet()).dil, "en");
            const fl4 = find(at, i => i.contentY !== undefined && i.visible); fl4.contentY = 0; wait(100); const en = find(at, i => i.label === "English"); press(en); wait(50);
            const tr = find(at, i => i.label === "Türkçe"); press(tr); compare(Tema.dil, "tr");
            Tema.yukle("");
        }
        function test_5_dans_ayari() {
            Tema.yukle(""); compare(Tema.molaOneri, true); Tema.degistir("molaOneri", false); const mk = Tema.kaydet(); Tema.yukle(""); compare(Tema.molaOneri, true); Tema.yukle(mk); compare(Tema.molaOneri, false); Tema.yukle("");
            compare(Tema.gorulen.length, 0); compare(Tema.kip("Spotify"), "auto");
            Tema.gor("Spotify"); Tema.gor("Brave"); Tema.gor("Spotify"); compare(Tema.gorulen.length, 2);
            Tema.kipDegistir("Spotify"); compare(Tema.kip("Spotify"), "hep");
            Tema.kipDegistir("Spotify"); compare(Tema.kip("Spotify"), "hic");
            Tema.kipDegistir("Spotify"); compare(Tema.kip("Spotify"), "auto");
            Tema.kipDegistir("Brave"); const kayit = Tema.kaydet();
            Tema.yukle(""); compare(Tema.kip("Brave"), "auto"); Tema.yukle(kayit); compare(Tema.kip("Brave"), "hep"); compare(Tema.gorulen.length, 2);
            Tema.yukle('{"muzik":{"X":"saçma","Y":"hic"},"gorulen":[1,"A",""]}'); compare(Tema.kip("X"), "auto"); compare(Tema.kip("Y"), "hic"); compare(Tema.gorulen.length, 1);
            Tema.gor("Brave"); Tema.gor("Spotify");
            const sat = find(at, i => i.label === "Otomatik" && i.parent && i.parent.modelData === "A"); verify(!!sat); const fl = find(at, i => i.contentY !== undefined && i.visible); fl.contentY = Math.max(0, sat.mapToItem(fl.contentItem, 0, 0).y - 120); wait(100); press(sat);
            compare(Tema.kip("A"), "hep");
            wait(100); grabImage(base).save("/tmp/botaniagent-birim/ayar-dans.png");
            Tema.yukle("");
        }
        function test_6_sanatcilar() {
            Tema.yukle("");
            Tema.sanatciEkle("  Nirvana "); Tema.sanatciEkle("nirvana"); compare(Tema.sanatcilar.length, 1);
            verify(Tema.sanatciMi("Nirvana feat. X")); verify(Tema.sanatciMi("NIRVANA")); verify(!Tema.sanatciMi("Baska")); verify(!Tema.sanatciMi(""));
            const k = Tema.kaydet(); Tema.yukle(""); compare(Tema.sanatcilar.length, 0); Tema.yukle(k); compare(Tema.sanatcilar[0], "Nirvana");
            Tema.sanatciSil("Nirvana"); compare(Tema.sanatcilar.length, 0);
            Tema.yukle("");
        }
        function test_7_dogum() {
            Tema.yukle(""); compare(Tema.dogum, "");
            Tema.dogumYaz("05.03"); compare(Tema.dogum, "5.3");
            verify(Tema.dogumGunu(new Date(2026, 2, 5, 12).getTime())); verify(!Tema.dogumGunu(new Date(2026, 2, 6, 12).getTime()));
            Tema.dogumYaz("31.13"); compare(Tema.dogum, ""); Tema.dogumYaz("abc"); compare(Tema.dogum, "");
            Tema.dogumYaz("14.3"); const k = Tema.kaydet(); Tema.yukle(""); compare(Tema.dogum, ""); Tema.yukle(k); compare(Tema.dogum, "14.3");
            Tema.yukle("");
        }
        function test_8_basarimlar() {
            Tema.yukle("");
            const g = new Date(2026, 5, 10, 12).getTime(), gun = 86400000;
            let y = Tema.ilerle("odak", g); compare(y.map(b => b.id).join(), "ilk-odak"); compare(Tema.seri, 1);
            y = Tema.ilerle("odak", g + 3600000); compare(y.length, 0); compare(Tema.seri, 1);
            y = Tema.ilerle("odak", g + gun); compare(Tema.seri, 2);
            y = Tema.ilerle("odak", g + 2 * gun); compare(y.map(b => b.id).join(), "seri-3");
            y = Tema.ilerle("odak", g + 5 * gun); compare(Tema.seri, 1);
            y = Tema.ilerle("is", g + 5 * gun); compare(y.map(b => b.id).join(), "ilk-is");
            for (let i = 0; i < 6; i++) Tema.ilerle("odak", g + (6 + i) * gun);
            compare(Tema.seri, 7); verify(!!Tema.basarimlar["seri-3"]); verify(!!Tema.basarimlar["seri-7"]);
            y = Tema.ilerle("konami", g + 20 * gun); compare(y.map(b => b.id).join(), "konami"); y = Tema.ilerle("konami", g + 20 * gun); compare(y.length, 0);
            const k = Tema.kaydet(); Tema.yukle(""); compare(Tema.seri, 0); Tema.yukle(k); compare(Tema.seri, 7); verify(!!Tema.basarimlar["konami"]); verify(!!Tema.basarimlar["ilk-is"]);
            Tema.yukle('{"sayac":{"odak":-5,"is":"x"},"basarimlar":{"yok":1,"ilk-is":5},"seriGun":"x","seri":9}');
            compare(Tema.sayac.odak, 0); compare(Tema.seri, 0); verify(!Tema.basarimlar["yok"]); verify(!!Tema.basarimlar["ilk-is"]);
            Tema.yukle("");
        }
        function test_9_gunluk_odak() {
            Tema.yukle("");
            const g = new Date(2026, 5, 10, 12).getTime(), gun = 86400000;
            Tema.ilerle("odak", g); Tema.ilerle("odak", g + 1000); Tema.ilerle("odak", g + gun);
            compare(Tema.odakGunleri[Tema.gunAnahtari(g)], 2); compare(Tema.odakGunleri[Tema.gunAnahtari(g + gun)], 1);
            for (let i = 2; i < 40; i++) Tema.ilerle("odak", g + i * gun);
            compare(Object.keys(Tema.odakGunleri).length, 30);
            const k = Tema.kaydet(); Tema.yukle(""); compare(Object.keys(Tema.odakGunleri).length, 0); Tema.yukle(k); compare(Object.keys(Tema.odakGunleri).length, 30);
            Tema.yukle('{"odakGunleri":{"x":5,"2026-01-01":-3,"2026-01-02":99999}}'); compare(Tema.odakGunleri["2026-01-01"], 0); compare(Tema.odakGunleri["2026-01-02"], 1000); verify(!("x" in Tema.odakGunleri));
            Tema.yukle("");
        }
        function test_10_hata_bildir() {
            Tema.yukle(""); at.canCheck = false;
            verify(!find(at, i => i.label === "Hata bildir (GitHub)" && i.visible));
            at.canCheck = true; wait(100);
            const bd = find(at, i => i.label === "Hata bildir (GitHub)"); verify(!!bd); const spy = createTemporaryObject(spyB, base, { target: at }); 
            const fl = find(at, i => i.contentY !== undefined && i.visible); fl.contentY = Math.max(0, bd.mapToItem(fl.contentItem, 0, 0).y - 120); wait(200); press(bd); wait(50);
            compare(spy.count, 1); at.canCheck = false; fl.contentY = 0;
        }
        Component { id: spyB; SignalSpy { signalName: "bugRequested" } }
        function test_3_sekme() {
            Tema.yukle("");
            const sw = find(at, i => i.colors !== undefined && i.colors.ad === "Orman"); press(sw); compare(Tema.palet, "orman");
            const op = find(at, i => i.label === "Kart saydamlığı"); op.step(-1); compare(Tema.opaklik, 77); op.step(1); op.step(1); compare(Tema.opaklik, 87);
            const ko = find(at, i => i.label === "Köşe yuvarlaklığı"); ko.step(1); compare(Tema.kose, 2);
            const ses = find(at, i => i.label === "Sesleri aç"); const fl5 = find(at, i => i.contentY !== undefined && i.visible); fl5.contentY = Math.max(0, ses.mapToItem(fl5.contentItem, 0, 0).y - 120); wait(100); press(ses); compare(Tema.ses, false); press(ses); compare(Tema.ses, true);
            const bd = find(at, i => i.label === "Sistem bildirimleri (yapılacak soruları)"); const fl3 = find(at, i => i.contentY !== undefined && i.visible); fl3.contentY = Math.max(0, bd.mapToItem(fl3.contentItem, 0, 0).y - 120); wait(100); press(bd); compare(Tema.bildirim, false);
            const sv = find(at, i => i.label === "Ses seviyesi"); sv.step(-1); compare(Tema.seviye, 90);
            wait(200); grabImage(base).save("/tmp/botaniagent-birim/ayar.png");
            Tema.yukle("");
        }
    }
}
