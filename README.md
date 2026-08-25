# Tarım Doktoru

Yaprak fotoğrafından bitki hastalığı teşhisi yapan, tamamen açık kaynaklı ve ücretsiz bir
sistem: **7.253 gerçek saha fotoğrafıyla eğitilmiş 79 sınıflı bir nesne tespit modeli**,
bu modeli cihaz üzerinde çalıştıran bir iOS uygulaması, topluluk doğrulamalı bir veri
toplama sunucusu ve tüm bunları yeniden üretmeye yarayan eğitim hattı.

Teşhis tamamen **cihaz üzerinde** çalışır — model Core ML'e derlenip uygulamaya gömülüdür;
internet gerekmez, fotoğraflar kullanıcı istemedikçe telefondan çıkmaz. Kullanıcı isterse
fotoğrafını topluluk havuzuna gönderir; iki aşamalı oylamadan geçip en az 5 kişinin aynı
teşhiste birleştiği fotoğraflar **doğrulanmış etiketli veri** olarak bir sonraki eğitim
turuna girer. Sistem böylece kendi eğitim verisini üreten kapalı bir döngüyle sürekli
iyileşir: laboratuvar fotoğraflarıyla değil, sahadan gelen gerçek fotoğraflarla.

> **Uyarı:** Tarım Doktoru bir ön teşhis aracıdır. İlaç seçimi ve kesin teşhis için
> ziraat mühendisine veya il/ilçe tarım müdürlüğüne danışın.

## Özellikler

- **79 hastalık ve durum** tanır (13 ürün grubu: domates, patates, buğday, üzüm, elma,
  biber, mısır, kabak, salatalık, çilek, kiraz, şeftali, turunçgil)
- Teşhis cihaz üzerinde, internetsiz, ~1 saniyede (Core ML, 21 MB model)
- Her hastalık için Türkçe belirti anlatımı ve pratik mücadele rehberi
- Topluluk doğrulama: iki aşamalı oylama (5 oy → aday, 5 onay → kesin)
- Türkiye hastalık haritası: il bazlı istatistik + vaka noktaları
- İnsan fotoğrafı filtresi, bitki ön kontrolü, kötüye kullanım bildirimi

## Ölçülmüş başarım

Model, eğitimde hiç görmediği 703 gerçek saha fotoğrafında ölçüldü (uygulamadaki
ayarlarla, güven eşiği %25):

| Ölçüt | Değer |
|---|---|
| İlk tahmin isabeti (79 sınıf geneli) | %69,4 |
| Buğday hastalıkları | %87–96 |
| Mısır hastalıkları | %90–100 |
| Şeftali yaprak kıvırcıklığı / monilya | %89 / %88 |
| mAP50 / mAP50-95 | %54 / %51 |

Eğitim verisi: 7.253 gerçek saha fotoğrafı (aşağıdaki kaynaklardan derlenip süzüldü).
Sayılar tek bir kontrollü koşunun sonucudur; aynı betiklerle yeniden üretilebilir.

## Teknik mimari

### Model ve eğitim

- **Mimari:** YOLOv8 tabanlı tek aşamalı nesne tespiti — hastalığı yalnız sınıflandırmaz,
  yaprak üzerindeki **konumunu da kutuyla işaretler**. Aynı karede birden fazla bulgu
  tespit edilebilir.
- **Sınıf uzayı genişletme:** Eğitim, 27 sınıflı hazır bir PlantDoc modelinin üzerine
  aktarım öğrenmesiyle yapılır ve taban 27 sınıfın kimlikleri **bire bir korunur**
  (`hazirla.py` sınıf sırasını taban modelden okur). Böylece yeni 52 sınıf eklenirken
  eski sınıflardaki bilgi yıkılmaz — küçük veriyle geniş sınıf uzayına çıkmanın anahtarı bu.
- **Veri süzme:** PlantWild'ın tamamı değil, Türkiye'de yetiştirilen ürünlere ait sınıflar
  programatik olarak süzülür; sınıf başına eğitim/doğrulama ayrımı **%90/10**'dur
  (sabit tohumla, `random.seed(42)`) ve doğrulama kümesi eğitime sızmaz.
