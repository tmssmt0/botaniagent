#!/usr/bin/env python3
"""Widget bilesen testleri: guncel QML dosyalarini gecici klasore kopyalayip calistirir."""
import os, re, shutil, subprocess, sys, tempfile
from pathlib import Path

burasi = Path(__file__).parent
Path("/tmp/botaniagent-birim").mkdir(exist_ok=True)  # testlerin ekran goruntuleri
ui = burasi.parent / "plasmoid/contents/ui"
hata = 0
for test in sorted((burasi / "birim").glob("tst_*.qml")):
    with tempfile.TemporaryDirectory() as t:
        shutil.copytree(ui, t, dirs_exist_ok=True)
        shutil.copy(test, t)
        try:
            s = subprocess.run(["/usr/lib/qt6/bin/qmltestrunner", "-input", f"{t}/{test.name}"], cwd=t, text=True,
                               capture_output=True, timeout=120,
                               env=dict(os.environ, QT_QPA_PLATFORM="offscreen", QT_FORCE_STDERR_LOGGING="1"))
            ozet = re.findall(r"Totals: .*", s.stdout + s.stderr)
            print(test.name, "|", ozet[-1] if ozet else "ozet yok", "| cikis", s.returncode)
            hata += s.returncode != 0
        except subprocess.TimeoutExpired:
            print(test.name, "| sure asimi"); hata += 1
sys.exit(1 if hata else 0)
