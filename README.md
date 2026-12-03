# 🌸 Botanigochi

KDE Plasma 6 için masaüstü maskotu: çiçek yetiştirir, yapılacaklarını ve hatırlatmalarını takip eder,
pomodoro odağında seninle çalışır ve [Claude Code](https://claude.com/claude-code) ile sohbet eder.
Yetiştirdiğin çiçekler 37 kurgusal türden biri olur; albümdeki ansiklopedi hepsini ve anlamlarını gösterir.

> **Resmî değildir.** Bu, kişisel bir hobi projesidir; Anthropic ile bağlantısı veya onayı yoktur.
> "Claude", Anthropic'in ticari markasıdır.

*English:* an unofficial KDE Plasma 6 desktop pet that grows (fictional) flowers, tracks your todos and
reminders, runs pomodoro focus rounds and chats through the Claude Code CLI. UI text is Turkish.

## Gereksinimler
- KDE Plasma 6 (Wayland/X11), `kpackagetool6`
- Python 3, Qt 6 (`/usr/lib/qt6/bin/qml`)
- [Claude Code](https://claude.com/claude-code) kurulu ve giriş yapılmış (`claude`)
- Sesler için `pw-play` (isteğe bağlı)

## Kurulum
```bash
git clone https://github.com/tmssmt0/botanigochi.git botanigochi
cd botanigochi
./install.sh
```
Sonra masaüstüne sağ tık → *Widget ekle* → **Botanigochi**. Maskot sekmesinde ona bir ad ve sana
nasıl hitap edeceğini yazabilirsin. Güncellemek için `./install.sh`'ı tekrar çalıştır;
kaldırmak için `./uninstall.sh`.

## ⚠️ Güvenlik
Sohbet, `claude -p` ile **senin bilgisayarında** komut/araç çalıştırabilen bir ajan başlatır.
Her araç çağrısı `botanigochi-onay` kapısından geçer; bankacılık/ödeme siteleri ve hassas klasörler
(şifre kasaları, ssh anahtarları vb.) yasaklıdır, gönderim/silme gibi işler onay penceresi ister.
Bu koruma tam değildir: ne onayladığına dikkat et, kodu okuyup riskleri kendin değerlendir.
Sorumluluk kullanıcıdadır (bkz. LICENSE).

## Testler
```bash
python3 tests/birim.py          # QML bileşen testleri
python3 tests/arka_uc_dene.py   # arka uç betikleri
```

## Lisans
MIT