- **Etiketleme yaklaşımı (bilinçli tercih):** PlantWild kaynağı sınıf etiketli ama kutu
  etiketsizdir. Kutular, taban modelin tahminleriyle **yarı-otomatik (pseudo-labeling)**
  üretilir; model kutu bulamazsa kare, görüntünün büyük bölümünü kapsayan varsayılan
  kutuyla etiketlenir. Bu, elle kutulamanın maliyetini sıfırlar ama etiket gürültüsü
  getirir — ölçümlerdeki doğrulama kümesi de aynı yöntemle etiketlendiği için rakamlar
  bu sınırlama içinde okunmalıdır. Topluluk doğrulama döngüsünün amacı tam da bu
  gürültüyü zamanla insan onaylı veriyle değiştirmektir.
- **Dayanıklı eğitim döngüsü:** `egit.py` her turda ara kayıt alır; kesinti durumunda
  kaldığı turdan devam eder. Apple Silicon (MPS) ve NVIDIA (CUDA) üzerinde aynı betikle çalışır.

### Cihaz üzerinde çıkarım (iOS)

- Model **Core ML**'e NMS gömülü olarak derlenir (21 MB) ve Vision çerçevesiyle çalıştırılır;
  çekirdek çıkarım modern telefonlarda saniyenin çok altındadır.
- Fotoğraf modele **en-boy oranı korunarak** (letterbox) verilir — kare kalıba ezmek,
  benzer görünümlü hastalıkların karışmasına yol açar ve eğitimdeki ön işlemeyle uyuşmaz.
  Tespit kutuları, dolgu payı düşülerek orijinal görüntü koordinatına geri çevrilir.
- **Akıllı ön kontroller:** teşhisten önce cihaz üzerinde yüz tespiti + genel görüntü
  sınıflandırması çalışır; insan fotoğrafları daha modele girmeden nazikçe reddedilir.
  Topluluğa gönderimden önce ayrıca yeşillik oranı kontrolü yapılır.
- Çevrimdışı kuyruk: internet yokken yapılan gönderimler cihazda bekler, bağlantı gelince
  kendiliğinden gönderilir.

### Topluluk doğrulama sunucusu

- Node.js + SQLite (WAL): tek dosyalık, bakımı kolay bir veri katmanı.
- **İki aşamalı konsensüs:** serbest oylamada 5 oy ve %60 çoğunluk teşhis adayını belirler;
  ardından bağımsız bir onay turunda 5 onay ve %80 çoğunluk teşhisi kesinleştirir. Ret
  çoğunluğu süreci ilk aşamaya döndürür. Kesinleşen vakalar `/api/egitim-verisi` ucundan
  makine-okur biçimde alınır ve doğrudan yeniden eğitime beslenir.
- Sunucu tarafında ikinci bir bitki doğrulaması (YOLO + renk analizi) alakasız fotoğrafları
  havuza sokmaz; yüklenen fotoğrafların **EXIF/konum verisi kayıt sırasında silinir**.
- Güvenlik: gerçek istemci IP'si üzerinden hız sınırlama, yönetim panelinde
  zamanlama-güvenli anahtar karşılaştırması ve kaba kuvvet kilidi, istek boyutu sınırları.
- Harita: il bazlı toplulaştırma uzak yakınlaştırmada, tekil vakalar yakın yakınlaştırmada —
  hangi hastalığın hangi bölgede yayıldığı tek bakışta görülür.

## Depo yapısı

```
ios/     SwiftUI uygulaması (XcodeGen ile üretilir)
sunucu/  Topluluk doğrulama sunucusu (Node.js + SQLite) ve web arayüzü
egitim/  Veri hazırlama ve model eğitim betikleri (Ultralytics YOLO)
model/   Eğitilmiş model (PyTorch .pt + Core ML .mlpackage)
```

## Kurulum

### iOS uygulaması

