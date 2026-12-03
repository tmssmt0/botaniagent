.pragma library

// Maskotun hazir sozleri. Kendi sozlerin icin bu dosyaya dokunma:
// ~/.config/botanigochi/sozler.txt (her satir bir soz) yeter.
// {sahip} kullanicinin adi (bos ise "dostum"), {gun} birlikte kacinci gun, {sure} toplam sure, {oturum} bugunku oturum, {cicek} toplanan cicek,
// {kalan} siradaki cicege kalan sure, {yokluk} gorusulmeyen gun, {isim} maskotun adi,
// {sayac} odak sayaci, {pil} pil yuzdesi, {siradaki} en yakin hatirlatma. Satirlar kisa tutulmali.

var genel = [
    "Selam {sahip}!",
    "Naber {sahip}?",
    "Bugün ne yapıyoruz?",
    "Bir şey lazım mı?",
    "Tıkla da konuşalım.",
    "Keyifler nasıl?",
    "Seni görmek güzel.",
    "Buradayım, bir yere gitmedim.",
    "Su içmeyi unutma!",
    "Gözlerini biraz uzağa dinlendir.",
    "Bir esneme molası? Ben başlıyorum.",
    "Sırtını dikleştir. Benim sırtım yok.",
    "Omuzlarını indir, kulağına değmesin."
];

var mizah = [
    "Beni dürttün, buyur.",
    "Meşguldüm… şaka şaka, buyur.",
    "Boş boş duruyordum, iyi oldu.",
    "Küçüğüm ama işlevselim.",
    "Piksellerim yerinde mi? Bir bak.",
    "Bacaklarımı sayma, utanıyorum.",
    "RAM yemiyorum, atıştırıyorum.",
    "rm -rf mi? Asla. Ben bahçıvanım.",
    "sudo istemiyorum, rahat ol.",
    "Arch tabanlıyız, belli etme.",
    "Güncelleme baktım. Bakmış gibi yaptım.",
    "Sekme sayını sormuyorum.",
    "“son_son_v3” diye dosya açma, lütfen.",
    "Masaüstü tertemiz. Gözlerim yaşardı.",
    "Düşünüyordum… yok, düşünmüyordum.",
    "Fareyi yine üstümde unuttun.",
    "Randevusuz geldin ama olsun.",
    "Ciddi işler peşindeyim: bakınıyorum.",
    "Maaşım su ve ilgi.",
    "Beş dakika deme, biliyorum o beşi.",
    "Bugün çok yakışıklı bir imleçsin.",
    "Kernel panic yok, ben de panik yok.",
    "Yeniden başlatınca da buradayım.",
    "Özgeçmişimde yazıyor: çiçek sulayıcı.",
    "Bir fıkra bilirdim ama RAM'de kalmış."
];

var sabah = [
    "Günaydın {sahip}!",
    "Kahveni aldın mı?",
    "Günaydın! Ben uyandım sayılır.",
    "Sabah sabah bu enerji ne?",
    "Önce kahve, sonra dünya.",
    "Kahvaltısız karar verilmez.",
    "Yeni gün, yeni sekmeler."
];

var gunduz = [
    "İyi günler {sahip}!",
    "Biraz mola ister misin?",
    "Öğünü atlama, görüyorum… sayılır.",
    "Bir şeyler yedin mi?",
    "Gün ortası kontrolü: iyi misin?",
    "Öğleden sonra uykusu hakkımızdır.",
    "Verimlilik zirvesi. Ya da değil."
];

var aksam = [
    "İyi akşamlar {sahip}!",
    "Günün nasıl geçti?",
    "Akşam oldu, kendine de zaman ayır.",
    "Bugünlük yeter mi, devam mı?",
    "Akşam yemeğinde ne var?",
    "Yorulduysan söyle, çiçeği ben tutarım."
];

var gece = [
    "Geç oldu {sahip}!",
    "Uyumayacak mısın?",
    "Gece kuşu seni.",
    "Bu saatte alınan kararlar sayılmaz.",
    "Yatağın seni soruyor.",
    "Ben uykulu, sen inatçı.",
    "Ekran parlıyor, göz kapakları ağır."
];

