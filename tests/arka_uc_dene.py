#!/usr/bin/env python3
"""Arka ucu sahte claude ve sahte ev klasoruyle dener; gercek Claude calismaz."""
import base64
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.dont_write_bytecode = True
asil = Path(__file__).resolve().parent.parent
kok = Path(tempfile.mkdtemp(prefix="t-"))
ev, kutu = kok / "ev", kok / "bin"
veri = ev / ".local/share/botaniagent"
for d in (ev / ".local/bin", veri, kutu):
    d.mkdir(parents=True)
shutil.copy(asil / "bin/botaniagent-chat", ev / ".local/bin/")
shutil.copy(asil / "bin/botaniagent-onay", ev / ".local/bin/")
(veri / "tarayici.json").write_text('{"cihaz": "SAHTE-CIHAZ"}')
(kutu / "claude").write_text(f"""#!{sys.executable}
import json, os, sys
kok = {str(kok)!r}
n = sum(1 for _ in open(kok + "/cagri.jsonl")) if os.path.exists(kok + "/cagri.jsonl") else 0
with open(kok + "/cagri.jsonl", "a") as f:
    f.write(json.dumps({{"argv": sys.argv[1:], "girdi": sys.stdin.read(), "tur": os.environ["BOTANIAGENT_RUN"],
                        "istek": os.environ["BOTANIAGENT_ISTEK"]}}) + "\\n")
yanit = json.load(open(kok + "/yanitlar.json"))[n]
if yanit.pop("kullan", False):
    with open({str(veri / 'islem.log')!r}, "a") as f:
        f.write(json.dumps({{"tur": os.environ["BOTANIAGENT_RUN"], "durum": "adim",
                            "arac": "mcp__claude-in-chrome__navigate", "ayrinti": "navigate"}}) + "\\n")
print(json.dumps(yanit))
""")
(kutu / "claude").chmod(0o755)

K = "11111111-2222-3333-4444-555555555555"
gecen = kalan = 0


def kontrol(ad, kosul, ek=""):
    global gecen, kalan
    if kosul:
        gecen += 1
    else:
        kalan += 1
        print("KALDI:", ad, str(ek)[:300])


def y(metin, **ek):
    return {"result": metin, "session_id": K, "is_error": False, "subtype": "success", **ek}


def sor(mesaj, yanitlar, oturum="-", model="sonnet", kart=None):
    (kok / "cagri.jsonl").unlink(missing_ok=True)
    (kok / "yanitlar.json").write_text(json.dumps(yanitlar))
    arg = [base64.b64encode(mesaj.encode()).decode(), oturum, model]
    if kart is not None:
        arg.append(base64.b64encode(json.dumps(kart).encode()).decode())
    s = subprocess.run([sys.executable, "-B", str(ev / ".local/bin/botaniagent-chat"), *arg],
                       capture_output=True, text=True, env=dict(os.environ, HOME=str(ev), PATH=f"{kutu}:{os.environ['PATH']}"))
    cagrilar = [json.loads(l) for l in (kok / "cagri.jsonl").read_text().splitlines()]
    return json.loads(s.stdout), cagrilar


def sistem(c):
    return c["argv"][c["argv"].index("--system-prompt") + 1]


def devam(c):
    return c["argv"][c["argv"].index("--resume") + 1] if "--resume" in c["argv"] else None


durum = veri / "oturumlar" / f"{K}.json"
bayrak = lambda: json.loads(durum.read_text()).get("tarayici") if durum.exists() else None

# 1) Normal soru: tek cagri, tarayici yok
c, a = sor("2+2 kac", [y("4")])
kontrol("normal yanit", c["yanit"] == "4" and not c["hata"] and len(a) == 1, c)
kontrol("normal tarayicisiz", "--no-chrome" in a[0]["argv"] and "--chrome" not in a[0]["argv"])
kontrol("normal kisa not", "@@TARAYICI" in sistem(a[0]) and "SAHTE-CIHAZ" not in sistem(a[0]))
kontrol("normal durum yazmaz", not durum.exists())
for bayrak_adi in ("--permission-mode", "--strict-mcp-config", "--settings", "--tools"):
    kontrol("guvenlik bayragi " + bayrak_adi, bayrak_adi in a[0]["argv"])

# 2) Tarayici gereken istek: once isaret, sonra tarayiciyla ayni oturum
veri.joinpath("oturumlar").mkdir(exist_ok=True)
durum.write_text('{"yerel": true, "ag": true}')
kart = {"hatirlatmalar": [], "yapilacaklar": [], "ogren": False}
c, a = sor("whatsapptan Ali'ye selam yaz",
           [y("@@TARAYICI"), y('Hazirladim.\n@@YAPILACAK {"metin": "Ali ile bulus"}', kullan=True)], kart=kart)
