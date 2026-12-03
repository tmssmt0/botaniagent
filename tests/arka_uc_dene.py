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
veri = ev / ".local/share/botanigochi"
for d in (ev / ".local/bin", veri, kutu):
    d.mkdir(parents=True)
shutil.copy(asil / "bin/botanigochi-chat", ev / ".local/bin/")
shutil.copy(asil / "bin/botanigochi-onay", ev / ".local/bin/")
(veri / "tarayici.json").write_text('{"cihaz": "SAHTE-CIHAZ"}')
(kutu / "claude").write_text(f"""#!{sys.executable}
import json, os, sys
kok = {str(kok)!r}
n = sum(1 for _ in open(kok + "/cagri.jsonl")) if os.path.exists(kok + "/cagri.jsonl") else 0
with open(kok + "/cagri.jsonl", "a") as f:
    f.write(json.dumps({{"argv": sys.argv[1:], "girdi": sys.stdin.read(), "tur": os.environ["BOTANIGOCHI_RUN"],
                        "istek": os.environ["BOTANIGOCHI_ISTEK"]}}) + "\\n")
yanit = json.load(open(kok + "/yanitlar.json"))[n]
if yanit.pop("kullan", False):
    with open({str(veri / 'islem.log')!r}, "a") as f:
        f.write(json.dumps({{"tur": os.environ["BOTANIGOCHI_RUN"], "durum": "adim",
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
    s = subprocess.run([sys.executable, "-B", str(ev / ".local/bin/botanigochi-chat"), *arg],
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
kontrol("ikinci tarayicili", "--chrome" in a[1]["argv"] and "SAHTE-CIHAZ" in sistem(a[1]) and "botanigochi-mesaj-onayi" in sistem(a[1]))
kontrol("ayni oturum", devam(a[1]) == K)
kontrol("ayni tur ve istek", a[0]["tur"] == a[1]["tur"] and a[1]["istek"] == "whatsapptan Ali'ye selam yaz")
kontrol("devam notu", "kullanıcı yazmadı" in a[1]["girdi"] and "Ali" not in a[1]["girdi"])
kontrol("kart talimati iki cagride", all("@@YAPILACAK" in sistem(x) for x in a))
kontrol("kart satiri islendi", c["yanit"] == "Hazirladim." and c["yapilacak"][0]["metin"] == "Ali ile bulus", c)
kontrol("bayrak acildi", bayrak() is True)
kontrol("guvenlik durumu korundu", json.loads(durum.read_text()) == {"yerel": True, "ag": True, "tarayici": True}, durum.read_text())
ayni_ayar = [x["argv"][x["argv"].index("--settings") + 1] for x in a]
kontrol("iki cagride ayni onay ayari", ayni_ayar[0] == ayni_ayar[1] and "botanigochi-onay" in ayni_ayar[0])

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

print(f"{gecen} gecti, {kalan} kaldi")
shutil.rmtree(kok)
sys.exit(1 if kalan else 0)
