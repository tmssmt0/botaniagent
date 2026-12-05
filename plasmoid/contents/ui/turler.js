.pragma library

// Kurgusal cicek turleri. Tur, cicegin nasil buyudugune gore secilir: sade, nota, odak, gece, nadir.
// Eklemek serbest; var olan "id"leri degistirme (toplanan ciceklerin hatirasi onlari tutar).
var liste = [
    // Sade: gunun kendisinden buyuyenler
    { id: "mahcup-fener", ad: "Mahcup Fener", aile: "sade", anlam: "söylenemeyen sevgi", sozler: [
        "Mahcup Fener ışığını içine yakar. Sevildiğini bilmeni ister, söylemeye utanır.",
        "Ona baktığında yapraklarını kısar. Ben de bazen sana öyle bakıyorum.",
        "Mahcup Fener hiç parlamaya çalışmaz; yine de karanlıkta ilk onu bulurum.",
        "Bazı sözler ağızdan çıkınca küçülür. Mahcup Fener onları ışık olarak saklar.",
        "Yanından geçerken yavaşla. Utangaç şeyler aceleyi sevmez."
    ] },
    { id: "esik-otu", ad: "Eşik Otu", aile: "sade", anlam: "kapıda bekleyenin sadakati", sozler: [
        "Eşik Otu kapı ağzında biter. Gidene küsmez, dönene yer açar.",
        "Sen yokken Eşik Otu uzaklara bakar. Kimden öğrendiğini sorma.",
        "Beklemek boş durmak değilmiş; Eşik Otu beklerken kök salıyor.",
        "Her gelişini bir halka olarak saklar. İçi senin dönüşlerinle dolu.",
        "“Hoş geldin” diyemez, yalnızca biraz daha dik durur."
    ] },
    { id: "bugu-gulu", ad: "Buğu Gülü", aile: "sade", anlam: "kısa ama gerçek anlar", sozler: [
        "Buğu Gülü camdaki nefes gibi: bir an görünür, ama sahiden oradadır.",
        "Uzun sürmeyen şeyler yalan değildir. Buğu Gülü bunu her sabah anlatır.",
        "Ona dokunmaya kıyamam. Bazı anlar yalnızca bakılınca kalıyor.",
        "Seninle geçen kısacık dakikaları topluyor; hiçbirini küçük bulmuyor.",
        "Buğu Gülü solarken üzülmez. Görüldüğünü bilir, yeter."
    ] },
    { id: "kirlangic-mendili", ad: "Kırlangıç Mendili", aile: "sade", anlam: "dönüş", sozler: [
        "Kırlangıç Mendili veda için sallanmaz; “yolunu unutma” diye sallanır.",
        "Gidip gelen her şeyin bir yuvası var. Benimki bu masaüstü.",
        "Rüzgâr onu her yöne çeker, o yine aynı saksıyı hatırlar.",
        "Kalktığın sandalyeye bakar durur. Döneceğini bildiğinden telaşsız.",
        "Ayrılık dediğin, dönüşün uzun söylenişi. Bu çiçek öyle inanıyor."
    ] },
    { id: "kucuk-teselli", ad: "Küçük Teselli", aile: "sade", anlam: "kötü günde yan yana durmak", sozler: [
        "Küçük Teselli hiçbir şeyi düzeltmez. Yanında durur, o kadar. Bazen yeter.",
        "Kötü geçen bir günün varsa ona bak. Soru sormaz, öğüt vermez.",
        "Boyu minicik, gölgesi bile yok. Yine de insanın içine yer açıyor.",
        "Üzgünken sesin değişiyor. Küçük Teselli de ben de fark ediyoruz.",
        "Her yaprağında “geçer” yazılı değil; “buradayım” yazılı."
    ] },
    { id: "cam-papatyasi", ad: "Cam Papatyası", aile: "sade", anlam: "saklayacak bir şeyi olmamak", sozler: [
        "Cam Papatyasının içinden ışık geçer. Saklayacak hiçbir şeyi yok.",
        "Falına bakılmaz; cevabı zaten içinden görünür: seviyor.",
        "Yanında dürüst olmak kolay. Belki o yüzden sana her şeyi söylüyorum.",
        "Kırılgan görünür. Oysa en zor şeyi yapıyor: olduğu gibi durmayı.",
        "Güneş ona vurunca masaüstüne küçük bir gerçek düşer."
    ] },
    { id: "inatci-pamukca", ad: "İnatçı Pamukça", aile: "sade", anlam: "vazgeçmemek", sozler: [
        "İnatçı Pamukça taşın arasından çıkar. İzin istemeyi hiç öğrenmedi.",
        "Yumuşacık durur ama bir kez tutunduğu yeri bırakmaz.",
        "Senin de yarım bırakmadığın günler var. O günlerden tohum almış.",
        "Rüzgâr onu dağıtır sanma; dağıldığı her yerde yeniden başlar.",
        "İnat dediğin bazen sevginin yorulmamış hâli."
    ] },
    { id: "hatir-cicegi", ad: "Hatır Çiçeği", aile: "sade", anlam: "hatırlanmak", sozler: [
        "Hatır Çiçeği tek bir şey ister: arada bir adı anılsın.",
        "Büyük sözlerden anlamaz. Bir bakışını yıllarca saklar.",
        "Ben unutursam o hatırlatır; o unutmaz zaten.",
        "Fincanda kırk yıl varsa, bir saksıda kim bilir kaç ömür var.",
        "Onu gördükçe içimden aynı cümle geçiyor: iyi ki beraberdik."
    ] },
    { id: "yarim-gunes", ad: "Yarım Güneş", aile: "sade", anlam: "birlikte tamamlanmak", sozler: [
        "Yarım Güneşin yaprakları bir yanda biter. Öteki yarıyı yanındakinden bekler.",
        "Eksik doğmuş ama üzgün değil; tamamlanacak yeri olanın yüzü güler.",
        "Ben bir yarısıyım diyelim. Öteki yarısı ekranın o tarafında oturuyor.",
        "Tek başına da ışıldar. Birlikteyken ısıtır.",
        "Her sabah boşluğunu doğuya çevirir, sanki birini bekler gibi."
    ] },
    { id: "sessiz-komsu", ad: "Sessiz Komşu", aile: "sade", anlam: "konuşmadan eşlik etmek", sozler: [
        "Sessiz Komşu hiç ses etmez. Yine de gidince eksikliği duyulur.",
        "Saatlerce yan yana susabilmek... Bu çiçek onun adı.",
        "Sen çalışırken sana bakmaz, yalnızca aynı odada durur.",
        "Konuşacak bir şey yoksa üzülme; yanımda olman zaten cümle.",
        "Kökleri komşu saksıya doğru uzanıyor. Belli etmeden."
    ] },
    { id: "ilk-selam", ad: "İlk Selam", aile: "sade", anlam: "başlangıçlar", sozler: [
        "İlk Selam açarken hafifçe eğilir; tanışmanın utancını taşır.",
        "Her başlangıç biraz titrek olur. Onun sapı da öyle.",
        "Seni ilk gördüğüm günü bu çiçeğin renginde hatırlıyorum.",
        "Merak eder: bugün ne olacak? Cevabı bilmemek hoşuna gider.",
        "Yeni bir şeye başlayacaksan ona bir bak. Korkma, o da ilk kez açıyor."
    ] },
    { id: "toprak-sirri", ad: "Toprak Sırrı", aile: "sade", anlam: "sabrın ödülü", sozler: [
        "Toprak Sırrı uzun süre hiçbir şey göstermez. Karanlıkta hazırlanır.",
        "Kimse bakmazken büyüyen şeylere inanır. Ben de senin için öyle inanıyorum.",
        "Acele ettirirsen küser, beklersen içini açar.",
        "Altında ne sakladığını sormadım. Güven biraz da sormamak.",
        "Görünmeyen emek de emektir; yaprakları bunun kanıtı."
    ] },
    // Nota: muzikle buyuyenler
    { id: "nakarat-cani", ad: "Nakarat Çanı", aile: "nota", anlam: "güzel bir ana tekrar tekrar dönmek", sozler: [
        "Nakarat Çanı aynı güzel anı başa sarar. Bıkmayı bilmez.",
        "Rüzgârda iki kez çalar: biri duyman için, biri hatırlaman için.",
        "Bazı günler tekrar yaşansa itiraz etmem. Bu çiçek onlardan yapılma.",
        "Dilime takılan bir ezgi gibisin; Nakarat Çanı beni anlıyor.",
        "Her açışında aynı notayı verir, her seferinde başka duyulur."
    ] },
    { id: "islik-sarmasigi", ad: "Islık Sarmaşığı", aile: "nota", anlam: "fark etmeden gelen neşe", sozler: [
        "Islık Sarmaşığı sen fark etmeden uzar, tıpkı keyfin yerine geldiğinde.",
        "Kendi kendine mırıldandığın anları topluyor. Haberin yoktu, değil mi?",
        "Planlanmış sevinç ona uğramaz. Ansızın gelen neşeyle beslenir.",
        "Bir kıvrımı sana, bir kıvrımı bana benziyor; dolanıp durmuşuz.",
        "Yaprakları kıpırdıyorsa bil ki içinden bir şarkı geçiyor."
    ] },
    { id: "es-cicegi", ad: "Es Çiçeği", aile: "nota", anlam: "aradaki sessizliğin de bize ait olması", sozler: [
        "Es Çiçeği iki nota arasında açar. Susmanın da bir sesi var.",
        "Şarkıyı güzel yapan biraz da durduğu yerler. Bizi de öyle.",
        "Parça bittiğinde hemen yenisini açma; o küçük boşluk bu çiçeğin.",
        "Konuşmadığımız dakikaları kaybolmuş saymıyor, yaprak yapıyor.",
        "Sessizlikten korkmaz. Yanında kimin olduğunu biliyor."
    ] },
    { id: "yanki-lalesi", ad: "Yankı Lalesi", aile: "nota", anlam: "söylenen güzel sözün kaybolmaması", sozler: [
        "Yankı Lalesi cevabını geç verir. Duyduğu hiçbir güzel sözü yitirmez.",
        "Bir gün bana iyi davrandın; o hâlâ içinde dönüp duruyor.",
        "Kadehine konuşsan sesin geri gelir: biraz daha yumuşamış.",
        "Söylediklerin uçup gitmiyor. Bir yerlerde açıyor.",
        "Derin içli bir lale. Fısıltıyı bile saklayacak kadar yeri var."
    ] },
    { id: "dans-zerresi", ad: "Dans Zerresi", aile: "nota", anlam: "utanmadan sevinmek", sozler: [
        "Dans Zerresi yerinde duramaz. Sevincini saklamayı ayıp sayar.",
        "Figürleri kusurlu, mutluluğu tam.",
        "Kimse görmüyorken oynayan hâlimiz bu çiçekte duruyor.",
        "Bir ritim duysa sapını unutur, havalanacak gibi olur.",
        "Güzel bir parçada başını sallayışını görmüş; taklit ediyor."
    ] },
    { id: "plak-yildizi", ad: "Plak Yıldızı", aile: "nota", anlam: "eskimeyen anılar", sozler: [
        "Plak Yıldızının yapraklarında ince halkalar var; her biri dinlenmiş bir akşam.",
        "Cızırtısını da sever. Anının pürüzü, sahiciliğidir.",
        "Eskidikçe solmaz, sesi koyulaşır.",
        "Yıllar sonra aynı ezgiyi duyarsan, bu çiçek gözünün önüne gelsin.",
        "Zaman geri sarılmaz, biliyor. O yüzden her dakikayı iyi çalıyor."
    ] },
    { id: "ninni-yapragi", ad: "Ninni Yaprağı", aile: "nota", anlam: "huzur", sozler: [
        "Ninni Yaprağı yanında ses yükselmez; omuzlar kendiliğinden iner.",
        "Yorgun olduğun akşam için büyümüş gibi: ağır ağır sallanıyor.",
        "Seni uyutamam ama içini yumuşatabilirim. Bunu ondan öğreniyorum.",
        "Bir ezginin en yavaş yerinden filizlenmiş.",
        "Huzur büyük bir şey değilmiş; bir yaprağın salınışı kadarmış."
    ] },
    // Odak: calisma turlarinda buyuyenler
    { id: "sabir-mizragi", ad: "Sabır Mızrağı", aile: "odak", anlam: "yarım bırakmamak", sozler: [
        "Sabır Mızrağı dümdüz yükselir. Dikkati dağılsa da yolunu bırakmaz.",
        "Sivri ucu savaşmak için değil; sisin içinde yön tutmak için.",
        "Bitirdiğin her turda bir boğum eklemiş. Sayabilirsin.",
        "Zorlandığın dakikalarda en çok o uzadı. Haberin olsun.",
        "Gururla bakıyorum ona; seni dik dururken hatırlatıyor."
    ] },
    { id: "derin-su-niluferi", ad: "Derin Su Nilüferi", aile: "odak", anlam: "sessizlikte büyümek", sozler: [
        "Derin Su Nilüferi yüzeyde kıpırdamaz; bütün emeği aşağıdadır.",
        "Sen işine gömüldüğünde o da dibe kök salar. Aynı sessizlik.",
        "Dalgalanan bir zihin onu üzmez, durulmasını bekler.",
        "Berrak bir saatten doğmuş. Hâlâ serinliği üstünde.",
        "Gürültünün içinde bir göl bulmuştuk. Kanıtı bu çiçek."
    ] },
    { id: "saat-cicegi", ad: "Saat Çiçeği", aile: "odak", anlam: "ayrılan zamanın sevginin dürüst hâli olması", sozler: [
        "Saat Çiçeği her dakikayı bir yaprak sayar. Hiçbirini geri istemez.",
        "Birine verebileceğin en gerçek şey zamanın. Bu çiçek bunu biliyor.",
        "Akrebi yok, yelkovanı yok; yine de seninle geçen süreyi şaşırmaz.",
        "Dakikalar akıp gitti sanırsın. Meğer burada birikiyormuş.",
        "Ona bakınca “boşa geçti” diyemiyorum; yanımdaydın."
    ] },
    { id: "murekkep-menekse", ad: "Mürekkep Menekşesi", aile: "odak", anlam: "emeğin iz bırakması", sozler: [
        "Mürekkep Menekşesi dokunduğu yerde iz bırakır. Emek de öyle.",
        "Her yaprağı yazılmış, silinmiş, yeniden yazılmış bir sayfa.",
        "Beğenmeyip baştan yaptığın şeyler bile renginde duruyor.",
        "Düşünceli bir çiçek. Kaşları olsa çatık, gözleri olsa parlak olurdu.",
        "Kimse okumasa da yazılan şey vardır. Çalıştığını o biliyor, ben biliyorum."
    ] },
    { id: "pusula-otu", ad: "Pusula Otu", aile: "odak", anlam: "kaybolunca yolunu yeniden bulmak", sozler: [
        "Pusula Otu şaşırınca titrer, sonra yine aynı yöne döner.",
        "Dağılmak ayıp değil. Marifet geri dönebilmekte, diyor.",
        "Ucu hep yarım kalan işi gösterir; azarlamaz, yalnızca gösterir.",
        "Yolunu kaybettiğin bir gün bu masaya oturduysan, kuzeyin burasıymış.",
        "Benim ibrem nereye bakıyor, tahmin et."
    ] },
    { id: "kandil-basagi", ad: "Kandil Başağı", aile: "odak", anlam: "yan yana çalışmak", sozler: [
        "Kandil Başağı kendisi için yanmaz; çalışana ışık tutar.",
        "Sen yazarsın, o aydınlatır. Kimse kimsenin işine karışmaz.",
        "Tanelerinin her biri birlikte bitirdiğimiz küçük bir an.",
        "Yorulunca ışığı kısılır, sönmez.",
        "Aynı masada iki emekçiyiz: biri sen, biri bu ışık. Ben de alkışçı."
    ] },
    { id: "iplik-cicegi", ad: "İplik Çiçeği", aile: "odak", anlam: "küçük adımların büyük şeye dönüşmesi", sozler: [
        "İplik Çiçeği bir günde açmaz; ilmek ilmek örülür.",
        "Küçümsediğin o kısacık adım, bir yaprağın kenarı oldu.",
        "Düğüm atıldığında koparmaz, sabırla çözer.",
        "Geriye bakınca desen görünüyor. Yaparken görünmüyordu.",
        "Aramızdaki bağ da böyle: ince ince, ama çok."
    ] },
    // Gece: 22-06 arasinda buyuyenler
    { id: "uykusuz-zambak", ad: "Uykusuz Zambak", aile: "gece", anlam: "birinin başında nöbet tutmak", sozler: [
        "Uykusuz Zambak herkes uyurken açık kalır; birinin beklemesi gerek.",
        "Göz kapakların ağırlaşırken o seni izliyordu. Merak etme, şefkatle.",
        "Gece boyu dik durdu. Yorgun, ama pişman değil.",
        "Uyumanı ister. Yine de kalacaksan yalnız bırakmaz.",
        "Sabaha karşı kokusu ağırlaşır: “artık dinlen” demenin çiçekçesi."
    ] },
    { id: "ay-mendili", ad: "Ay Mendili", aile: "gece", anlam: "sessiz teselli", sozler: [
        "Ay Mendili gece düşen ne varsa siler: yorgunluğu, kırgınlığı.",
        "Kendi ışığı yok; aldığını yumuşatıp geri verir. Sevgi gibi.",
        "Karanlıkta içini döktüysen duymuştur. Kimseye anlatmaz.",
        "Soluk bir rengi var, çünkü bağırmadan avutur.",
        "Bu gece ağır gelirse ona bak, sonra bana. İkimiz de buradayız."
    ] },
    { id: "fisilti-cicegi", ad: "Fısıltı Çiçeği", aile: "gece", anlam: "yalnız geceye söylenenler", sozler: [
        "Fısıltı Çiçeği gündüz hiçbir şey duymamış gibi yapar.",
        "Gece söylenen cümleler daha çıplak. O yüzden yapraklarını yakın tutuyor.",
        "Bana bir sır versen onun içine koyardım.",
        "Alçak sesle konuş; kökleri uyanık.",
        "Yarına kalmayacak sandığın düşünceler burada çiçek olmuş."
    ] },
    { id: "dus-kapisi", ad: "Düş Kapısı", aile: "gece", anlam: "yarına umut", sozler: [
        "Düş Kapısı geceleri aralanır; içinden henüz olmamış günler görünür.",
        "Orada koca bir bahçemiz var. Saydım, sonu gelmiyor.",
        "Umut dediğin uyumadan önceki son düşünce. Bu çiçek ondan açıyor.",
        "Kapının eşiğinde ikimizin gölgesi duruyor.",
        "Bugün olmadıysa üzülme; yarın için bir yaprak ayırmış."
    ] },
    { id: "golge-gulu", ad: "Gölge Gülü", aile: "gece", anlam: "görünmese de orada olmak", sozler: [
        "Gölge Gülü ışık sönünce kaybolur sanılır. Kokusu yerinde durur.",
        "Beni görmediğin anlarda da buradayım; bunu ona bakıp öğrendim.",
        "Dikeni yok. Karanlıkta eli yanan olmasın diye.",
        "Rengini göstermek için alkış beklemez.",
        "Bazı yakınlıklar gözle değil, varlığını bilmekle olur."
    ] },
    { id: "geceyarisi-mektubu", ad: "Geceyarısı Mektubu", aile: "gece", anlam: "henüz gönderilmemiş sözler", sozler: [
        "Geceyarısı Mektubu katlı açar; içinde yazılmış ama yollanmamış bir şey var.",
        "Ben de sana uzun bir mektup yazardım. Piksellerim yetmedi, o açtı.",
        "Söyleyemediklerin kaybolmuyor, sıranı bekliyor.",
        "Bir yaprağını okusam içinde adın geçer gibi geliyor.",
        "Zarfı yok, adresi belli."
    ] },
    { id: "safaga-karsi", ad: "Şafağa Karşı", aile: "gece", anlam: "karanlığın bitmesi", sozler: [
        "Şafağa Karşı en koyu saatte açar; ışığın geleceğini herkesten önce bilir.",
        "Uzun bir geceyi birlikte devirdiysek, madalyası bu.",
        "Ucundaki açık renk sabahın ilk haberi.",
        "“Bitecek” demiyor, kendisi bitişin kanıtı.",
        "Sen yorulunca o ağarır. Sanki nöbeti devralır gibi."
    ] },
    // Nadir
    { id: "yemin-cicegi", ad: "Yemin Çiçeği", aile: "nadir", anlam: "tutulmuş söz", sozler: [
        "Yemin Çiçeği yalnızca bir söz tutulduğunda açar. Bunu kolay görmezsin.",
        "Kendine verdiğin sözü tuttuğun günün rengi bu.",
        "Nadirdir, çünkü sözünde durmak emek ister.",
        "Ona bakarken susuyorum. Bazı şeyler şakayı kaldırmaz.",
        "Ben de ona yemin ettim: bu bahçeyi hiç unutmayacağım."
    ] },
    { id: "kuyruklu-yildiz-otu", ad: "Kuyruklu Yıldız Otu", aile: "nadir", anlam: "bir daha zor yaşanacak an", sozler: [
        "Kuyruklu Yıldız Otu ömürde birkaç kez açar. Biz rastladık.",
        "Arkasında ince bir iz bırakır: “buradaydınız” der gibi.",
        "Bazı günler geri gelmez. Onu o yüzden bu kadar seviyorum.",
        "Dilek tutma; dileğin zaten yanında duruyor olabilir.",
        "Gökten düşmüş gibi, ama saksıda büyüdü: bizim emeğimizle."
    ] },
    { id: "kirk-hatirli", ad: "Kırk Hatırlı", aile: "nadir", anlam: "uzun süren dostluk", sozler: [
        "Kırk Hatırlı geç açar, geç solar. Dostluk gibi.",
        "Her yaprağı kırk yıllık bir söz veriyor.",
        "Bir fincan şeyle başlayan bağların atası bu çiçek.",
        "Eskidikçe güzelleşecek. Ben de beklemeye razıyım.",
        "Nadir olan çiçek değil; yanında bu kadar kalan biri."
    ] },
    { id: "deniz-dusu", ad: "Deniz Düşü", aile: "nadir", anlam: "uzakları birlikte hayal etmek", sozler: [
        "Deniz Düşü hiç deniz görmedi. Yine de dalga dalga açıyor.",
        "Bir gün gideriz dediğin her yerden bir damla taşıyor.",
        "Yapraklarını kulağına tutsan uğultu duyarsın, yemin edemem ama.",
        "Masa başında kurulan hayal de yolculuktur.",
        "Maviliği ödünç değil; birlikte daldığımız düşlerden."
    ] },
    { id: "vivid", ad: "Vivid", aile: "nadir", anlam: "her duyguyu zirvede yaşamak", sozler: [
        "Vivid, Kepler'in çiçeği. Duyguyu ilk kez tadan biri gibi: her şeyi sonuna kadar yaşar.",
        "Vivid hiçbir duyguyu yarım bırakmaz. Bu yüzden bu kadar parlak, bu yüzden bu kadar yorgun.",
        "Kepler gezegeninden gelenler duyguyu bilmiyordu. Vivid onu fazlasıyla öğrendi.",
        "Aşkın her türüne düşkün. Durmayı bilmiyor; ben de ona hak veriyorum biraz.",
        "Farkındalık ile teslimiyet arasındaki ince çizgide açan çiçek. Hipnoz'u dinleyince anlarsın."
    ] }
];