kontrol("iki cagri", len(a) == 2, a)
kontrol("ilk tarayicisiz", "--no-chrome" in a[0]["argv"] and devam(a[0]) is None)
kontrol("ikinci tarayicili", "--chrome" in a[1]["argv"] and "SAHTE-CIHAZ" in sistem(a[1]) and "botaniagent-mesaj-onayi" in sistem(a[1]))
kontrol("ayni oturum", devam(a[1]) == K)
kontrol("ayni tur ve istek", a[0]["tur"] == a[1]["tur"] and a[1]["istek"] == "whatsapptan Ali'ye selam yaz")
kontrol("devam notu", "kullanıcı yazmadı" in a[1]["girdi"] and "Ali" not in a[1]["girdi"])
kontrol("kart talimati iki cagride", all("@@YAPILACAK" in sistem(x) for x in a))
kontrol("kart satiri islendi", c["yanit"] == "Hazirladim." and c["yapilacak"][0]["metin"] == "Ali ile bulus", c)
kontrol("bayrak acildi", bayrak() is True)
kontrol("guvenlik durumu korundu", json.loads(durum.read_text()) == {"yerel": True, "ag": True, "tarayici": True}, durum.read_text())
ayni_ayar = [x["argv"][x["argv"].index("--settings") + 1] for x in a]
kontrol("iki cagride ayni onay ayari", ayni_ayar[0] == ayni_ayar[1] and "botaniagent-onay" in ayni_ayar[0])

kontrol("talimat saklanmaz", all(x["argv"][x["argv"].index("--system-prompt-snapshot") + 1] == "off" for x in a))

# 3) Devam mesaji: tarayici bastan yuklu; kullanilmazsa bayrak kapanir
c, a = sor("evet gonder", [y("Tamam")], oturum=K)
kontrol("devam yuklu", len(a) == 1 and "--chrome" in a[0]["argv"] and devam(a[0]) == K, a)
kontrol("kullanilmayinca kapandi", bayrak() is False and json.loads(durum.read_text())["yerel"] is True)
c, a = sor("tesekkurler", [y("Rica ederim")], oturum=K)
kontrol("sonraki tarayicisiz", len(a) == 1 and "--no-chrome" in a[0]["argv"])

# 4) Yukluyken kullanilirsa yuklu kalir
durum.write_text('{"tarayici": true}')
c, a = sor("bak bakalim", [y("Baktim", kullan=True)], oturum=K)
kontrol("kullaninca acik kalir", bayrak() is True and "--chrome" in a[0]["argv"])

# 5) Isaret tekrar gelirse dongu yok, ham satir gorunmez
durum.write_text("{}")
c, a = sor("x", [y("@@TARAYICI"), y("@@TARAYICI")])
kontrol("dongu yok", len(a) == 2 and "@@" not in c["yanit"] and "tarayıcı" in c["yanit"], c)
c, a = sor("x", [y("Bir bakayim.\n`@@TARAYICI`"), y("Sonuc")])
kontrol("susleme ile isaret", len(a) == 2 and c["yanit"] == "Sonuc", c)
c, a = sor("@@TARAYICI nedir", [y("@@TARAYICI satiri bir ic isarettir.")])
kontrol("cumle icindeki isaret tetiklemez", len(a) == 1, c)

# 6) Haiku ve ayarsiz kurulum: tarayici hic yuklenmez
durum.write_text('{"tarayici": true}')
c, a = sor("x", [y("@@TARAYICI")], oturum=K, model="haiku")
kontrol("haiku tek cagri", len(a) == 1 and "--no-chrome" in a[0]["argv"] and "Haiku" in sistem(a[0]) and "@@" not in c["yanit"], c)
(veri / "tarayici.json").rename(veri / "saklandi.json")
c, a = sor("x", [y("@@TARAYICI")], oturum=K)
kontrol("ayarsiz", len(a) == 1 and "--no-chrome" in a[0]["argv"] and "Claude Tarayıcısı" not in sistem(a[0]), c)
(veri / "saklandi.json").rename(veri / "tarayici.json")

# 7) Hata ve tur siniri eskisi gibi
c, a = sor("x", [{"is_error": True, "result": "limit doldu", "session_id": K}])
kontrol("hata", c["hata"] == "limit doldu" and len(a) == 1, c)
c, a = sor("x", [{"is_error": True, "subtype": "error_max_turns", "session_id": K}])
kontrol("tur siniri", "uzadı" in c["yanit"] and c["oturum"] == K, c)

# 8) Bozuk durum dosyasi degistirilmez
durum.write_text("bozuk{")
c, a = sor("x", [y("tamam", kullan=True)], oturum=K)
kontrol("bozuk durum korunur", durum.read_text() == "bozuk{" and "--no-chrome" in a[0]["argv"] and c["yanit"] == "tamam", c)

