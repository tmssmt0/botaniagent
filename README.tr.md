# 🌸 Botaniagent

[English](README.md) · Türkçe

![Botaniagent'in maskotu ve çiçek bahçesi](docs/hero.png)

KDE Plasma 6 için, [Claude Code](https://claude.com/claude-code) ile çalışan sevimli bir masaüstü yoldaşı.
Masaüstünde küçük bir piksel maskot olarak durur; Claude Code üzerinden sohbet eder, yapılacaklarını ve
hatırlatmalarını tutar, seninle pomodoro odak turları çalışır ve sen çalışırken kurgusal çiçeklerden küçük bir
bahçe yetiştirir. Her çiçek 38 kurgusal türden biri olur; albümdeki ansiklopedi hepsini ve anlamlarını gösterir.
Arayüz ve maskotun sözleri **Türkçe ve İngilizce** gelir (Ayar → Dil).

> **Resmî değildir.** Bu, kişisel bir hobi projesidir; Anthropic ile bağlantısı veya onayı yoktur.
> "Claude", Anthropic'in ticari markasıdır.

## Neler yapar
- Masaüstünden Claude Code ile **sohbet**; hatırlatma veya yapılacak eklemesini isteyebilirsin.
- **Yapılacaklar** ve **hatırlatmalar** (düz yazıyla: `yarın 19:00 anneyi ara`, `her pazartesi 09:00 toplantı`,
  `her ayın 15'i 10:00 kira`), masaüstü bildirimleriyle.
- **Odak sayacı** (pomodoro): haftalık grafik, seri ve başarımlar.
- Çalışırken büyüyen **çiçek bahçesi**; ruh halleri, mevsim kıyafetleri, müzikle dans ve bir sürü sözü olan **maskot**.
- Yedekleme / geri yükleme, sohbeti dışa aktarma, bahçe kartı (PNG), güncelleme bildirimi ve yerleşik tanı raporu.

![Odak sayacı, yapılacaklar, hatırlatmalar ve maskot sekmesi (arayüz İngilizce)](docs/tabs.png)

## Gereksinimler
- KDE Plasma 6 (Wayland/X11), `kpackagetool6`
- Python 3, Qt 6 (`/usr/lib/qt6/bin/qml`)
- [Claude Code](https://claude.com/claude-code) kurulu ve giriş yapılmış (`claude`)
- Belirli özellikler için isteğe bağlı: `kdialog` (dosya pencereleri: yedek, sohbet dışa aktarma),
  `pw-play` (sesler), `pactl` (maskot her uygulamadaki müziğe dans eder), `curl` (güncelleme denetimi),
  `xdg-open` (bağlantı açma), `busctl` (tarayıcıdaki şarkı bilgisi)

Ayar → *Araçlar ve tanı* bölümü bunlardan hangilerinin eksik olduğunu söyler.

## Kurulum
```bash
git clone https://github.com/tmssmt0/botaniagent.git botaniagent
cd botaniagent
./install.sh
```
Sonra masaüstüne sağ tık → *Widget ekle* → **Botaniagent**. İlk açılışta seni karşılar; dil, maskotun adı ve
sana nasıl hitap edeceği buradan seçilir. Güncellemek için `./install.sh`'ı tekrar çalıştır;
kaldırmak için `./uninstall.sh`.

İlk seferde terminalde bir kez `claude` çalıştırıp giriş yap.

## Bir şey ters mi gidiyor?
Terminalde kurulum denemesini çalıştır:
```bash
botaniagent-tani deneme
```
Ya da Ayar → *Hata bildir*: kısa bir tanı raporunu (sürümler, eksik araçlar, son hatalar; kişisel bilgi yok)
panoya kopyalar ve hata formunu açar. Kendiliğinden hiçbir şey gönderilmez.

## Ayarlar
**Ayar** sekmesinden dil, renk teması (beş hazır tema ve bir Cadılar Bayramı teması), kart saydamlığı, köşe
yuvarlaklığı, sesler ve ses seviyesi, özel ses dosyası, maskotun hangi uygulamalardaki müziğe dans edeceği ve hangi
bildirimleri alacağın değiştirilir.

## ⚠️ Güvenlik
Sohbet, `claude -p` ile **senin bilgisayarında** komut/araç çalıştırabilen bir ajan başlatır.
Her araç çağrısı `botaniagent-onay` kapısından geçer; bankacılık/ödeme siteleri ve hassas klasörler
(şifre kasaları, ssh anahtarları vb.) yasaklıdır, gönderim/silme gibi işler onay penceresi ister.
Bu koruma tam değildir: ne onayladığına dikkat et, kodu okuyup riskleri kendin değerlendir.
Sorumluluk kullanıcıdadır (bkz. LICENSE).

## Bu proje hakkında
Kodun büyük kısmı yapay zekâ yardımıyla (Claude Code) yazıldı; yönlendirmesi, gözden geçirilmesi ve testi yazarına aittir.
Her hobi yazılımı gibi ele al: ne yaptığını okumadan güvenme, özellikle bilgisayarında araç çalıştırabilen sohbete.
Güvenlik sorunlarını özel olarak bildir (bkz. [SECURITY.md](SECURITY.md)).

## Katkı ve testler
Bkz. [CONTRIBUTING.md](CONTRIBUTING.md). Kod adları ve yorumlar çoğunlukla Türkçedir (proje kişisel bir widget olarak
başladı); kullanıcının gördüğü her şey çevrilidir.
```bash
python3 tests/birim.py          # QML bileşen testleri
python3 tests/arka_uc_dene.py   # arka uç betikleri
```

## Lisans
MIT