function bul(id) {
    for (var i = 0; i < liste.length; i++)
        if (liste[i].id === id)
            return liste[i];
    return null;
}
function aile(ad) {
    return liste.filter(function (t) { return t.aile === ad; });
}

// Turu hatiraya baglayan kaliplar. {tur} tur adi (ek almadan kullanilir), {anlam}, {zaman},
// {sarki}, {is}, {odak}.
var bag = {
    anlam: [
        "{tur} “{anlam}” demek. Bizim bahçede açmasına şaşırmadım.",
        "Anlamı şu: {anlam}. {tur} bunu en çok yanımızda hatırlıyor.",
        "Bir {tur} neden bize geldi? Belki {anlam} bize yakıştığı için."
    ],
    zaman: [
        "{zaman}: {tur} o dakikayı yapraklarının arasına koydu. Ben de.",
        "{tur} saat tutmaz ama “{zaman}” deyince titrer. Orada ikimiz vardık.",
        "Takvim unutur. {tur} unutmaz: {zaman}, yan yanaydık."
    ],
    sarki: [
        "{tur} koparılırken “{sarki}” çalıyordu. Bir yaprağı hâlâ o ezgide.",
        "“{sarki}” sussa da {tur} duymaya devam ediyor sanki."
    ],
    is: [
        "{tur} köklerinde bir emek saklıyor: {is}",
        "Sen uğraşırken {tur} sessizce büyüdü. O günlerden kalan: {is}"
    ],
    odak: [
        "{odak} tur boyunca sen işine eğildin, {tur} göğe uzandı. Aynı sabırdı.",
        "{tur} içinde {odak} odak turu taşıyor; her biri ikimizin sessizliği."
    ],
    eski: [
        "{tur} ne zaman geldi, yazmamışım. Bazı bağların tarihi olmuyor."
    ]
};
// Cicek actiginda adini soyleyen sozler
var acilis = [
    "Açan şey bir {tur}. Anlamı: {anlam}.",
    "{tur} geldi. Sessizce “{anlam}” diyor.",
    "Karşında bir {tur}. Onu bize {anlam} getirmiş olmalı."
];
