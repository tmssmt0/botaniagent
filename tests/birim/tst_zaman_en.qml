import QtQuick
import QtTest
import "hatirlatma.js" as Z

TestCase {
    name: "zamanEn"
    readonly property double now: new Date(2026, 10, 29, 14, 0).getTime()   // Pazar
    function at(g, a, d, s, dk) { return new Date(2026, a, g, s, dk).getTime(); }
    function test_ingilizce_yazim() {
        Z.dilAyarla("en");
        let r = Z.ayristir("in 20 min laundry", now); compare(r.at, now + 20 * 60000); compare(r.text, "laundry");
        r = Z.ayristir("In 2 hours tea", now); compare(r.at, now + 120 * 60000); compare(r.text, "tea");
        r = Z.ayristir("1h 30m stretch", now); compare(r.at, now + 90 * 60000);
        r = Z.ayristir("tomorrow 7pm call mom", now); compare(r.at, at(30, 10, 0, 19, 0)); compare(r.text, "call mom");
        r = Z.ayristir("call mom tomorrow 7:30 pm", now); compare(r.at, at(30, 10, 0, 19, 30)); compare(r.text, "call mom");
        r = Z.ayristir("friday 6pm rehearsal", now); compare(r.at, at(4, 11, 0, 18, 0)); compare(r.text, "rehearsal");
        r = Z.ayristir("FRIDAY 12am night", now); compare(r.at, at(4, 11, 0, 0, 0));
        r = Z.ayristir("every day 10pm water", now); compare(r.repeat, "gunluk"); compare(r.text, "water");
        r = Z.ayristir("every Monday 9am standup", now); compare(r.repeat, "haftalik"); compare(r.text, "standup");
        r = Z.ayristir("weekdays 8:30 gym", now); compare(r.repeat, "haftaici");
        r = Z.ayristir("dec 25 12:00 gift", now); compare(r.at, at(25, 11, 0, 12, 0)); compare(r.text, "gift");
        r = Z.ayristir("25th of December 9am party", now); compare(r.at, at(25, 11, 0, 9, 0));
        r = Z.ayristir("every month on the 15th 9am rent", now); compare(r.repeat, "aylik"); compare(r.day, 15); compare(r.text, "rent"); compare(r.at, at(15, 11, 0, 9, 0));
        r = Z.ayristir("monthly 9am rent", now); compare(r.repeat, "aylik"); compare(r.day, 29); compare(r.text, "rent");
        r = Z.ayristir("rent every month on the 1st 10:00", now); compare(r.repeat, "aylik"); compare(r.day, 1); compare(r.text, "rent");
        compare(Z.tekrarAdi("aylik", at(15, 11, 0, 9, 0), 15), "every month on the 15th");
        compare(Z.tekrarAdi("aylik", at(1, 11, 0, 9, 0), 1), "every month on the 1st"); compare(Z.tekrarAdi("aylik", at(2, 11, 0, 9, 0), 22), "every month on the 22nd");
        compare(Z.tekrarAdi("aylik", at(2, 11, 0, 9, 0), 3), "every month on the 3rd"); compare(Z.tekrarAdi("aylik", at(2, 11, 0, 9, 0), 11), "every month on the 11th");
        compare(Z.zaman(at(30, 10, 0, 19, 0), now), "tomorrow 19:00");
        compare(Z.zaman(at(25, 11, 0, 12, 0), now), "Dec 25 12:00");
        compare(Z.tekrarAdi("haftalik", at(4, 11, 0, 9, 0)), "every Friday");
        r = Z.ayristir("", now); verify(r.error.indexOf("Add a time") === 0);
        r = Z.ayristir("tomorrow", now); verify(r.error.indexOf("What should I remind") === 0);
        Z.dilAyarla("tr");
    }
    function test_turkce_bozulmadi() {
        Z.dilAyarla("tr");
        let r = Z.ayristir("yarın 10:00 diş", now); compare(r.at, at(30, 10, 0, 10, 0)); compare(r.text, "diş");
        r = Z.ayristir("20 dk çamaşır", now); compare(r.at, now + 20 * 60000);
        compare(Z.zaman(at(30, 10, 0, 19, 0), now), "yarın 19:00");
        verify(Z.ayristir("", now).error.indexOf("Zamanı yaz") === 0);
    }
}