# 9) Tani araci: gunluk temizleme, rapor ve deneme
import importlib.machinery, importlib.util
_l = importlib.machinery.SourceFileLoader("tani", str(asil / "bin/botaniagent-tani"))
_sp = importlib.util.spec_from_loader("tani", _l); tani = importlib.util.module_from_spec(_sp); _l.exec_module(tani)
t = tani.temizle("file:///home/kisi/.local/x.qml:5: TypeError: a", "/home/kisi", "kisi")
kontrol("gunluk satirinda ev klasoru ve kullanici adi silinir", "kisi" not in t.replace("kullanici", "") and "~/.local/x.qml" in t, t)
kontrol("uzun gunluk satiri kisaltilir", len(tani.temizle("x" * 500)) == 200)
kontrol("rapor surum ve aractan olusur", tani.rapor("1.2.3", "tr").startswith(tani.rapor("1.2.3", "tr").split("\n")[0]) and "Araçlar:" in tani.rapor("1.2.3", "tr") and "Son hatalar:" in tani.rapor("1.2.3", "tr"))
d = tani.deneme()
kontrol("deneme her kontrol icin (tamam, aciklama, cozum) verir", len(d) >= 8 and all(len(x) == 3 and isinstance(x[0], bool) and x[1] and x[2] for x in d), str(d)[:200])
cikti = subprocess.run([str(asil / "bin/botaniagent-tani"), "deneme"], capture_output=True, text=True, timeout=60).stdout
kontrol("deneme komutu okunur satirlar yazar", cikti.count("✓") + cikti.count("✗") == len(d), cikti)

# 10) Tasima araci: sohbet metni ve bahce karti (sahte kdialog ve gecici klasorle)
tasi = str(asil / "bin/botaniagent-tasi")
hedef = kok / "cikti"; hedef.mkdir(); calisma = kok / "calisma"; calisma.mkdir()
(kutu / "kdialog").write_text("#!/bin/sh\necho \"$KDIALOG_YOL\"\n"); (kutu / "kdialog").chmod(0o755)
def tasi_calistir(*arg, yol=""):
    s = subprocess.run([tasi, *arg], capture_output=True, text=True, timeout=30,
                       env=dict(os.environ, PATH=str(kutu) + ":" + os.environ["PATH"], XDG_RUNTIME_DIR=str(calisma), KDIALOG_YOL=yol))
    return json.loads(s.stdout.strip().splitlines()[-1])
r = tasi_calistir("metin", base64.b64encode("# Başlık\n\n**Sen:** merhaba ğüşiöç\n".encode()).decode(), yol=str(hedef / "sohbet"))
kontrol("sohbet metni .md olarak yazilir", r["durum"] == "tamam" and (hedef / "sohbet.md").read_text() == "# Başlık\n\n**Sen:** merhaba ğüşiöç\n", r)
r = tasi_calistir("metin", "bozuk!!", yol=str(hedef / "x")); kontrol("bozuk metin reddedilir", r["durum"] == "hata", r)
r = tasi_calistir("metin", base64.b64encode(b"a").decode(), yol=""); kontrol("pencere iptalinde dosya yazilmaz", r["durum"] == "iptal", r)
g = tasi_calistir("gecici"); gp = Path(g["yol"])
kontrol("gecici dosya kullaniciya ozel ve png adli", g["durum"] == "tamam" and gp.parent == calisma and gp.name.startswith("botaniagent-bahce-") and gp.suffix == ".png" and (gp.stat().st_mode & 0o077) == 0, g)
gp.write_bytes(b"degil png")
r = tasi_calistir("resim", str(gp), yol=str(hedef / "kart")); kontrol("png olmayan reddedilir ve silinir", r["durum"] == "hata" and not gp.exists(), r)
g = tasi_calistir("gecici"); gp = Path(g["yol"]); gp.write_bytes(b"\x89PNG\r\n\x1a\n" + b"0" * 50)
r = tasi_calistir("resim", str(gp), yol=str(hedef / "kart")); kontrol("png kopyalanir, gecici silinir", r["durum"] == "tamam" and (hedef / "kart.png").exists() and not gp.exists(), r)
baska = kok / "baska.png"; baska.write_bytes(b"\x89PNG\r\n\x1a\n"); r = tasi_calistir("resim", str(baska), yol=str(hedef / "k2"))
kontrol("gecici klasor disindaki dosya kullanilmaz", r["durum"] == "hata" and baska.exists() and not (hedef / "k2.png").exists(), r)

print(f"{gecen} gecti, {kalan} kaldi")
shutil.rmtree(kok)
sys.exit(1 if kalan else 0)