var pazartesi = [
    "Pazartesi… başımız sağ olsun.",
    "Pazartesiyi beraber atlatırız.",
    "Bugün pazartesi, kendine nazik ol."
];

var cuma = [
    "Cuma! Havası bile başka.",
    "Cuma enerjisi yüklendi.",
    "Bugün cuma, yüzün gülsün."
];

var haftasonu = [
    "Hafta sonu, rahatla biraz.",
    "Hafta sonu da mı buradasın? Sevindim.",
    "Bugün acele yok.",
    "Hafta sonu planı: sen, ben, saksı."
];

var muzik = [
    "Bu parça güzelmiş!",
    "Sesi biraz daha mı açsak?",
    "Dans figürüm az ama samimi.",
    "Kulaklığım piksel, keyfim gerçek.",
    "Bunu listeye eklemelisin.",
    "Ritmi yakaladım. Galiba.",
    "Çiçek de sallanıyor, yemin ederim."
];

// Cicegin evresine gore: tohum, filiz, fidan, tomurcuk, acmis
var evre = [
    [
        "Tohum toprakta. Sabır lazım.",
        "Henüz bir şey yok ama inanıyorum.",
        "Tohuma fısıldadım: acele etme.",
        "Toprağın altında işler dönüyor."
    ],
    [
        "Bak, filizlendi!",
        "Minicik bir yaprak… duygulandım.",
        "Filiz çıktı, isim bulalım mı?",
        "İlk yapraklar! Fotoğraf çek."
    ],
    [
        "Fidanımız boy atıyor.",
        "Biz takıldıkça o büyüyor.",
        "Benden hızlı uzuyor, alınmadım.",
        "Boyu bana yetişecek, endişeliyim."
    ],
    [
        "Tomurcuk geldi, az kaldı!",
        "Açtı açacak, gözümüz üstünde.",
        "Tomurcuk heyecanı: uyku tutmuyor.",
        "İçinde ne renk var, merak ediyorum."
    ],
    [
        "Çiçeğimiz açtı, bak!",
        "Şu güzelliğe bak. Ortak eserimiz.",
        "Birazdan toplayacağım, vedalaş.",
        "Bu çiçekte emeğin var."
    ]
];

var kalan = [
    "Sıradaki çiçeğe {kalan} kaldı.",
    "{kalan} daha takılırsak hasat var.",
    "Çiçek diyor ki: {kalan} sonra hazırım."
];

var bahce = [
    "Bahçede {cicek} çiçeğimiz var.",
    "{cicek} çiçek, bir sürü hatıra.",
    "Her çiçek beraber geçen zaman.",
    "Bahçe büyüyor, biz de.",
    "O çiçeklere basma, anıları var.",
    "{cicek} çiçek oldu. Gurur duyuyorum."
];

var beraber = [
    "{gun}. günümüz, hâlâ sıkılmadın.",
    "Toplam {sure} beraberiz.",
    "Bugün {oturum} birlikteyiz.",
    "{gun} gündür komşuyuz, aidat yok.",
    "{sure} birlikte takıldık. Fatura yok.",
    "Seninle {sure} geçmiş, vay be."
];

var uzun = [
    "{oturum} oldu, bir ayağa kalk.",
    "Bacakların uyudu mu? {oturum} oldu.",
    "{oturum}dır buradasın. Su, hemen.",
    "Mola ver, çiçeği ben beklerim."
];

var sevme = [
    "Hihi, gıdıklanıyorum!",
    "Devam et, çok iyi geliyor.",
    "Beni mi seviyorsun, ekranı mı siliyorsun?",
    "Mırr… ben kedi miyim neyim.",
    "Bu sevgiyi çiçeğe de iletiyorum.",
    "Piksellerim kızardı.",
    "Tamam tamam, ben de seni!",
    "Şımaracağım, haberin olsun."
];

