import Foundation

struct HastalikBilgi {
    let baslik: String
    let belirtiler: String
    let mucadele: String
}

enum Rehber {
    static let uyari = "Bu bilgiler genel rehberdir. İlaç seçimi ve dozu için mutlaka ziraat mühendisine veya il/ilçe tarım müdürlüğüne danışın; etikete uyun."

    static let bilgi: [String: HastalikBilgi] = [
        "Tomato Early blight leaf": HastalikBilgi(
            baslik: "Domates — Erken Yanıklık (Alternaria)",
            belirtiler: "Alt yapraklarda iç içe halkalı, hedef tahtası görünümlü kahverengi lekeler. Lekelerin çevresi sararır, yapraklar alttan yukarı doğru kurur.",
            mucadele: "Hastalıklı yaprakları koparıp tarladan uzaklaştırın, yakın. Sulamayı yaprakları ıslatmadan dipten yapın. Sık dikimden kaçının, havalanmayı artırın. Münavebe (ekim nöbeti) uygulayın; iki yıl aynı yere domates-patates ekmeyin. Belirti başlangıcında mantar ilaçlarıyla (koruyucu fungisit) ilaçlama yapın."),
        "Tomato leaf late blight": HastalikBilgi(
            baslik: "Domates — Mildiyö (Geç Yanıklık)",
            belirtiler: "Yapraklarda önce su emmiş gibi koyu yeşil, sonra kahverengileşen büyük lekeler; nemli havada yaprak altında beyaz kül gibi örtü. Serin ve nemli havada çok hızlı yayılır, bitkiyi birkaç günde çökertebilir.",
            mucadele: "İlk belirtide hastalıklı bitkileri derhal uzaklaştırın. Yağmurlu-nemli dönem öncesi koruyucu ilaçlama kritik; belirti sonrası sistemik mildiyö ilaçları gerekir. Damla sulama kullanın, yaprakları ıslatmayın. Dayanıklı çeşit tercih edin. Hasat artıklarını tarlada bırakmayın."),
        "Tomato Septoria leaf spot": HastalikBilgi(
            baslik: "Domates — Septoria Yaprak Lekesi",
            belirtiler: "Alt yapraklarda çok sayıda küçük (2-5 mm), ortası gri-beyaz, kenarı koyu kahverengi yuvarlak leke; lekelerin ortasında siyah noktacıklar.",
            mucadele: "Hastalıklı alt yaprakları temizleyin. Yağmurlama sulamadan kaçının. Münavebe yapın, hasat sonrası bitki artıklarını imha edin. Yayılma başlıyorsa koruyucu fungisit uygulayın. Yabancı otları temiz tutun (hastalık barındırır)."),
        "Tomato leaf bacterial spot": HastalikBilgi(
            baslik: "Domates — Bakteriyel Leke",
            belirtiler: "Yaprakta küçük, yağlımsı, koyu kahve-siyah köşeli lekeler; çevresi sarı hale. Meyvede kabuklu uyuz benzeri lekeler yapabilir.",
            mucadele: "Temiz (sertifikalı) tohum ve fide kullanın — hastalık tohumla taşınır. Bitkiler ıslakken tarlada çalışmayın, bakteri elle yayılır. Bakırlı ilaçlar yayılmayı yavaşlatır; kesin tedavisi yoktur, koruma esastır. Ağır bulaşık bitkileri sökün. Münavebe uygulayın."),
        "Tomato leaf mosaic virus": HastalikBilgi(
            baslik: "Domates — Mozaik Virüsü",
            belirtiler: "Yapraklarda açık-koyu yeşil dalgalı mozaik deseni, kıvrılma, daralma ve eğrelti otu görünümü; bitkide gelişme geriliği.",
            mucadele: "Virüsün ilacı yoktur; hastalıklı bitkiyi sökülüp imha etmek tek yoldur. Bitkilere dokunmadan önce eller sabunla yıkanmalı (tütün kullanan işçiler özellikle dikkat — virüs tütünle taşınır). Aletleri dezenfekte edin. Dayanıklı çeşit kullanın. Yaprak bitleriyle mücadele edin."),
        "Tomato leaf yellow virus": HastalikBilgi(
            baslik: "Domates — Sarı Yaprak Kıvırcıklık Virüsü (TYLCV)",
            belirtiler: "Yapraklar küçülür, kenarları içe kıvrılır ve sararır; bitki bodur kalır, çiçek silkmesi olur. Beyaz sinekle taşınır.",
            mucadele: "Virüsün tedavisi yoktur; mücadele beyaz sineğe karşıdır. Sarı yapışkan tuzaklar asın, sera girişlerine tül çekin. Bulaşık bitkileri sökün, poşetleyerek uzaklaştırın. Dayanıklı (TY) çeşitleri tercih edin. Fide döneminde koruma en kritik dönemdir."),
        "Tomato mold leaf": HastalikBilgi(
            baslik: "Domates — Yaprak Küfü (Cladosporium)",
            belirtiler: "Yaprak üstünde sarı lekeler, tam altlarında yaprak altında kadifemsi zeytin yeşili-kahverengi küf tabakası. Çoğunlukla serada, yüksek nemde görülür.",
            mucadele: "Serayı mutlaka havalandırın, nemi %85'in altına düşürün. Sık dikimden kaçının, alt yaprakları alın. Hastalıklı yaprakları toplayıp imha edin. Dayanıklı çeşitler mevcuttur. Gerekirse uygun fungisitle ilaçlayın."),
        "Tomato leaf": HastalikBilgi(
            baslik: "Domates — Sağlıklı Yaprak",
            belirtiler: "Belirgin hastalık işareti görülmedi.",
            mucadele: "Düzenli gözlem yapın; alt yaprakları haftada bir kontrol edin. Dengeli gübreleme ve dipten sulama hastalık riskini düşürür."),
        "Potato leaf late blight": HastalikBilgi(
            baslik: "Patates — Mildiyö (Geç Yanıklık)",
            belirtiler: "Yaprak uçlarından başlayan, su emmiş görünümlü, hızla büyüyen kahve-siyah lekeler; nemli havada yaprak altında beyaz örtü. Yumruda kahverengi çürüklük yapar. Tarihte kıtlığa yol açmış, en yıkıcı patates hastalığıdır.",
            mucadele: "Sertifikalı tohumluk kullanın. Nemli-serin dönemde koruyucu ilaçlamayı aksatmayın (bölgenizin mildiyö uyarı sistemini takip edin). Hastalıklı ocakları derhal sökün. Boğaz doldurmayı iyi yapın (yumruyu spordan korur). Hasat öncesi üst aksamı öldürüp yumruyu kuru havada hasat edin."),
        "Potato leaf": HastalikBilgi(
            baslik: "Patates — Sağlıklı Yaprak",
            belirtiler: "Belirgin hastalık işareti görülmedi.",
            mucadele: "Nemli dönemlerde mildiyö riskine karşı haftalık kontrol yapın; sertifikalı tohumluk ve münavebe temel korumadır."),
        "grape leaf black rot": HastalikBilgi(
            baslik: "Üzüm — Siyah Çürüklük",
            belirtiler: "Yaprakta kenarı koyu, ortası açık kahverengi yuvarlak lekeler; leke içinde siyah noktacıklar. Tanelerde önce açık leke, sonra tanenin buruşup mumyalaşması (siyah, kuru tane).",
            mucadele: "Mumyalaşmış taneleri ve hastalıklı sürgünleri kışın budayıp bağdan uzaklaştırın — ana bulaşma kaynağı bunlardır. Sürgünler 10-15 cm iken başlayıp çiçek sonrasına kadar koruyucu ilaçlama yapın. Havalanmayı artıracak şekilde budayın. Yere dökülen taneleri toplayın."),
        "grape leaf": HastalikBilgi(
            baslik: "Üzüm — Sağlıklı Yaprak",
            belirtiler: "Belirgin hastalık işareti görülmedi.",
            mucadele: "Külleme ve mildiyö bölgenize göre en yaygın risklerdir; çiçek öncesi-sonrası koruyucu programı ihmal etmeyin."),
        "Apple Scab Leaf": HastalikBilgi(
            baslik: "Elma — Karaleke",
            belirtiler: "Yapraklarda önce zeytin yeşili, sonra kadifemsi siyahlaşan lekeler; meyvede siyah, mantarlaşmış kabuklu lekeler ve şekil bozukluğu.",
            mucadele: "Sonbaharda dökülen yaprakları toplayıp imha edin (mantar orada kışlar). İlkbaharda yeşil uç döneminden itibaren koruyucu ilaçlama programı uygulayın; yağışlı yıllarda aralıkları sıklaştırın. Taç içini açacak budama ile havalanma sağlayın. Dayanıklı çeşitler mevcuttur."),
        "Apple rust leaf": HastalikBilgi(
            baslik: "Elma — Pas Hastalığı",
            belirtiler: "Yaprak üstünde parlak turuncu-sarı yuvarlak lekeler; ileri dönemde yaprak altında tüpsü çıkıntılar. Hastalık ardıç ağaçları üzerinden gelir.",
            mucadele: "Bahçe çevresindeki ardıç ağaçlarını mümkünse kaldırın veya onlardaki turuncu jelatinimsi urları kışın kesin. İlkbaharda pembe tomurcuk döneminden itibaren koruyucu fungisit uygulayın. Dayanıklı elma çeşitlerini tercih edin."),
        "Apple leaf": HastalikBilgi(
            baslik: "Elma — Sağlıklı Yaprak",
            belirtiler: "Belirgin hastalık işareti görülmedi.",
            mucadele: "Karaleke bölgenizde yaygınsa koruyucu programa devam edin; dökülen yaprak temizliği en ucuz korumadır."),
        "Bell_pepper leaf spot": HastalikBilgi(
            baslik: "Biber — Bakteriyel Yaprak Lekesi",
            belirtiler: "Yapraklarda küçük, yağlımsı, sonradan kahverengileşen köşeli lekeler; şiddetli bulaşmada yaprak dökümü. Meyvede kabarcıklı uyuz benzeri lekeler.",
            mucadele: "Temiz tohum ve fide kullanın. Yağmurlama sulamadan kaçının; bitkiler ıslakken tarlaya girmeyin. Bakırlı ilaçlar koruyucudur, hastalık yerleştikten sonra etki sınırlıdır. Ağır bulaşık bitkileri sökün, münavebe uygulayın."),
        "Bell_pepper leaf": HastalikBilgi(
            baslik: "Biber — Sağlıklı Yaprak",
            belirtiler: "Belirgin hastalık işareti görülmedi.",
            mucadele: "Düzenli kontrol ve dipten sulama ile koruyun; fide dönemi hijyeni en önemli adımdır."),
        "Corn leaf blight": HastalikBilgi(
            baslik: "Mısır — Yaprak Yanıklığı",
            belirtiler: "Yapraklarda uzun (2-15 cm), iğ/puro biçimli, gri-kahverengi kuru lekeler. Alt yapraklardan başlar, yukarı yayılır; şiddetli olursa tane dolumunu düşürür.",
            mucadele: "Dayanıklı hibrit çeşit seçimi en etkili yoldur. Münavebe yapın; mısır artıklarını toprağa gömün veya kaldırın (mantar artıkta kışlar). Yoğun hastalık geçmişi olan tarlalarda tepe püskülü öncesi fungisit uygulanabilir."),
        "Corn rust leaf": HastalikBilgi(
            baslik: "Mısır — Pas",
            belirtiler: "Yaprağın iki yüzünde de toz halinde kahve-turuncu küçük kabarcıklar (püstüller); elle silinince pas rengi bulaşır.",
            mucadele: "Dayanıklı hibritler kullanın. Erken ekim genelde hastalıktan kaçmayı sağlar. Şiddetli yıllarda ve hassas çeşitlerde püskül öncesi fungisit uygulaması ekonomik olabilir."),
        "Corn Gray leaf spot": HastalikBilgi(
            baslik: "Mısır — Gri Yaprak Lekesi",
            belirtiler: "Damarlar arasında sınırlı, dikdörtgen görünümlü, gri-kahverengi uzun lekeler. Nemli ve sıcak havada hızla ilerler.",
            mucadele: "Dayanıklı hibrit + münavebe + artık yönetimi üçlüsü esastır. Anıza doğrudan ekimde risk artar; bulaşık tarlada derin sürüm düşünün. Gerekirse fungisit programı uygulayın."),
        "Squash Powdery mildew leaf": HastalikBilgi(
            baslik: "Kabak — Külleme",
            belirtiler: "Yaprak üstünde un serpilmiş gibi beyaz pudramsı lekeler; zamanla tüm yaprağı kaplar, yaprak sararıp kurur.",
            mucadele: "İlk beyaz lekeleri görür görmez müdahale edin; kükürt bu hastalıkta en eski ve etkili ilaçtır (sıcak saatlerde yakma yapabilir, akşam uygulayın). Dayanıklı çeşit seçin. Sık dikimden kaçının. Hastalıklı yaprakları koparıp uzaklaştırın."),
        "Cherry leaf": HastalikBilgi(
            baslik: "Kiraz — Sağlıklı Yaprak",
            belirtiler: "Belirgin hastalık işareti görülmedi.",
            mucadele: "Yaprak delen (çil) ve monilya bölgenizde yaygınsa çiçek döneminde koruyucu program uygulayın."),
        "Peach leaf": HastalikBilgi(
            baslik: "Şeftali — Sağlıklı Yaprak",
            belirtiler: "Belirgin hastalık işareti görülmedi.",
            mucadele: "Yaprak kıvırcıklığına karşı tomurcuklar patlamadan (kış sonu) yapılan tek koruyucu ilaçlama sezonu kurtarır — zamanı kaçırmayın."),
        "Strawberry leaf": HastalikBilgi(
            baslik: "Çilek — Sağlıklı Yaprak",
            belirtiler: "Belirgin hastalık işareti görülmedi.",
            mucadele: "Kurumuş-yaşlı yaprakları temizleyin; damla sulama ve malç kullanımı yaprak hastalıklarını azaltır."),
        "Raspberry leaf": HastalikBilgi(
            baslik: "Ahududu — Sağlıklı Yaprak",
            belirtiler: "Belirgin hastalık işareti görülmedi.",
            mucadele: "Meyve veren sürgünleri hasat sonrası dipten kesip uzaklaştırmak hastalık baskısını azaltır."),
        "Soyabean leaf": HastalikBilgi(
            baslik: "Soya — Sağlıklı Yaprak",
            belirtiler: "Belirgin hastalık işareti görülmedi.",
            mucadele: "Münavebe ve sertifikalı tohum temel korumadır."),
        "Blueberry leaf": HastalikBilgi(
            baslik: "Yaban Mersini — Sağlıklı Yaprak",
            belirtiler: "Belirgin hastalık işareti görülmedi.",
            mucadele: "Asitli toprak dengesi bozulduğunda görülen sararma hastalıkla karışabilir; önce toprak pH kontrolü yapın."),

        // ---- PlantWild sınıfları ----
        "apple scab": HastalikBilgi(
            baslik: "Elma — Karaleke",
            belirtiler: "Yapraklarda önce zeytin yeşili, sonra kadifemsi siyahlaşan lekeler; meyvede siyah, mantarlaşmış kabuklu lekeler ve şekil bozukluğu.",
            mucadele: "Sonbaharda dökülen yaprakları toplayıp imha edin (mantar orada kışlar). İlkbaharda yeşil uç döneminden itibaren koruyucu ilaçlama uygulayın; yağışlı yıllarda aralıkları sıklaştırın. Taç içini açacak budama ile havalanma sağlayın."),
        "apple rust": HastalikBilgi(
            baslik: "Elma — Pas Hastalığı",
            belirtiler: "Yaprak üstünde parlak turuncu-sarı yuvarlak lekeler; ileri dönemde yaprak altında tüpsü çıkıntılar. Hastalık ardıç ağaçları üzerinden gelir.",
            mucadele: "Çevredeki ardıçlardaki turuncu urları kışın kesin. Pembe tomurcuk döneminden itibaren koruyucu fungisit uygulayın. Dayanıklı çeşitleri tercih edin."),
        "apple black rot": HastalikBilgi(
            baslik: "Elma — Siyah Çürüklük",
            belirtiler: "Yaprakta kurbağa gözü görünümlü, ortası açık kahve, kenarı mor-kahve yuvarlak lekeler; meyvede çiçek burnundan başlayıp halkalar hâlinde büyüyen siyah çürüklük, dallarda kanser yaraları.",
            mucadele: "Mumyalaşmış meyveleri ve kanserli dalları budayıp bahçeden uzaklaştırın — ana bulaşma kaynağıdır. Budama yaralarını koruyun. Karaleke programındaki fungisitler genelde bu hastalığı da baskılar. Ağacı stresten (kuraklık, don yarası) koruyun."),
        "apple mosaic virus": HastalikBilgi(
            baslik: "Elma — Mozaik Virüsü",
            belirtiler: "Yapraklarda krem-sarı düzensiz lekeler ve mozaik desen; şiddetli bulaşmada lekeler kahverengileşip yaprak dökülür, verim düşer.",
            mucadele: "Virüsün ilacı yoktur; bulaşma aşı ve çoğaltma materyaliyle olur. Sertifikalı, virüssüz fidan kullanın. Hastalıklı ağaçtan aşı kalemi almayın; şiddetli bulaşık genç ağaçları sökmek en sağlıklısıdır."),
        "bell pepper bacterial spot": HastalikBilgi(
            baslik: "Biber — Bakteriyel Yaprak Lekesi",
            belirtiler: "Yapraklarda küçük, yağlımsı, sonradan kahverengileşen köşeli lekeler; şiddetli bulaşmada yaprak dökümü, meyvede kabarcıklı uyuz benzeri lekeler.",
            mucadele: "Temiz tohum ve fide kullanın. Yağmurlama sulamadan kaçının; bitkiler ıslakken tarlaya girmeyin. Bakırlı ilaçlar koruyucudur. Ağır bulaşık bitkileri sökün, münavebe uygulayın."),
        "bell pepper blossom end rot": HastalikBilgi(
            baslik: "Biber — Çiçek Burnu Çürüklüğü",
            belirtiler: "Meyvenin uç kısmında önce su emmiş, sonra çöküp kararan deri gibi leke. Hastalık değil, kalsiyum eksikliği ve düzensiz sulamanın fizyolojik sonucudur.",
            mucadele: "Sulamayı düzenli ve dengeli yapın — asıl sebep dalgalı su rejimidir. Toprak analizi yaptırıp gerekiyorsa kireçleme/kalsiyumlu gübreleme yapın. Aşırı azottan kaçının. Malç toprak nemini dengeler."),
        "bell pepper frogeye leaf spot": HastalikBilgi(
            baslik: "Biber — Kurbağa Gözü Yaprak Lekesi",
            belirtiler: "Yapraklarda ortası açık gri-beyaz, kenarı koyu kahve yuvarlak lekeler (kurbağa gözü görünümü); lekeler birleşince yaprak sararıp dökülür.",
            mucadele: "Hastalıklı yaprakları toplayın, hasat artıklarını imha edin. Münavebe uygulayın. Yaprakları ıslatmadan sulayın. Yayılma varsa uygun fungisitle koruyucu ilaçlama yapın."),
        "bell pepper powdery mildew": HastalikBilgi(
            baslik: "Biber — Külleme",
            belirtiler: "Yaprak altında beyaz-gri pudramsı örtü, üst yüzde sarı lekeler; yapraklar kenardan içe kıvrılır ve erken dökülür.",
            mucadele: "İlk belirtide kükürt veya uygun fungisitle ilaçlayın (kükürdü sıcak saatlerde uygulamayın). Serada nemi düşürüp havalandırın. Sık dikimden kaçının, hastalıklı yaprakları uzaklaştırın."),
        "cherry leaf spot": HastalikBilgi(
            baslik: "Kiraz — Yaprak Lekesi",
            belirtiler: "Yapraklarda küçük mor-kahve lekeler; lekeler birleşince yaprak sararır ve erken dökülür. Şiddetli yıllarda ağaç yazın çıplak kalabilir.",
            mucadele: "Dökülen yaprakları sonbaharda toplayıp imha edin (mantar orada kışlar). Çiçek taç yaprakları dökülünce başlayıp hasat sonrasına kadar koruyucu ilaçlama yapın. Havalandıran budama uygulayın."),
        "cherry powdery mildew": HastalikBilgi(
            baslik: "Kiraz — Külleme",
            belirtiler: "Genç yapraklarda ve sürgün uçlarında beyaz pudramsı örtü; yapraklar kıvrılıp bükülür, meyvede de beyaz örtü görülebilir.",
            mucadele: "Sürgün gelişme döneminde kükürt veya uygun fungisit uygulayın. Kuvvetli boğaz sürgünlerini temizleyin (hastalık genç dokuyu sever). Aşırı azotlu gübrelemeden kaçının."),
        "citrus canker": HastalikBilgi(
            baslik: "Turunçgil — Kanser (Uyuz)",
            belirtiler: "Yaprak, sürgün ve meyvede kabarık, mantarlaşmış, çevresi sarı haleli uyuz benzeri lekeler; şiddetli bulaşmada yaprak ve meyve dökümü.",
            mucadele: "İhbara tabi karantina hastalığıdır — şüphede il/ilçe tarım müdürlüğüne bildirin. Bulaşık sürgünleri budayıp yakın, aletleri dezenfekte edin. Bakırlı koruyucu ilaçlamalar yayılmayı yavaşlatır. Rüzgar kıran tesis edin, temiz fidan kullanın."),
        "citrus greening disease": HastalikBilgi(
            baslik: "Turunçgil — Yeşillenme Hastalığı (HLB)",
            belirtiler: "Damar aralarında asimetrik sarı beneklenme (besin eksikliğine benzer ama simetrik değildir), küçük dik yapraklar, yamuk ve yarısı yeşil kalan acı meyveler, dal kurumaları.",
            mucadele: "Dünyanın en yıkıcı turunçgil hastalığıdır, tedavisi yoktur; ihbara tabidir — kesin şüphede derhal tarım müdürlüğüne bildirin. Taşıyıcı psillid böceğiyle mücadele ve bulaşık ağacın sökümü tek yayılma önlemidir. Sertifikalı fidan kullanın."),
        "corn gray leaf spot": HastalikBilgi(
            baslik: "Mısır — Gri Yaprak Lekesi",
            belirtiler: "Damarlar arasında sınırlı, dikdörtgen görünümlü, gri-kahverengi uzun lekeler. Nemli ve sıcak havada hızla ilerler.",
            mucadele: "Dayanıklı hibrit + münavebe + artık yönetimi üçlüsü esastır. Anıza doğrudan ekimde risk artar. Gerekirse fungisit programı uygulayın."),
        "corn northern leaf blight": HastalikBilgi(
            baslik: "Mısır — Yaprak Yanıklığı",
            belirtiler: "Yapraklarda uzun (2-15 cm), iğ/puro biçimli, gri-kahverengi kuru lekeler. Alt yapraklardan başlar, yukarı yayılır; tane dolumunu düşürebilir.",
            mucadele: "Dayanıklı hibrit çeşit seçimi en etkili yoldur. Münavebe yapın; mısır artıklarını gömün veya kaldırın. Yoğun geçmişi olan tarlada püskül öncesi fungisit uygulanabilir."),
        "corn rust": HastalikBilgi(
            baslik: "Mısır — Pas",
            belirtiler: "Yaprağın iki yüzünde toz hâlinde kahve-turuncu küçük kabarcıklar; elle silinince pas rengi bulaşır.",
            mucadele: "Dayanıklı hibritler kullanın. Erken ekim genelde hastalıktan kaçmayı sağlar. Şiddetli yıllarda püskül öncesi fungisit ekonomik olabilir."),
        "corn smut": HastalikBilgi(
            baslik: "Mısır — Rastık",
            belirtiler: "Koçan, püskül ve sap boğumlarında önce gümüşi zarlı, sonra patlayıp siyah toz saçan iri urlar.",
            mucadele: "Urları zarları patlamadan kesip imha edin (tarlaya gömmeyin). Münavebe uygulayın, dengesiz azottan ve mekanik yaralamadan kaçının. Dayanıklı hibrit seçin; ilaçlı etkin mücadelesi yoktur, temizlik esastır."),
        "cucumber angular leaf spot": HastalikBilgi(
            baslik: "Salatalık — Köşeli Yaprak Lekesi",
            belirtiler: "Damarlarla sınırlı köşeli, önce yağlımsı sonra kuruyup dökülen ve yaprağı delikli bırakan lekeler; nemli sabahlarda leke altında süt gibi bakteri damlası.",
            mucadele: "Temiz tohum kullanın, münavebe yapın. Yağmurlama sulamadan kaçının, bitki ıslakken çalışmayın. Bakırlı ilaçlar yayılmayı yavaşlatır. Hasat artıklarını imha edin."),
        "cucumber bacterial wilt": HastalikBilgi(
            baslik: "Salatalık — Bakteriyel Solgunluk",
            belirtiler: "Önce tek tek yapraklar, sonra kollar ve tüm bitki geri dönüşsüz solar. Kesilen sapın iki ucu ayrılınca sakız gibi uzayan bakteri ipliği görülür.",
            mucadele: "Bakteri, kabuk böcekleriyle (cucumber beetle) taşınır; mücadele böceğe karşıdır. Solan bitkiyi derhal söküp uzaklaştırın — tedavisi yoktur. Fide dönemini tül/örtü altında koruyun."),
        "cucumber powdery mildew": HastalikBilgi(
            baslik: "Salatalık — Külleme",
            belirtiler: "Yaprak üstünde un serpilmiş gibi beyaz pudramsı lekeler; zamanla tüm yaprağı kaplar, yaprak sararıp kurur, meyve güneş yanığına açık kalır.",
            mucadele: "İlk lekede kükürt veya uygun fungisitle başlayın (akşam saatlerinde uygulayın). Dayanıklı çeşit seçin, sık dikimden kaçının, serayı havalandırın."),
        "grape black rot": HastalikBilgi(
            baslik: "Üzüm — Siyah Çürüklük",
            belirtiler: "Yaprakta kenarı koyu, ortası açık kahverengi yuvarlak lekeler, içinde siyah noktacıklar. Tanelerde önce açık leke, sonra buruşup mumyalaşma.",
            mucadele: "Mumyalaşmış taneleri ve hastalıklı sürgünleri kışın budayıp bağdan uzaklaştırın. Sürgünler 10-15 cm iken başlayıp çiçek sonrasına kadar koruyucu ilaçlama yapın. Havalanmayı artıracak şekilde budayın."),
        "grape downy mildew": HastalikBilgi(
            baslik: "Üzüm — Mildiyö",
            belirtiler: "Yaprak üstünde yağ lekesi görünümlü sarımsı saydam lekeler, tam altlarında beyaz un gibi örtü; şiddetli bulaşmada yaprak dökümü ve tanelerde büzüşme.",
            mucadele: "Sürgünler 25-30 cm olunca ve her yağmurdan sonra koruyucu ilaçlama (bordo bulamacı geleneksel çözümdür) yapın. Dip sürgünlerini alın, askı-terbiye ile havalandırın. Yaprak ıslaklığını artıran akşam sulamasından kaçının."),
        "grape leaf spot": HastalikBilgi(
            baslik: "Üzüm — Yaprak Lekesi",
            belirtiler: "Yapraklarda dağınık, koyu kenarlı kahverengi lekeler; lekeler birleşince yaprak kurur ve erken dökülür.",
            mucadele: "Hastalıklı yaprakları ve hasat artıklarını temizleyin. Bağın diğer mantar hastalıklarına (mildiyö/külleme) uygulanan koruyucu program genelde bunu da baskılar. Havalandıran budama yapın."),
        "grapevine leafroll disease": HastalikBilgi(
            baslik: "Üzüm — Kıvırcık Yaprak Virüsü",
            belirtiler: "Sonbahara doğru yaprak kenarları aşağı kıvrılır; kırmızı çeşitlerde damar arası kızarır, beyaz çeşitlerde sararır, damarlar yeşil kalır. Olgunlaşma gecikir, şeker düşer.",
            mucadele: "Virüsün tedavisi yoktur; unlubit ile ve bulaşık aşı materyaliyle taşınır. Sertifikalı virüssüz fidan kullanın, unlubitle mücadele edin. Şiddetli bulaşık omcaları söküp yenileyin."),
        "peach anthracnose": HastalikBilgi(
            baslik: "Şeftali — Antraknoz",
            belirtiler: "Meyvede yuvarlak, çökük, ortası koyulaşan çürük lekeler; nemli havada leke üzerinde somon-turuncu spor yastıkları. Dal ve sürgünlerde de yaralar yapabilir.",
            mucadele: "Mumyalaşmış meyveleri ve kurumuş dalları budayıp imha edin. Meyve olgunlaşma dönemindeki koruyucu ilaçlamalar önemlidir. Hasatta yaralamadan kaçının, meyveleri serin tutun."),
        "peach brown rot": HastalikBilgi(
            baslik: "Şeftali — Monilya (Kahverengi Çürüklük)",
            belirtiler: "Çiçeklerde ani yanma-kararma ve dalda zamklanma; olgunlaşan meyvede hızla büyüyen kahverengi çürük ve üzerinde gri-bej spor halkaları; meyve mumyalaşıp dalda asılı kalır.",
            mucadele: "Mumya meyveleri kışın ağaçtan ve yerden mutlaka toplayıp imha edin. Çiçek döneminde (pembe tomurcuk + taç yaprak dökümü) koruyucu ilaçlama esastır; hasat öncesi dönemde de koruma gerekir. Yaralı meyve bulaşmayı hızlandırır — dolu sonrası ilaçlamayı atlamayın."),
        "peach leaf curl": HastalikBilgi(
            baslik: "Şeftali — Yaprak Kıvırcıklığı",
            belirtiler: "İlkbaharda yapraklar kalınlaşır, kabarır, kırmızı-mor renkte kıvrılıp bükülür; sonra beyaz tozlanıp dökülür. Ağaç zayıflar, verim düşer.",
            mucadele: "Tek etkili yol koruyucudur: tomurcuklar patlamadan (kış sonu) yapılan tek bakırlı ilaçlama sezonu kurtarır — zamanı kaçırmayın. Belirti çıktıktan sonra ilaç işe yaramaz. Dökülen yaprakları toplayın, ağacı güçlü tutun."),
        "peach rust": HastalikBilgi(
            baslik: "Şeftali — Pas",
            belirtiler: "Yaprak üstünde sarı köşeli lekeler, altında toz hâlinde kahve-turuncu spor yatakları; erken yaprak dökümüne yol açar.",
            mucadele: "Dökülen yaprakları temizleyin. Hasat sonrası ve erken sonbahar koruyucu ilaçlamaları yaprak dökümünü önler. Ağacı kuvvetli tutacak dengeli besleme yapın."),
        "peach scab": HastalikBilgi(
            baslik: "Şeftali — Karaleke",
            belirtiler: "Meyvenin sap tarafında küçük, yuvarlak, zeytin yeşili-siyah lekeler; lekeler birleşince kabuk çatlar. Sürgünlerde de belirsiz kahve lekeler yapar.",
            mucadele: "Taç yaprak dökümünden itibaren 4-6 hafta koruyucu ilaçlama yapın (mantar meyveyi erken dönemde bulaştırır). Havalandıran budama uygulayın, bulaşık sürgünleri kışın alın."),
        "potato early blight": HastalikBilgi(
            baslik: "Patates — Erken Yanıklık",
            belirtiler: "Alt yapraklarda iç içe halkalı, hedef tahtası görünümlü kahverengi lekeler; çevresi sararır, yapraklar alttan yukarı kurur.",
            mucadele: "Münavebe uygulayın, hastalıklı artıkları kaldırın. Bitkiyi stressiz tutun (dengeli gübre, düzenli sulama). Belirti başlangıcında koruyucu fungisit uygulayın."),
        "potato late blight": HastalikBilgi(
            baslik: "Patates — Mildiyö (Geç Yanıklık)",
            belirtiler: "Yaprak uçlarından başlayan, su emmiş görünümlü, hızla büyüyen kahve-siyah lekeler; nemli havada yaprak altında beyaz örtü. Yumruda kahverengi çürüklük.",
            mucadele: "Sertifikalı tohumluk kullanın. Nemli-serin dönemde koruyucu ilaçlamayı aksatmayın. Hastalıklı ocakları derhal sökün. Boğaz doldurmayı iyi yapın, yumruyu kuru havada hasat edin."),
        "squash powdery mildew": HastalikBilgi(
            baslik: "Kabak — Külleme",
            belirtiler: "Yaprak üstünde un serpilmiş gibi beyaz pudramsı lekeler; zamanla tüm yaprağı kaplar, yaprak sararıp kurur.",
            mucadele: "İlk beyaz lekede kükürtle müdahale edin (akşam uygulayın). Dayanıklı çeşit seçin, sık dikimden kaçının, hastalıklı yaprakları uzaklaştırın."),
        "strawberry anthracnose": HastalikBilgi(
            baslik: "Çilek — Antraknoz",
            belirtiler: "Meyvede yuvarlak, çökük, koyu kahve-siyah sert lekeler; nemli havada somon rengi spor kitlesi. Kol ve yaprak saplarında koyu çökük yaralar, taç çürüklüğünde ani solgunluk.",
            mucadele: "Temiz fide kullanın — hastalık çoğunlukla fideyle gelir. Malç ile meyvenin toprağa değmesini önleyin, yağmurlama yerine damla sulama kullanın. Bulaşık meyveleri toplayıp uzaklaştırın; çiçeklenmeden itibaren koruyucu ilaçlama gerekebilir."),
        "strawberry leaf scorch": HastalikBilgi(
            baslik: "Çilek — Yaprak Yanıklığı",
            belirtiler: "Yapraklarda çok sayıda küçük mor-kırmızı leke; lekeler büyüyüp birleşince yaprak kenardan kavrulmuş gibi kurur, sap ve kollarda da lekeler görülür.",
            mucadele: "Hasat sonrası yaşlı yaprakları temizleyin (biçme/temizlik hastalık baskısını ciddi düşürür). Damla sulama kullanın, sık dikimden kaçının. Dayanıklı çeşit seçin; gerekirse uygun fungisit uygulayın."),
        "tomato bacterial leaf spot": HastalikBilgi(
            baslik: "Domates — Bakteriyel Leke",
            belirtiler: "Yaprakta küçük, yağlımsı, koyu kahve-siyah köşeli lekeler; çevresi sarı hale. Meyvede kabuklu uyuz benzeri lekeler.",
            mucadele: "Temiz tohum ve fide kullanın. Bitkiler ıslakken çalışmayın. Bakırlı ilaçlar yayılmayı yavaşlatır; kesin tedavisi yoktur. Ağır bulaşık bitkileri sökün, münavebe uygulayın."),
        "tomato early blight": HastalikBilgi(
            baslik: "Domates — Erken Yanıklık (Alternaria)",
            belirtiler: "Alt yapraklarda iç içe halkalı, hedef tahtası görünümlü kahverengi lekeler; çevresi sararır, yapraklar alttan yukarı kurur.",
            mucadele: "Hastalıklı yaprakları uzaklaştırın. Dipten sulayın, havalanmayı artırın. Münavebe uygulayın. Belirti başlangıcında koruyucu fungisit kullanın."),
        "tomato late blight": HastalikBilgi(
            baslik: "Domates — Mildiyö (Geç Yanıklık)",
            belirtiler: "Yapraklarda önce su emmiş koyu yeşil, sonra kahverengileşen büyük lekeler; nemli havada yaprak altında beyaz örtü. Serin-nemli havada birkaç günde bitkiyi çökertebilir.",
            mucadele: "İlk belirtide hastalıklı bitkileri uzaklaştırın. Nemli dönem öncesi koruyucu ilaçlama kritik; sonrasında sistemik mildiyö ilaçları gerekir. Damla sulama kullanın, dayanıklı çeşit tercih edin."),
        "tomato leaf mold": HastalikBilgi(
            baslik: "Domates — Yaprak Küfü (Cladosporium)",
            belirtiler: "Yaprak üstünde sarı lekeler, altında kadifemsi zeytin yeşili-kahverengi küf tabakası. Çoğunlukla serada, yüksek nemde görülür.",
            mucadele: "Serayı havalandırın, nemi düşürün. Alt yaprakları alın, sık dikimden kaçının. Hastalıklı yaprakları imha edin; gerekirse uygun fungisit kullanın."),
        "tomato mosaic virus": HastalikBilgi(
            baslik: "Domates — Mozaik Virüsü",
            belirtiler: "Yapraklarda açık-koyu yeşil dalgalı mozaik desen, kıvrılma, daralma; bitkide gelişme geriliği.",
            mucadele: "Virüsün ilacı yoktur; hastalıklı bitkiyi söküp imha edin. Ellerinizi yıkayın, aletleri dezenfekte edin (virüs tütünle de taşınır). Dayanıklı çeşit kullanın."),
        "tomato septoria leaf spot": HastalikBilgi(
            baslik: "Domates — Septoria Yaprak Lekesi",
            belirtiler: "Alt yapraklarda çok sayıda küçük, ortası gri-beyaz, kenarı koyu kahverengi yuvarlak leke; ortasında siyah noktacıklar.",
            mucadele: "Alt yaprak temizliği yapın, yağmurlama sulamadan kaçının. Münavebe ve artık imhası esastır. Yayılma başlıyorsa koruyucu fungisit uygulayın."),
        "tomato yellow leaf curl virus": HastalikBilgi(
            baslik: "Domates — Sarı Yaprak Kıvırcıklık Virüsü (TYLCV)",
            belirtiler: "Yapraklar küçülür, kenarları içe kıvrılır ve sararır; bitki bodur kalır, çiçek silkmesi olur. Beyaz sinekle taşınır.",
            mucadele: "Tedavisi yoktur; mücadele beyaz sineğe karşıdır. Sarı yapışkan tuzak, sera girişine tül, bulaşık bitkilerin poşetlenerek sökümü. Dayanıklı (TY) çeşit tercih edin."),
        "wheat bacterial leaf streak (black chaff)": HastalikBilgi(
            baslik: "Buğday — Bakteriyel Yaprak Çizgisi",
            belirtiler: "Yapraklarda damarlar boyunca uzanan, önce yağlımsı sonra kahverengileşen çizgiler; başak kavuzlarında siyah-mor çizgiler (kara kavuz). Nemli havada leke üstünde bal damlası benzeri sızıntı.",
            mucadele: "Bakteri tohumla taşınır — sertifikalı, temiz tohum tek etkili korumadır. İlaçlı tedavisi yoktur. Bulaşık tarladan tohumluk ayırmayın, münavebe uygulayın."),
        "wheat head scab": HastalikBilgi(
            baslik: "Buğday — Başak Yanıklığı (Fusarium)",
            belirtiler: "Başakta bir bölümün veya tamamının erken beyazlaması-sararması; nemli havada başakçıklarda somon-pembe küf. Taneler buruşuk ve cılız kalır.",
            mucadele: "DİKKAT: bu hastalık tanede toksin (DON) bırakır; bulaşık ürünü yemlik/gıdalık ayırmadan kullanmayın. Çiçeklenme dönemindeki yağışta risk yüksektir — tam çiçeklenmede fungisit uygulaması en etkili andır. Mısır anızına ekimden kaçının, münavebe yapın, dayanıklı çeşit seçin."),
        "wheat leaf rust": HastalikBilgi(
            baslik: "Buğday — Kahverengi Pas",
            belirtiler: "Yaprak üstünde dağınık, yuvarlak, turuncu-kahverengi toz püstüller; elle silinince pas bulaşır. Erken bulaşmada tane dolumunu ciddi düşürür.",
            mucadele: "Dayanıklı çeşit temel korumadır. Bayrak yaprak döneminde hastalık ilerliyorsa fungisit uygulaması ekonomiktir. Kendi gelen (kaçak) buğdayları imha edin, erken ekimden kaçının."),
        "wheat loose smut": HastalikBilgi(
            baslik: "Buğday — Açık Rastık",
            belirtiler: "Başak, tane yerine tamamen siyah toz kitlesine dönüşür; rüzgarla dağılınca çıplak başak ekseni kalır.",
            mucadele: "Hastalık tohumun içinde taşınır; tarlada ilaçlamayla önlenemez. Tek etkili yol sistemik fungisitle tohum ilaçlaması ve sertifikalı tohumluktur. Rastıklı tarladan tohumluk ayırmayın."),
        "wheat powdery mildew": HastalikBilgi(
            baslik: "Buğday — Külleme",
            belirtiler: "Alt yapraklardan başlayarak yaprak ve sapta beyaz-gri pamuksu püstüller; ileri dönemde içinde siyah noktalar. Sık ekim ve bol azotta şiddetlenir.",
            mucadele: "Dayanıklı çeşit seçin, aşırı azottan ve sık ekimden kaçının. Hastalık üst yapraklara tırmanıyorsa sapa kalkma-bayrak yaprak döneminde fungisit uygulayın."),
        "wheat septoria blotch": HastalikBilgi(
            baslik: "Buğday — Septoria Yaprak Lekesi",
            belirtiler: "Alt yapraklarda düzensiz, sarı haleli kahve lekeler; leke içinde sıra sıra siyah noktacıklar. Yağmur sıçramasıyla üst yapraklara tırmanır.",
            mucadele: "Münavebe ve anız yönetimi baskıyı düşürür. Dayanıklı çeşit seçin. Bayrak yaprağı korumak esastır — hastalık üst yapraklara çıkıyorsa sapa kalkma sonrası fungisit uygulayın."),
        "wheat stem rust": HastalikBilgi(
            baslik: "Buğday — Kara Pas (Sap Pası)",
            belirtiler: "Sap ve yaprak kınında iri, uzunca, koyu kahve-siyah toz püstüller; kabuk yırtık görünür. Şiddetli bulaşmada saplar kırılır, taneler cılız kalır.",
            mucadele: "Dayanıklı çeşit kullanın (en kritik önlem). Ara konukçu kadıntuzluğu (berberis) çalılarını tarla çevresinden kaldırın. Erken ekim kaçışı sağlar; salgın yıllarında fungisit gerekir."),
        "wheat stripe rust": HastalikBilgi(
            baslik: "Buğday — Sarı Pas",
            belirtiler: "Yaprakta damarlar boyunca şerit hâlinde dizilmiş sarı-turuncu toz püstüller. Serin-nemli ilkbaharda hızla salgın yapar.",
            mucadele: "Dayanıklı çeşit temel korumadır. Bölgenizin erken uyarı duyurularını izleyin; salgın başlangıcında (kardeşlenme-sapa kalkma) fungisit uygulaması verimi kurtarır. Kaçak buğdayları imha edin."),
        "zucchini bacterial wilt": HastalikBilgi(
            baslik: "Kabak — Bakteriyel Solgunluk",
            belirtiler: "Önce tek tek yapraklar, sonra kollar ve tüm bitki geri dönüşsüz solar. Kesilen sapın uçları ayrılınca sakız gibi uzayan bakteri ipliği görülür.",
            mucadele: "Bakteri kabuk böcekleriyle taşınır; mücadele böceğe karşıdır. Solan bitkiyi derhal söküp uzaklaştırın — tedavisi yoktur. Fide dönemini örtü altında koruyun."),
        "zucchini downy mildew": HastalikBilgi(
            baslik: "Kabak — Mildiyö",
            belirtiler: "Yaprak üstünde damarlarla sınırlı köşeli sarı lekeler, tam altlarında nemli havada gri-mor küf örtüsü; yaprak hızla kavrulur.",
            mucadele: "Nemli dönemde koruyucu ilaçlama yapın; belirti sonrası sistemik mildiyö ilaçları gerekir. Damla sulama kullanın, akşam sulamasından kaçının, havalanmayı artırın."),
        "zucchini powdery mildew": HastalikBilgi(
            baslik: "Kabak — Külleme",
            belirtiler: "Yaprak üstünde un serpilmiş gibi beyaz pudramsı lekeler; zamanla tüm yaprağı kaplar, yaprak sararıp kurur.",
            mucadele: "İlk beyaz lekede kükürtle müdahale edin (akşam uygulayın). Dayanıklı çeşit seçin, sık dikimden kaçının, hastalıklı yaprakları uzaklaştırın."),
        "zucchini yellow mosaic virus": HastalikBilgi(
            baslik: "Kabak — Sarı Mozaik Virüsü",
            belirtiler: "Yapraklarda şiddetli sarı-yeşil mozaik, kabarcıklanma ve şekil bozukluğu; meyveler yumrulu, eğri ve pazarlanamaz olur. Yaprak bitleriyle taşınır.",
            mucadele: "Virüsün tedavisi yoktur; bulaşık bitkileri söküp imha edin. Yaprak bitiyle mücadele edin, yansıtıcı malç ve tül örtü bulaşmayı geciktirir. Dayanıklı çeşit tercih edin."),
    ]
}
