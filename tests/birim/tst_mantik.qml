import QtQuick
import QtTest
import "hatirlatma.js" as Z

Item {
    MascotReminders { id: r }
    MascotFocus { id: f }
    SignalSpy { id: fired; target: r; signalName: "fired" }
    SignalSpy { id: nag; target: r; signalName: "nagged" }
    SignalSpy { id: bitti; target: f; signalName: "phaseEnded" }
    SignalSpy { id: tur; target: f; signalName: "workDone" }
    SignalSpy { id: kapandi; target: f; signalName: "roundClosed" }
    TestCase {
        name: "mantik"
        // 29 Kasim 2026 Pazar 14:00
        readonly property double t0: new Date(2026, 10, 29, 14, 0).getTime()
        function an(y, ay, g, s, d) { return new Date(y, ay, g, s, d || 0).getTime(); }

        function test_01_ayristirma_data() {
            return [
                { tag: "saat", yazi: "19:00 prova", at: an(2026,10,29,19), metin: "prova", tekrar: "" },
                { tag: "ek", yazi: "19:00'da prova", at: an(2026,10,29,19), metin: "prova", tekrar: "" },
                { tag: "gecmis saat yarina", yazi: "09:30 ilaç", at: an(2026,10,30,9,30), metin: "ilaç", tekrar: "" },
                { tag: "noktali saat", yazi: "19.30 yemek", at: an(2026,10,29,19,30), metin: "yemek", tekrar: "" },
                { tag: "saat sozu", yazi: "saat 18'de ara", at: an(2026,10,29,18), metin: "ara", tekrar: "" },
                { tag: "dk", yazi: "20 dk çamaşır", at: an(2026,10,29,14,20), metin: "çamaşır", tekrar: "" },
                { tag: "dk bitisik", yazi: "20dk sonra çamaşır", at: an(2026,10,29,14,20), metin: "çamaşır", tekrar: "" },
                { tag: "saat sure", yazi: "2 saat sonra Baran'ı ara", at: an(2026,10,29,16), metin: "Baran'ı ara", tekrar: "" },
                { tag: "saat dk", yazi: "1 sa 30 dk fırın", at: an(2026,10,29,15,30), metin: "fırın", tekrar: "" },
                { tag: "yarin", yazi: "yarın 10:00 diş", at: an(2026,10,30,10), metin: "diş", tekrar: "" },
                { tag: "yarin saatsiz", yazi: "yarın fatura", at: an(2026,10,30,9), metin: "fatura", tekrar: "" },
                { tag: "buyuk harf", yazi: "YARIN 10:00 Diş", at: an(2026,10,30,10), metin: "Diş", tekrar: "" },
                { tag: "tarih", yazi: "25.12 18:00 hediye", at: an(2026,11,25,18), metin: "hediye", tekrar: "" },
                { tag: "ay adi", yazi: "3 Aralık 12:00 sınav", at: an(2026,11,3,12), metin: "sınav", tekrar: "" },
                { tag: "gelecek yil", yazi: "5.01 kayıt", at: an(2027,0,5,9), metin: "kayıt", tekrar: "" },
                { tag: "gun adi", yazi: "cuma 18:00 konser", at: an(2026,11,4,18), metin: "konser", tekrar: "" },
                { tag: "pazartesi", yazi: "pazartesi toplantı", at: an(2026,10,30,9), metin: "toplantı", tekrar: "" },
                { tag: "ayni gun gecmis", yazi: "pazar 10:00 kahvaltı", at: an(2026,11,6,10), metin: "kahvaltı", tekrar: "" },
                { tag: "sonda saat", yazi: "prova 19:00", at: an(2026,10,29,19), metin: "prova", tekrar: "" },
                { tag: "sonda yarin", yazi: "diş yarın 10:00", at: an(2026,10,30,10), metin: "diş", tekrar: "" },
                { tag: "sonda dk", yazi: "çay 5 dk", at: an(2026,10,29,14,5), metin: "çay", tekrar: "" },
                { tag: "yarin bas saat son", yazi: "yarın prova 19:00", at: an(2026,10,30,19), metin: "prova", tekrar: "" },
                { tag: "her gun", yazi: "her gün 22:00 su", at: an(2026,10,29,22), metin: "su", tekrar: "gunluk" },
                { tag: "hafta ici", yazi: "hafta içi 09:00 ders", at: an(2026,10,30,9), metin: "ders", tekrar: "haftaici" },
                { tag: "her cuma", yazi: "her cuma 18:00 prova", at: an(2026,11,4,18), metin: "prova", tekrar: "haftalik" },
                { tag: "her ay gunlu", yazi: "her ayın 15'i 10:00 kira", at: an(2026,11,15,10), metin: "kira", tekrar: "aylik" },
                { tag: "her ay sayi", yazi: "her ay 1 10:00 fatura", at: an(2026,11,1,10), metin: "fatura", tekrar: "aylik" },
                { tag: "her ay sonda", yazi: "kira her ayın 15. günü 09:30", at: an(2026,11,15,9,30), metin: "kira", tekrar: "aylik" },
                { tag: "her ay 31 kasimda 30a kayar", yazi: "her ay 31 09:00 rapor", at: an(2026,10,30,9), metin: "rapor", tekrar: "aylik" },
                { tag: "her ay gunsuz bugun gecmis", yazi: "her ay 10:00 su", at: an(2026,11,29,10), metin: "su", tekrar: "aylik" },
                { tag: "her ay gunsuz bugun gelecek", yazi: "her ay 20:00 su", at: an(2026,10,29,20), metin: "su", tekrar: "aylik" },
                { tag: "metinde sayi", yazi: "19:00 2 ekmek al", at: an(2026,10,29,19), metin: "2 ekmek al", tekrar: "" }
            ];
        }
        function test_01_ayristirma(d) {
            const s = Z.ayristir(d.yazi, t0);
            verify(!s.error, s.error);
            compare(new Date(s.at).toString(), new Date(d.at).toString()); compare(s.text, d.metin); compare(s.repeat, d.tekrar);
        }
        function test_02_hatalar() {
            for (const kotu of ["", "prova", "19:00", "bugün 08:00 geç", "31.02 yok", "her gün su", "0 dk x", "25:00 x", "ekmek al"]) {
                const s = Z.ayristir(kotu, t0);
                verify(!!s.error, "hata vermeliydi: " + kotu + " -> " + JSON.stringify(s));
            }
            compare(Z.zaman(an(2026,10,29,19), t0), "bugün 19:00");
            compare(Z.zaman(an(2026,10,30,10), t0), "yarın 10:00");
            compare(Z.zaman(an(2026,11,4,18), t0), "cuma 18:00");
            compare(Z.zaman(an(2026,11,25,18), t0), "25 Aralık 18:00");
        }
        function test_03_hatirlatma_akisi() {
            r.load(""); fired.clear();
            r.add("20 dk çay", t0); r.add("her gün 15:00 su", t0); r.add("19:00 prova", t0);
            compare(r.items.length, 3); compare(r.items[0].text, "çay"); compare(r.check(t0), 0);
            compare(r.check(t0 + 20 * 60000), 1); compare(fired.count, 1); compare(fired.signalArguments[0][1], false);
            compare(r.check(t0 + 21 * 60000), 0); compare(r.ringing.length, 1);
            // Cevaplanmayan 5 dakikada bir yeniden calar
            nag.clear(); r.check(t0 + 24 * 60000); compare(nag.count, 0);
            r.check(t0 + 25 * 60000); compare(nag.count, 1); compare(nag.signalArguments[0][0][0].text, "çay");
            r.check(t0 + 26 * 60000); compare(nag.count, 1); r.check(t0 + 30 * 60000); compare(nag.count, 2);
            const cay = r.ringing[0].id;
            r.snooze(cay, 10, t0 + 21 * 60000); compare(r.ringing.length, 0);
            compare(r.check(t0 + 30 * 60000), 0); compare(nag.count, 2); compare(r.check(t0 + 31 * 60000), 1);
            r.done(cay, t0 + 32 * 60000); compare(r.items.length, 2);
            // Tekrarli: tamam deyince ertesi gune gecer
            r.check(an(2026,10,29,15,1)); const su = r.ringing[0];
            r.snooze(su.id, 60, an(2026,10,29,15,1)); r.check(an(2026,10,29,16,2)); r.done(su.id, an(2026,10,29,16,3));
            const yeni = r.items.find(x => x.text === "su");
            compare(new Date(yeni.at).toString(), new Date(an(2026,10,30,15)).toString()); compare(yeni.snooze, 0);
            // Kapali kalinca gecikmis calar ve kayit korunur
            const kayit = r.save(); r.load(""); r.load(kayit); compare(r.items.length, 2);
            fired.clear(); compare(r.check(an(2026,11,2,12)), 2); compare(fired.signalArguments[0][1], true);
            r.done(r.items.find(x => x.text === "su").id, an(2026,11,2,12));
            compare(new Date(r.items.find(x => x.text === "su").at).toString(), new Date(an(2026,11,2,15)).toString());
            r.load("{bozuk"); compare(r.items.length, 0);
            r.load('[{"text":5},{"text":"x","at":-1},{"text":"y","at":' + t0 + ',"repeat":"x"}]'); compare(r.items.length, 1); compare(r.items[0].repeat, "");
        }
        function test_034_aylik() {
            let s = Z.ayristir("her ayın 15'i 10:00 kira", t0); compare(s.day, 15);
            s = Z.ayristir("her ay 31 09:00 x", t0); compare(s.day, 31);
            verify(!!Z.ayristir("her ay 32 10:00 x", t0).error);
            verify(!!Z.ayristir("her ay kira", t0).error);          // saat yok
            // 31'i olmayan aylarda ayin son gunune kayar, sonra 31'e doner
            const a = (y, m, g, sa) => new Date(y, m, g, sa, 0).getTime();
            compare(Z.sonraki("aylik", a(2027,0,31,10), a(2027,0,31,11), 31), a(2027,1,28,10));
            compare(Z.sonraki("aylik", a(2027,1,28,10), a(2027,1,28,11), 31), a(2027,2,31,10));
            compare(Z.sonraki("aylik", a(2028,0,31,10), a(2028,0,31,11), 31), a(2028,1,29,10));      // artik yil
            compare(Z.sonraki("aylik", a(2026,11,15,10), a(2026,11,15,10), 15), a(2027,0,15,10));    // yil donumu
            compare(Z.tekrarAdi("aylik", a(2026,11,15,10), 15), "her ayın 15. günü");
            // kayitli hatirlatma: Tamam deyince gun korunur
            r.load("[]"); const it = r.add("her ay 31 09:00 rapor", t0); compare(it.day, 31); compare(new Date(it.at).getDate(), 30);
            r.done(it.id, it.at + 1000); compare(new Date(r.items[0].at).getDate(), 31); compare(new Date(r.items[0].at).getMonth(), 11);
            const k = r.save(); r.load("[]"); r.load(k); compare(r.items[0].day, 31); compare(r.items[0].repeat, "aylik");
            r.load('[{"text":"x","at":1796000000000,"repeat":"aylik","day":99}]'); compare(r.items[0].day, new Date(1796000000000).getDate());
            r.load("[]");
        }
        function test_035_sohbetten() {
            r.load("");
            compare(r.addAt(t0 + 60000, "", " Prova ", t0).text, "Prova");
            verify(!!r.addAt(t0 - 3600000, "", "eski", t0).error); verify(!!r.addAt(t0 + 60000, "", "  ", t0).error); verify(!!r.addAt(NaN, "", "x", t0).error);
            // Hafta ici tekrar cumartesiye verilirse pazartesiye kayar; gecmis gunluk ileri alinir
            compare(new Date(r.addAt(an(2026,11,5,9), "haftaici", "ders", t0).at).toString(), new Date(an(2026,11,7,9)).toString());
            compare(new Date(r.addAt(an(2026,10,29,8), "gunluk", "su", t0).at).toString(), new Date(an(2026,10,30,8)).toString());
            compare(new Date(r.addAt(an(2026,11,4,18), "haftalik", "konser", t0).at).toString(), new Date(an(2026,11,4,18)).toString());
            compare(r.addAt(t0 + 60000, "aylik", "x", t0).repeat, "");
        }
        function test_039_tur_kapaninca() {
            f.load("", t0); kapandi.clear();
            f.focusOn("is", t0); f.tick(t0 + 24 * 60000); compare(kapandi.count, 0);
            f.tick(t0 + 25 * 60000); compare(kapandi.count, 1); compare(kapandi.signalArguments[0][0], "is");
            f.skip(t0 + 26 * 60000); compare(kapandi.count, 1);            // mola gecildi
            f.pause(t0 + 27 * 60000); f.stop(); compare(kapandi.count, 2); // duraklamis tur bitirildi
            f.focusOn("is", t0); f.skip(t0 + 60000); compare(kapandi.count, 3);
            f.stop(); compare(kapandi.count, 3);                           // molada bitirme sormaz
            f.focusOn("is", t0); f.tick(t0 + 60 * 60000); compare(kapandi.count, 4); // uyurken gecen tur
            f.task = ""; f.start(t0); f.stop(); compare(kapandi.count, 4);
        }
        function test_04_pomodoro() {
            f.load("", t0); bitti.clear(); tur.clear();
            compare(f.phase, ""); compare(f.clock, "25:00");
            f.start(t0); compare(f.phase, "calisma"); verify(f.working);
            f.tick(t0 + 60000); compare(f.clock, "24:00");
            f.pause(t0 + 60000); f.tick(t0 + 600000); compare(f.clock, "24:00"); verify(!f.waiting);
            f.start(t0 + 600000); f.tick(t0 + 600000 + 24 * 60000);
            compare(tur.count, 1); compare(f.phase, "kisa"); verify(f.running); compare(f.done, 1);
            compare(f.today(t0).count, 1); compare(f.today(t0).minutes, 25);
            let t = f.endsAt; f.tick(t); compare(f.phase, "calisma"); verify(!f.running); verify(f.waiting);
            f.setValue("work", 50); compare(f.clock, "50:00"); f.setValue("work", 999); compare(f.work, 180); f.setValue("work", 25);
            for (let i = 2; i <= 4; i++) { f.start(t); t = f.endsAt; f.tick(t); if (i < 4) { t = f.endsAt; f.tick(t); } }
            compare(f.phase, "uzun"); compare(f.clock, "15:00"); compare(f.today(t0).count, 4);
            t = f.endsAt; f.tick(t); compare(f.done, 0); compare(f.phase, "calisma");
            // Atlanan tur sayilmaz
            f.start(t); f.skip(t + 1000); compare(f.phase, "kisa"); compare(f.today(t0).count, 4);
            f.stop(); compare(f.phase, ""); compare(f.today(t0).count, 4);
            // Uykuda gecen tur sayilmaz
            bitti.clear(); f.start(t); f.tick(t + 3600000); compare(f.phase, ""); compare(f.today(t0).count, 4); compare(bitti.signalArguments[0][1], "");
            // Kayit ve devam
            f.task = "ders"; f.start(t); const kayit = f.save(); f.stop(); f.load(kayit, t + 5 * 60000);
            compare(f.task, "ders"); verify(f.working); compare(f.clock, "20:00");
            // Seri ve hafta
            f.load('{"days":{"2026-11-27":[2,50],"2026-11-28":[1,25],"abc":[1,1]}}', t0);
            compare(f.streak(t0), 2); compare(f.week(t0).length, 7); compare(f.week(t0)[5].count, 1); compare(f.week(t0)[5].label, "Ct");
            compare(Object.keys(f.days).length, 2);
        }
    }
}