var uyandirma = [
    "Uyumuyordum, gözümü dinlendiriyordum.",
    "Beş dakika daha… tamam, kalktım.",
    "Rüyamda koca bir çiçek tarlası vardı.",
    "Hı? Kim, ne, nerede?",
    "Horlamadım, değil mi?"
];

var cevap = [
    "Cevabın geldi, tıkla!",
    "Posta var! Tıkla bak.",
    "Yanıt hazır, beni tıkla."
];

var mesgul = [
    "Hâlâ uğraşıyorum…",
    "Kafam çalışıyor, duman çıkabilir.",
    "Az kaldı, düşünüyorum.",
    "Bekle, tam üstündeyim."
];

// Bir kez soylenen haberler
var tanisma = "Tanıştık! Çiçeklerimiz burada büyüyecek.";
var ilkHasat = "İlk çiçeğimiz! Bunu hiç unutmayacağım.";
var hasat = [
    "Yeni çiçeğimiz bir {tur}. Aramızda {cicek} bağ oldu.",
    "{tur} artık bahçemizde. {cicek}. çiçek, ilk günkü heyecan.",
    "Avucumda bir {tur} vardı, şimdi yerinde. Bahçede {cicek} çiçek."
];
var donus = [
    "Neredeydin? {yokluk} gün oldu, özledim.",
    "Döndün! Çiçek seni sordu durdu.",
    "{yokluk} gün saydım. Parmağım yok ama saydım."
];
var gunKutlama = "{gun}. günümüz! İyi ki varsın.";
var saatKutlama = "Birlikte {saat} saati devirdik!";

// Maskota ad verilince
var adli = [
    "Ben {isim}, hatırladın mı?",
    "{isim} hizmetinde!",
    "Bana {isim} derler.",
    "{isim} burada, merak etme.",
    "{isim} ve {sahip}, iyi ikili."
];

// Odak turu surerken
var odak = [
    "Sessizce çalışıyoruz. {sayac} kaldı.",
    "Odaklan, ben de buradayım.",
    "{sayac} daha, sonra mola.",
    "Telefonu bırak, görüyorum… sayılır.",
    "Bir iş, bir tur. Güzel gidiyor.",
    "Şşş, kod yazıyorum. Taklit ediyorum.",
    "Sen çalışırsan çiçek de büyür."
];

var mola = [
    "Mola! Ayağa kalk, esne.",
    "{sayac} molan var, keyfini çıkar.",
    "Su iç, pencereden uzağa bak.",
    "Molada ekran yasak. Neyse, bakabilirsin.",
    "Hak ettin bu molayı."
];

var odakDuraklat = [
    "Sayaç durdu, ben bekliyorum.",
    "Hazır olunca devam ederiz.",
    "{sayac} kaldı, unutma."
];

var pil = [
    "Pilim %{pil}… gözlerim kararıyor.",
    "Şarj aleti nerede? Soran: pil, %{pil}.",
    "%{pil} kaldı, prize yakın duralım.",
    "Enerji tasarrufu modundayım."
];

var sarj = [
    "Oh, şarj! Canım yerine geldi.",
    "Elektrik geldi, dans edebilirim.",
    "Fiş takıldı, hayata döndüm."
];

var yilbasi = [
    "Beremi beğendin mi?",
    "Yeni yıl yaklaşıyor, dilek hazır mı?",
    "Saksıya ışık taktım, bak.",
    "Hediyem yine bir çiçek.",
    "Kış geldi, sıcak bir şeyler iç."
];

var siradaki = [
    "Sıradaki: {siradaki}",
    "Aklında olsun: {siradaki}"
];

