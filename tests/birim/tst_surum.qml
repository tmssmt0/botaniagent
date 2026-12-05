import QtQuick
import QtTest
import "surum.js" as S

TestCase {
    name: "surum"
    function test_karsilastirma() {
        verify(S.yeniMi("1.0", "v1.1")); verify(S.yeniMi("1.0", "1.0.1")); verify(S.yeniMi("v1.9", "v2.0"));
        verify(!S.yeniMi("1.1", "1.1")); verify(!S.yeniMi("1.2", "1.1.9")); verify(!S.yeniMi("1.0", "sürüm")); verify(!S.yeniMi("", "1.0"));
        compare(JSON.stringify(S.parcala("v1.2.3")), "[1,2,3]"); compare(S.parcala("x"), null);
    }
    function test_depo() {
        compare(S.depoAdi("https://github.com/tmssmt0/botaniagent"), "tmssmt0/botaniagent");
        compare(S.depoAdi("https://github.com/a/b.git"), "a/b"); compare(S.depoAdi("https://github.com/a/b/"), "a/b");
        compare(S.depoAdi("http://github.com/a/b"), ""); compare(S.depoAdi("https://evil.com/a/b"), ""); compare(S.depoAdi("https://github.com/a/b'; rm -rf ~ #"), ""); compare(S.depoAdi(""), "");
    }
    function test_etiketler() {
        compare(S.enYeni('[{"name":"v1.0"},{"name":"v1.2"},{"name":"v1.10"},{"name":"deneme"}]'), "v1.10");
        compare(S.enYeni('[]'), ""); compare(S.enYeni('bozuk'), ""); compare(S.enYeni('{"message":"Not Found"}'), "");
    }
}