Gereksinimler: Xcode 15+, [XcodeGen](https://github.com/yonaskolb/XcodeGen)

```bash
cd ios
mkdir -p Resources/Model && cp -R ../model/best.mlpackage Resources/Model/
xcodegen generate
open BitkiTeshis.xcodeproj
```

`project.yml` içindeki `DEVELOPMENT_TEAM` alanına kendi Apple geliştirici takım
kimliğinizi girin.

### Sunucu

Gereksinimler: Node.js 20+, Python 3.10+ (bitki ön kontrolü için)

```bash
cd sunucu
npm install
python3 -m venv ../.venv && ../.venv/bin/pip install ultralytics pillow
YONETIM_ANAHTAR=guclu-bir-anahtar node server.js
```

Sunucu 4310 portunda ve yalnız 127.0.0.1'de dinler; internete bir ters vekil
(reverse proxy) arkasından açmanız önerilir. Yönetim paneli `/yonetim.html`
adresindedir ve `YONETIM_ANAHTAR` ile korunur.

### Modeli yeniden eğitmek

Gereksinimler: Python 3.10+, `pip install ultralytics`

1. Veri setlerini indirin (aşağıdaki *Veri kaynakları* bölümü) ve
   `egitim/veri/` altına açın.
2. Hazırlık betiği fotoğrafları süzer, YOLO formatına çevirir ve %90/10
   eğitim/doğrulama olarak böler:
   ```bash
   cd egitim
   python3 hazirla.py
   ```
3. Eğitim (kesintiye dayanıklıdır, kaldığı yerden devam eder):
   ```bash
   python3 egit.py
   ```
   Varsayılan: 30 tur, 640 piksel, mevcut modelin üzerine aktarım öğrenmesi.
   Apple Silicon'da MPS, NVIDIA'da CUDA kullanır.
4. Değerlendirme — README'deki tabloyu yeniden üretir (ilk tahmin isabeti,
   sınıf bazlı dökümle):
   ```bash
   python3 degerlendir.py kosu/egitim/weights/best.pt
   ```
5. Core ML'e çevirme:
   ```python
   from ultralytics import YOLO
   YOLO("kosu/egitim/weights/best.pt").export(format="coreml", nms=True, imgsz=640)
   ```

## Veri kaynakları ve atıflar

Bu projede iki akademik veri setinden süzülmüş fotoğraflar kullanılmıştır:

- **PlantDoc** — Singh vd., *PlantDoc: A Dataset for Visual Plant Disease Detection*
  (CoDS-COMAD 2020). Temel 27 sınıf buradan gelir.
- **PlantWild** — internetten toplanmış, doğal koşullarda çekilmiş bitki hastalığı
  fotoğrafları içeren büyük ölçekli veri seti. Türkiye'de yetiştirilen ürünlere ait
  52 sınıf buradan süzülmüştür.

Taban model olarak MIT lisanslı açık kaynak bir YOLOv8 PlantDoc modeli üzerine
aktarım öğrenmesi yapılmıştır. Veri setlerinin kendileri bu depoda yeniden
dağıtılmaz; kendi kaynaklarından indirilmelidir ve kendi lisans şartlarına tabidir.

## Lisans — ticari kullanım yasaktır

Bu proje **kaynağı açık ve ücretsizdir, ancak ticarileştirilemez**:

- **Kod** (ios/, sunucu/, egitim/): [PolyForm Noncommercial 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0/)
  — inceleyebilir, değiştirebilir, ticari olmayan her amaçla kullanabilirsiniz;
  satamaz, ücretli hizmete dönüştüremez, ticari üründe kullanamazsınız.
- **Model ağırlıkları ve türetilmiş veri düzenlemeleri** (model/):
  [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.tr)
  — atıf zorunlu, ticari kullanım yasak, türevler aynı lisansla paylaşılmalı.
- **"Tarım Doktoru" adı ve logosu** bu lisansların kapsamı dışındadır; izinsiz
  kullanılamaz.

Ayrıntı: [LICENSE](LICENSE) ve [LISANS.md](LISANS.md)

## Katkı

Hata bildirimi ve katkılar için Issues/Pull Request kullanabilirsiniz. En değerli
katkı, zayıf sınıflar için etiketli gerçek saha fotoğrafıdır (özellikle turunçgil,
salatalık ve kiraz hastalıkları).