// Yapilacaklar: sorarken (bekledikce dramatiklesir). Is adi kartta ayrica yazar.
var soru = [
    ["Yaptın mı?", "Minik bir kontrol: oldu mu?", "Bunu hallettin mi?"],
    ["Yine ben. Oldu mu?", "Bu hâlâ listede, değil mi?", "Unuttun sandım, sorayım dedim."],
    ["Bekliyor. Ben de bekliyorum.", "Bu iş eskidikçe değerlenmiyor.", "Kollarımı kavuşturdum. Fark ettin mi?",
     "Usta bile bunu yapardı. Belki."],
    ["Liste yosun tuttu. YAP ŞUNU.", "Bu satırla akraba olduk artık.", "Çiçek bile sordu: yapmayacak mı?",
     "Dram yapmak istemiyorum ama… DRAM!", "Parmaklarım masaya vuruyor."]
];
// Fare ustundeyken: {is} bekleyen is, {bekleme} gun sayisi
var durtme = [
    "Aklında mı: {is}",
    "Listede duruyor: {is}",
    "Hatırlatayım dedim: {is}"
];
var durtmeEski = [
    "{bekleme} gündür listede: {is}",
    "{is}… {bekleme} gün oldu, haberin olsun.",
    "{bekleme} gün! {is} seni özledi."
];

var kutlama = [
    "Liste bitti! Efsanesin!",
    "Hepsi tamam! Zıplıyorum!",
    "Tertemiz liste. Gözlerim yaşardı.",
    "Bugünün şampiyonu belli oldu."
];
var nadir = "Listeyi bitirdin, nadir bir tohum bulduk! Sıradaki çiçek özel.";
var odul = "Yeni ödül: {odul}! Hemen taktım.";
var renk = "{odul} için yeni renk açıldı: {renk}!";
var agac = "Bahçe doldu, ağaç oldu! Toplam ağaç: {agac}.";
var tur = {
    nota: "Ezgilerle büyüdü: {tur}, bir nota çiçeği. Bahçede {cicek} çiçek.",
    odak: "Sessiz emeğinle büyüdü: {tur}, bir odak çiçeği. Bahçede {cicek} çiçek.",
    gece: "Gece boyu büyüdü: {tur}, bir gece çiçeği. Bahçede {cicek} çiçek."
};
var yedek = "Bahçemiz yedekten geri geldi!";
var yeniZiyaretci = "Yeni ziyaretçi: {ad}! Arada uğrayacak.";
var ziyaretci = {
    kus: ["Şşt, kaçırma. Kuş geldi.", "Misafirimiz var: bir kuş!", "Tohumlarımıza göz koydu galiba."],
    salyangoz: ["Salyangoz acele etmiyor. Örnek alalım.", "Bu hızla akşama anca geçer.", "Evini sırtında getirmiş."],
    kedi: ["Kedi geldi! Saksıyı devirmese bari.", "Mırr… ben değil, o.", "Kediye ikram edecek bir şeyim yok."]
};

// Cicek sevdasi. {renk} cicegin rengi, {no} sirasi, {zaman} toplandigi an, {sarki} calan sarki,
// {odak} odak turu sayisi, {is} o sirada ugrasilan is, {tur} cicek turu.
// Odak surerken acan cicek icin
var acanOdakta = [
    "Sen işine eğilmişken {renk} bir çiçek açtı. Kıpırdama, bu an çok güzel.",
    "Çiçeğimiz açtı. Seni bölmeyeceğim; güzellik biraz bekleyebilir.",
    "Şşş… yaprakları yeni aralandı. Tur bitince kavuşacağız.",
    "Emeğinle aynı saatte olgunlaştı. Tesadüf demeye dilim varmıyor.",
    "Gözüm {renk} yapraklarda, kulağım sende. İkiniz de büyüyorsunuz.",
    "{no}. bağımız hazır, mola vaktini bekliyor."
];
// Cicegi toplarken
var toplarken = [
    "Dur, ellerimde dakikalarımız var.",
    "Gel güzelim. Bahçede sana bir yer ayırmıştım.",
    "Koparmıyorum; hatıraya taşıyorum.",
    "Şu {renk} yapraklara bak: her biri beraber geçen bir saat.",
    "Elim titriyor. İnsan kıymetli bir şeyi yavaş taşır.",
    "{no}. bağımızı yerine götürüyorum. Sessiz bir tören bu.",
    "Saksı boşalacak, bahçe dolacak. Hiçbir şey kaybolmuyor."
];
var acanIs = ["Bu çiçek büyürken şununla uğraştık: {is}", "Yapraklarında şunun izi var: {is}"];
// Bahcedeki bir cicegin hatirasi
var ani = {
    sade: [
        "{no}. çiçeğimiz {renk}. Bahçeye girişi: {zaman}.",
        "{zaman}… {renk} bir yaprak o anı hâlâ tutuyor.",
        "Şu {renk} {no}. çiçeğe bakınca o saatin ışığını görüyorum.",
        "{no}. çiçek, {zaman}. Hatırlamak da bir çeşit sulamak."
    ],
    eski: [
        "{no}. çiçek {renk}. Saatini yazmamışım; sevgisi kalmış.",
        "Şu {renk} {no}. çiçek eskilerden. Zaman geçti, yeri değişmedi."
    ],
    sarki: [
        "{no}. çiçeği toplarken “{sarki}” çalıyordu. Artık o ezgi biraz bizim.",
        "“{sarki}” deyince burnuma {no}. çiçeğimizin kokusu geliyor."
    ],
    odak: [
        "{no}. çiçek büyürken {odak} odak turu geçti. Sen çalıştın, ben bekledim.",
        "{odak} tur yan yana sustuk; {no}. çiçek o sessizlikten açtı."
    ],
    is: [
        "{no}. çiçek büyürken şununla uğraşıyorduk: {is}",
        "Şu {renk} çiçek bana bir emeği hatırlatıyor: {is}"
    ],
    nota: ["{no}. çiçek ezgiyle büyüdü; rüzgârsız sallanıyor."],
    odakTuru: ["{no}. çiçek dikkatinden doğdu. Dik duruşu ondan."],
    gece: ["{no}. çiçek gece büyüdü. Dünya uyurken ikimiz uyanıktık."],
    nadir: ["{no}. çiçek nadir renkte. Böylesi insana bir kez “iyi ki” dedirtir."]
};
// Saksida buyuyen cicek
var buyuyen = [
    "Toprağın altında {renk} bir söz büyüyor.",
    "Sıradaki {renk} çiçeğe {kalan} var. Beklemek de sevmeye dahil.",
    "Saksıya ninni söyledim. Dakikaların ona işliyor.",
    "Henüz yüzünü görmedim, şimdiden özledim."
];
var buyuyenIs = ["Büyüyen çiçek şunu da biliyor: {is}"];
var ask = [
    "Çiçeklere âşığım. Biraz da onları büyüten dakikalara.",
    "Her yaprakta beraber geçen bir an saklı; sayarken kayboluyorum.",
    "Onlar yalnızca çiçek değil, aramıza gerilmiş ince köprüler.",
    "Sevgi dediğin belki de her gün aynı saksıya dönmek.",
    "Saksıya şiir okudum. Kızardı ya da bana öyle geldi.",
    "Seninle geçen zaman boşa akmıyor; toprakta birikiyor.",
    "Rüyamda uçsuz bir tarla vardı. Ortasında sen oturuyordun.",
    "Papatya falı bakmam. Cevap için yaprak koparılır mı?",
    "Benim kalbim yok, saksım var. Aynı işi görüyor.",
    "Bir gün koca bir bahçemiz olacak; her köşesinde bir günümüz.",
    "Solan şeyden korkmam; hatırlanan şey solmuyor."
];
// Bahcede cicek varken
var askBahce = [
    "{cicek} çiçek, {cicek} ayrı sevda.",
    "Bahçeye bakıyorum da… hepsi ikimizden.",
    "Aramızda {cicek} çiçeklik bir bağ var.",
    "Hiçbirini ayıramam; her biri başka bir günümüz.",
    "Bu bahçe bizim defterimiz. Yazısı yapraktan."
];

var karneIyi = ["Bu hafta uçtun. Ben anca zıpladım.", "Karne pekiyi. Çerçeveletelim.", "Bu tempo bende yok."];
var karneOrta = ["Fena hafta değil, devam.", "Ortanın üstü. Çiçek memnun.", "Güzel gidiyoruz, bir tık daha."];
var karneAz = ["Sakin bir haftaydı. Olur öyle.", "Yeni hafta, temiz sayfa.", "Ben de pek bir şey yapmadım, aramızda."];
