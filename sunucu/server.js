// Tarım Doktoru — topluluk teşhis sunucusu
// Aşamalar: oylamada (serbest/çoktan seçmeli teşhis) → 5 aynı oy → dogrulamada
// (çoktan seçmeli onay testi) → 5 onay + %80 → kesin (tam güvenilir veri).
const express = require("express");
const multer = require("multer");
const Database = require("better-sqlite3");
const path = require("path");
const crypto = require("crypto");
const fs = require("fs");
const { execFile } = require("child_process");

const PORT = process.env.PORT || 4310;
const ESIK1 = 5, ORAN1 = 0.6;   // 1. aşama: aynı teşhiste birleşme
const ESIK2 = 5, ORAN2 = 0.8;   // 2. aşama: onay testi
const IP_CESITLILIK_ESIGI = 4;      // kesinleşme için en az bu kadar farklı ip_ozet gerekir
const VAKA_ASAMA_IP_OY_SINIRI = 2;  // aynı vaka+aşamaya aynı IP'den en fazla oy
const GUNLUK_IP_OY_SINIRI = 200;    // IP başına günlük toplam oy (her iki aşama toplamı)
const PYTHON = path.join(__dirname, "..", ".venv", "bin", "python");
const sharp = require("sharp");

// Testler ayrı bir foto/tmp dizini kullanabilsin diye (canlı public/foto'ya asla dokunulmamalı).
const FOTO_KOK = process.env.TARIM_FOTO_KOK || path.join(__dirname, "public/foto");
const KOTA_BAYT = 1024 * 1024 * 1024;      // toplam foto alanı üst sınırı: 1 GB
const KOTA_HEDEF = 900 * 1024 * 1024;      // temizlik sonrası inilecek hedef
const ESKI_VAKA_GUN = 60;                  // hiç oy almamış vakaların ömrü

// Ürün -> hastalık seçenekleri (site ve uygulama bu listeyi kullanır)
const URUNLER = {
  "Domates": ["erken yanıklık", "mildiyö (geç yanıklık)", "septoria yaprak lekesi", "bakteriyel leke",
              "yaprak küfü", "mozaik virüsü", "sarı kıvırcıklık virüsü", "külleme", "sağlıklı"],
  "Patates": ["mildiyö (geç yanıklık)", "erken yanıklık", "siyah siğil", "sağlıklı"],
  "Üzüm": ["siyah çürüklük", "külleme", "mildiyö", "yaprak lekesi", "kıvırcık yaprak virüsü", "ölü kol", "sağlıklı"],
  "Elma": ["karaleke", "pas", "siyah çürüklük", "mozaik virüsü", "külleme", "ateş yanıklığı", "sağlıklı"],
  "Biber": ["bakteriyel leke", "külleme", "çiçek burnu çürüklüğü", "kurbağa gözü yaprak lekesi", "kök boğazı yanıklığı", "sağlıklı"],
  "Mısır": ["yaprak yanıklığı", "pas", "gri yaprak lekesi", "rastık", "sağlıklı"],
  "Kabak": ["külleme", "mildiyö", "bakteriyel solgunluk", "sarı mozaik virüsü", "sağlıklı"],
  "Salatalık": ["köşeli yaprak lekesi", "bakteriyel solgunluk", "külleme", "mildiyö", "sağlıklı"],
  "Çilek": ["yaprak lekesi", "yaprak yanıklığı", "antraknoz", "külleme", "sağlıklı"],
  "Kiraz": ["yaprak delen (çil)", "yaprak lekesi", "külleme", "monilya", "sağlıklı"],
  "Şeftali": ["yaprak kıvırcıklığı", "külleme", "yaprak delen (çil)", "monilya (kahverengi çürüklük)",
              "antraknoz", "pas", "karaleke", "sağlıklı"],
  "Buğday": ["sarı pas", "kahverengi pas", "kara pas (sap pası)", "açık rastık", "septoria", "külleme",
             "başak yanıklığı (fusarium)", "bakteriyel yaprak çizgisi", "sağlıklı"],
  "Turunçgil": ["kanser (uyuz)", "yeşillenme hastalığı (HLB)", "uçkurutan", "sağlıklı"],
  "Diğer": [],
};
const ORTAK_SECENEK = ["besin eksikliği", "böcek/zararlı hasarı", "diğer", "emin değilim"];

// 81 il (resmi liste); yükleme ucunda gelen il bu listeye karşı doğrulanır.
const TURKIYE_ILLERI = new Set([
  "Adana", "Adıyaman", "Afyonkarahisar", "Ağrı", "Amasya", "Ankara", "Antalya", "Artvin", "Aydın", "Balıkesir",
  "Bilecik", "Bingöl", "Bitlis", "Bolu", "Burdur", "Bursa", "Çanakkale", "Çankırı", "Çorum", "Denizli",
  "Diyarbakır", "Edirne", "Elazığ", "Erzincan", "Erzurum", "Eskişehir", "Gaziantep", "Giresun", "Gümüşhane", "Hakkari",
  "Hatay", "Isparta", "Mersin", "İstanbul", "İzmir", "Kars", "Kastamonu", "Kayseri", "Kırklareli", "Kırşehir",
  "Kocaeli", "Konya", "Kütahya", "Malatya", "Manisa", "Kahramanmaraş", "Mardin", "Muğla", "Muş", "Nevşehir",
  "Niğde", "Ordu", "Rize", "Sakarya", "Samsun", "Siirt", "Sinop", "Sivas", "Tekirdağ", "Tokat",
  "Trabzon", "Tunceli", "Şanlıurfa", "Uşak", "Van", "Yozgat", "Zonguldak", "Aksaray", "Bayburt", "Karaman",
  "Kırıkkale", "Batman", "Şırnak", "Bartın", "Ardahan", "Iğdır", "Yalova", "Karabük", "Kilis", "Osmaniye", "Düzce",
]);

// Uygulamanın CoreML modelinin döndürdüğü Türkçe sınıf adları — kaynak: app/Sources/Teshis.swift
// (turkceAd sözlüğünün değerleri, tekilleştirilmiş). Model güncellenirse burası da elle güncellenmeli.
const MODEL_SINIFLARI = new Set([
  "Ahududu — sağlıklı yaprak", "Biber — bakteriyel leke", "Biber — kurbağa gözü yaprak lekesi",
  "Biber — külleme", "Biber — sağlıklı yaprak", "Biber — yaprak lekesi", "Biber — çiçek burnu çürüklüğü",
  "Buğday — açık rastık", "Buğday — bakteriyel yaprak çizgisi", "Buğday — başak yanıklığı (fusarium)",
  "Buğday — kahverengi pas", "Buğday — kara pas (sap pası)", "Buğday — külleme", "Buğday — sarı pas",
  "Buğday — septoria yaprak lekesi", "Domates — bakteriyel leke", "Domates — erken yanıklık",
  "Domates — mildiyö (geç yanıklık)", "Domates — mozaik virüsü", "Domates — sarı yaprak kıvırcıklık virüsü",
  "Domates — sağlıklı yaprak", "Domates — septoria yaprak lekesi", "Domates — yaprak küfü",
  "Elma — karaleke", "Elma — mozaik virüsü", "Elma — pas hastalığı", "Elma — sağlıklı yaprak",
  "Elma — siyah çürüklük", "Kabak — bakteriyel solgunluk", "Kabak — külleme", "Kabak — mildiyö",
  "Kabak — sarı mozaik virüsü", "Kiraz — külleme", "Kiraz — sağlıklı yaprak", "Kiraz — yaprak lekesi",
  "Mısır — gri yaprak lekesi", "Mısır — pas hastalığı", "Mısır — pas", "Mısır — rastık", "Mısır — yaprak yanıklığı",
  "Patates — erken yanıklık", "Patates — mildiyö (geç yanıklık)", "Patates — sağlıklı yaprak",
  "Salatalık — bakteriyel solgunluk", "Salatalık — köşeli yaprak lekesi", "Salatalık — külleme",
  "Soya — sağlıklı yaprak", "Turunçgil — kanser (uyuz)", "Turunçgil — yeşillenme hastalığı (HLB)",
  "Yaban mersini — sağlıklı yaprak", "Çilek — antraknoz", "Çilek — sağlıklı yaprak", "Çilek — yaprak yanıklığı",
  "Üzüm — kıvırcık yaprak virüsü", "Üzüm — mildiyö", "Üzüm — sağlıklı yaprak", "Üzüm — siyah çürüklük",
  "Üzüm — yaprak lekesi", "Şeftali — antraknoz", "Şeftali — karaleke", "Şeftali — monilya (kahverengi çürüklük)",
  "Şeftali — pas", "Şeftali — sağlıklı yaprak", "Şeftali — yaprak kıvırcıklığı",
]);

// Testler ayrı bir DB dosyası kullanabilsin diye (canlı DB'ye asla dokunulmamalı).
const DB_YOLU = process.env.TARIM_DB_YOLU || path.join(__dirname, "tarim-doktoru.db");
const db = new Database(DB_YOLU);
db.pragma("journal_mode = WAL");
db.exec(`
CREATE TABLE IF NOT EXISTS vaka (
  id TEXT PRIMARY KEY,
  foto TEXT NOT NULL,
  olusturma INTEGER NOT NULL,
  enlem REAL, boylam REAL, il TEXT,
  model_tahmini TEXT, model_guven REAL,
  bitki TEXT,
  durum TEXT NOT NULL DEFAULT 'oylamada',  -- oylamada | dogrulamada | kesin | reddedildi
  aday TEXT,      -- 1. aşamada birleşilen teşhis
  sonuc TEXT      -- kesinleşen teşhis
);
CREATE TABLE IF NOT EXISTS oy (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  vaka_id TEXT NOT NULL,
  asama INTEGER NOT NULL DEFAULT 1,
  teshis TEXT NOT NULL,           -- 2. aşamada 'onay' | 'hayir:<alternatif>'
  oylayan TEXT NOT NULL,
  zaman INTEGER NOT NULL,
  UNIQUE(vaka_id, asama, oylayan)
);
CREATE INDEX IF NOT EXISTS oy_vaka ON oy(vaka_id, asama);
CREATE TABLE IF NOT EXISTS sikayet (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  vaka_id TEXT NOT NULL,
  sebep TEXT NOT NULL,
  detay TEXT,
  bildiren TEXT,
  zaman INTEGER NOT NULL,
  durum TEXT NOT NULL DEFAULT 'acik'   -- acik | cozuldu
);
`);

// ---- Şema göçleri (2026-08-26): eski satırlarda yeni kolonlar NULL kalır ----
function kolonEkle(tablo, kolon, tip) {
  const varMi = db.prepare(`PRAGMA table_info(${tablo})`).all().some(c => c.name === kolon);
  if (!varMi) db.exec(`ALTER TABLE ${tablo} ADD COLUMN ${kolon} ${tip}`);
}
kolonEkle("oy", "ip_ozet", "TEXT");
kolonEkle("vaka", "foto_sha256", "TEXT");
kolonEkle("vaka", "vaka_uuid", "TEXT");
db.exec(`
CREATE INDEX IF NOT EXISTS oy_ip ON oy(ip_ozet, zaman);
CREATE INDEX IF NOT EXISTS vaka_sha ON vaka(foto_sha256, olusturma);
CREATE UNIQUE INDEX IF NOT EXISTS vaka_uuid_uq ON vaka(vaka_uuid) WHERE vaka_uuid IS NOT NULL;
`);

const app = express();
app.disable("x-powered-by");

// ---- Güvenlik ----
// Sunucu yalnız 127.0.0.1'e bağlıdır ve bir ters vekil (reverse proxy) arkasında çalışması
// beklenir; req.ip bu durumda hep 127.0.0.1 olur ve hız sınırları tek havuzda birleşir.
// Gerçek istemci IP'si ters vekilin eklediği başlıktan alınır. Sunucu doğrudan internete
// açılırsa bu başlıklar sahtelenebilir; ters vekilsiz kurulumda yalnız req.ip'e güvenin.
function gercekIp(req) {
  const xff = String(req.headers["cf-connecting-ip"] || req.headers["x-real-ip"] ||
    String(req.headers["x-forwarded-for"] || "").split(",")[0] || req.ip || "");
  return xff.trim().slice(0, 45);
}

// Genel taban sınırı: IP başına 10 dakikada 600 istek (statikler dahil değil, yalnız /api).
const genelSayac = new Map();
app.use("/api", (req, res, next) => {
  const dilim = Math.floor(Date.now() / 600000);
  const k = gercekIp(req) + ":" + dilim;
  const n = (genelSayac.get(k) || 0) + 1;
  genelSayac.set(k, n);
  if (genelSayac.size > 100000) genelSayac.clear();
  if (n > 600) return res.status(429).json({ hata: "çok fazla istek, lütfen yavaşlayın" });
  next();
});

// Temel güvenlik başlıkları
app.use((_req, res, next) => {
  res.set("X-Content-Type-Options", "nosniff");
  res.set("X-Frame-Options", "DENY");
  res.set("Referrer-Policy", "same-origin");
  res.set("Permissions-Policy", "camera=(), microphone=(), geolocation=()");
  next();
});

app.use(express.json({ limit: "100kb" }));
app.use("/foto", express.static(path.join(__dirname, "public/foto"), { maxAge: "7d" }));
app.use(express.static(path.join(__dirname, "public")));

// Yüklemeler önce geçici dizine düşer; sıkıştırılıp aylık klasöre taşınır.
const TMP_YUKLEME_DIZINI = process.env.TARIM_TMP_YUKLEME || path.join(__dirname, "tmp-yukleme");
fs.mkdirSync(TMP_YUKLEME_DIZINI, { recursive: true });
const depo = multer({
  dest: TMP_YUKLEME_DIZINI,
  limits: { fileSize: 15 * 1024 * 1024 },
  fileFilter: (_req, file, cb) => cb(null, /image\//.test(file.mimetype)),
});

// Sıkıştırma: en fazla 1280px, JPEG %78, EXIF/konum verisi atılır (sharp varsayılan).
// Tipik çıktı 150-400 KB → 1 GB'a ~4-6 bin vaka sığar.
async function sikistirVeKaydet(kaynak) {
  const klasor = new Date().toISOString().slice(0, 7); // YYYY-MM
  fs.mkdirSync(path.join(FOTO_KOK, klasor), { recursive: true });
  const ad = klasor + "/" + crypto.randomUUID() + ".jpg";
  const hedefYol = path.join(FOTO_KOK, ad);
  await sharp(kaynak).rotate().resize(1280, 1280, { fit: "inside", withoutEnlargement: true })
    .jpeg({ quality: 78 }).toFile(hedefYol);
  fs.unlink(kaynak, () => {});
  try { fotoBoyutOnbellek += fs.statSync(hedefYol).size; } catch {}
  return ad;
}

// Gerçek disk taraması (yalnız açılışta ve 6 saatlik temizlikte çalışır — pahalıdır).
function fotoBoyutHesapla() {
  let toplam = 0;
  const gez = d => {
    for (const g of fs.readdirSync(d, { withFileTypes: true })) {
      const p = path.join(d, g.name);
      if (g.isDirectory()) gez(p);
      else toplam += fs.statSync(p).size;
    }
  };
  try { gez(FOTO_KOK); } catch {}
  return toplam;
}

// Bellek-içi sayaç (2026-08-26): /api/durum herkese açık ve her yüklemede çağrılıyordu;
// önceden disk taraması senkron ve pahalıydı. Artık yükleme/silmede güncellenen sayaç okunur.
let fotoBoyutOnbellek = fotoBoyutHesapla();
function fotoBoyutToplam() { return fotoBoyutOnbellek; }

function fotoSil(goreliAd) {
  if (!goreliAd) return;
  const tamYol = path.join(FOTO_KOK, goreliAd);
  try { fotoBoyutOnbellek -= fs.statSync(tamYol).size; } catch {}
  fs.unlink(tamYol, () => {});
}

// Temizlik: (1) 60 gün oy almamış vakalar silinir, (2) yetim fotoğraflar silinir,
// (3) kota aşıldıysa en eski oylamadaki vakalardan başlayarak hedefe inilir.
function temizlik() {
  const esik = Date.now() - ESKI_VAKA_GUN * 24 * 3600 * 1000;
  const bayat = db.prepare(`SELECT v.id, v.foto FROM vaka v
      WHERE v.durum='oylamada' AND v.olusturma < ?
      AND NOT EXISTS (SELECT 1 FROM oy o WHERE o.vaka_id = v.id)`).all(esik);
  for (const v of bayat) { fotoSil(v.foto); db.prepare("DELETE FROM vaka WHERE id=?").run(v.id); }

  const kayitli = new Set(db.prepare("SELECT foto FROM vaka").all().map(r => r.foto));
  const gez = (d, on) => {
    for (const g of fs.readdirSync(d, { withFileTypes: true })) {
      const p = path.join(d, g.name);
      if (g.isDirectory()) { gez(p, on + g.name + "/"); continue; }
      if (!kayitli.has(on + g.name)) fs.unlink(p, () => {});
    }
  };
  try { gez(FOTO_KOK, ""); } catch {}

  // yetim temizliği sonrası sayacı gerçek diskle senkronize et
  fotoBoyutOnbellek = fotoBoyutHesapla();
  let boyut = fotoBoyutOnbellek;
  if (boyut > KOTA_BAYT) {
    const adaylar = db.prepare("SELECT id, foto FROM vaka WHERE durum='oylamada' ORDER BY olusturma ASC").all();
    for (const v of adaylar) {
      if (boyut <= KOTA_HEDEF) break;
      try { boyut -= fs.statSync(path.join(FOTO_KOK, v.foto)).size; } catch {}
      fotoSil(v.foto);
      db.prepare("DELETE FROM oy WHERE vaka_id=?").run(v.id);
      db.prepare("DELETE FROM vaka WHERE id=?").run(v.id);
    }
  }
  return { bayatSilinen: bayat.length, boyutMB: Math.round(fotoBoyutToplam() / 1048576) };
}
setInterval(temizlik, 6 * 3600 * 1000);
temizlik();

// Basit hız sınırı (IP başına saatlik)
const sayaclar = new Map();
function hizSiniri(anahtar, sinir) {
  const saat = Math.floor(Date.now() / 3600000);
  const k = anahtar + ":" + saat;
  const n = (sayaclar.get(k) || 0) + 1;
  sayaclar.set(k, n);
  if (sayaclar.size > 50000) sayaclar.clear();
  return n <= sinir;
}

function bitkiKontrol(dosyaYolu) {
  return new Promise(resolve => {
    execFile(PYTHON, [path.join(__dirname, "bitki-kontrol.py"), dosyaYolu],
      { timeout: 30000 }, (hata, stdout) => {
        if (hata) return resolve({ bitki: true, hata: true }); // denetleyici çökerse gönderimi engelleme
        try { resolve(JSON.parse(stdout.trim())); }
        catch { resolve({ bitki: true, hata: true }); }
      });
  });
}

function dosyaSha256(yol) {
  return new Promise((resolve, reject) => {
    const ozet = crypto.createHash("sha256");
    const akis = fs.createReadStream(yol);
    akis.on("data", d => ozet.update(d));
    akis.on("end", () => resolve(ozet.digest("hex")));
    akis.on("error", reject);
  });
}

// ---- Metadata doğrulama (2026-08-26): geçersiz alanlar isteği reddetmez, null/boş kaydedilir ----
function konumDogrula(enlemHam, boylamHam) {
  if (enlemHam === undefined || enlemHam === null || enlemHam === "" ||
      boylamHam === undefined || boylamHam === null || boylamHam === "")
    return { enlem: null, boylam: null };
  const enlem = Number(enlemHam), boylam = Number(boylamHam);
  if (!Number.isFinite(enlem) || !Number.isFinite(boylam) ||
      enlem < -90 || enlem > 90 || boylam < -180 || boylam > 180)
    return { enlem: null, boylam: null };
  return { enlem, boylam };
}

function ilDogrula(ilHam) {
  const il = String(ilHam || "").trim().slice(0, 40);
  return TURKIYE_ILLERI.has(il) ? il : null;
}

function modelTahminiDogrula(tahminHam) {
  const tahmin = String(tahminHam || "").trim().slice(0, 120);
  return MODEL_SINIFLARI.has(tahmin) ? tahmin : null;
}

// ---- Uygulamadan gönderim ----
app.post("/api/vaka", depo.single("foto"), async (req, res) => {
  if (!req.file) return res.status(400).json({ hata: "foto gerekli" });
  // YOLO uzantısız dosyayı okumuyor; geçici dosyaya .jpg uzantısı ver
  const jpgYol = req.file.path + ".jpg";
  fs.renameSync(req.file.path, jpgYol);
  req.file.path = jpgYol;
  const iptal = sebep => { fs.unlink(req.file.path, () => {}); return sebep; };
  if (!hizSiniri("yukleme:" + gercekIp(req), 20))
    return res.status(429).json(iptal({ hata: "saatlik gönderim sınırına ulaşıldı, sonra deneyin" }));
  const b = req.body || {};
  if (!b.bitki || !URUNLER.hasOwnProperty(b.bitki))
    return res.status(400).json(iptal({ hata: "ürün türü zorunlu", urunler: Object.keys(URUNLER) }));

  // İdempotent yeniden gönderim: istemci aynı vaka_uuid'i tekrar yollarsa aynı başarı yanıtı döner.
  const vakaUuid = b.vaka_uuid ? (String(b.vaka_uuid).trim().slice(0, 64) || null) : null;
  if (vakaUuid) {
    const mevcutUuid = db.prepare("SELECT id FROM vaka WHERE vaka_uuid=?").get(vakaUuid);
    if (mevcutUuid) { fs.unlink(req.file.path, () => {}); return res.json({ ok: true, id: mevcutUuid.id }); }
  }

  // Mükerrer fotoğraf koruması: aynı özet son 48 saatte varsa yeni kayıt açmadan aynı vakayı dön.
  let sha256 = null;
  try { sha256 = await dosyaSha256(req.file.path); } catch {}
  if (sha256) {
    const esik48s = Date.now() - 48 * 3600 * 1000;
    const mevcutSha = db.prepare("SELECT id FROM vaka WHERE foto_sha256=? AND olusturma>?").get(sha256, esik48s);
    if (mevcutSha) { fs.unlink(req.file.path, () => {}); return res.json({ ok: true, id: mevcutSha.id }); }
  }

  if (fotoBoyutToplam() > KOTA_BAYT) {
    temizlik();
    if (fotoBoyutToplam() > KOTA_BAYT)
      return res.status(507).json(iptal({ hata: "depolama dolu, gönderiminiz şu an alınamıyor" }));
  }
  const kontrol = await bitkiKontrol(req.file.path);
  if (!kontrol.bitki)
    return res.status(422).json(iptal({ hata: "fotoğrafta bitki görülemedi", kontrol }));
  let ad;
  try { ad = await sikistirVeKaydet(req.file.path); }
  catch { return res.status(400).json(iptal({ hata: "görüntü işlenemedi" })); }
  const { enlem, boylam } = konumDogrula(b.enlem, b.boylam);
  const guven = Number.isFinite(Number(b.model_guven)) ? Number(b.model_guven) : null;
  const id = crypto.randomUUID();
  try {
    db.prepare(`INSERT INTO vaka (id, foto, olusturma, enlem, boylam, il, model_tahmini, model_guven, bitki, foto_sha256, vaka_uuid)
                VALUES (?,?,?,?,?,?,?,?,?,?,?)`)
      .run(id, ad, Date.now(), enlem, boylam,
           ilDogrula(b.il), modelTahminiDogrula(b.model_tahmini), guven, b.bitki, sha256, vakaUuid);
  } catch (hata) {
    // eşzamanlı aynı vaka_uuid yarışı: kayıtlıyı bulup idempotent dön, değilse hatayı yükselt
    const mevcutUuid = vakaUuid && db.prepare("SELECT id FROM vaka WHERE vaka_uuid=?").get(vakaUuid);
    if (mevcutUuid) return res.json({ ok: true, id: mevcutUuid.id });
    throw hata;
  }
  res.json({ ok: true, id });
});

app.get("/api/urunler", (_req, res) => res.json({ urunler: URUNLER, ortak: ORTAK_SECENEK }));

// ---- Oylama yardımcıları ----
function ozet(vakaId, asama) {
  const oylar = db.prepare("SELECT teshis, COUNT(*) n FROM oy WHERE vaka_id=? AND asama=? GROUP BY teshis ORDER BY n DESC").all(vakaId, asama);
  return { oylar, toplam: oylar.reduce((s, o) => s + o.n, 0) };
}

// Eski satırlarda ip_ozet NULL'dur; hepsi tek bir "eski" IP grubu sayılır ki
// göç öncesi kesinleşmiş/oylanmış vakalar geriye dönük olarak bozulmasın.
function farkliIpSayisi(vakaId, asama) {
  return db.prepare(
    "SELECT COUNT(DISTINCT COALESCE(ip_ozet, '_eski')) c FROM oy WHERE vaka_id=? AND asama=?"
  ).get(vakaId, asama).c;
}

function asama1Kontrol(vakaId) {
  const { oylar, toplam } = ozet(vakaId, 1);
  if (!oylar.length) return;
  const lider = oylar[0];
  if (lider.n >= ESIK1 && lider.n / toplam >= ORAN1 &&
      !["diğer", "emin değilim"].includes(lider.teshis) &&
      farkliIpSayisi(vakaId, 1) >= IP_CESITLILIK_ESIGI) {
    db.prepare("UPDATE vaka SET durum='dogrulamada', aday=? WHERE id=? AND durum='oylamada'")
      .run(lider.teshis, vakaId);
  }
}

function asama2Kontrol(vakaId) {
  const { oylar, toplam } = ozet(vakaId, 2);
  if (toplam < ESIK2) return;
  const onay = oylar.find(o => o.teshis === "onay");
  if (onay && onay.n / toplam >= ORAN2) {
    if (farkliIpSayisi(vakaId, 2) < IP_CESITLILIK_ESIGI) return;
    const v = db.prepare("SELECT aday FROM vaka WHERE id=?").get(vakaId);
    db.prepare("UPDATE vaka SET durum='kesin', sonuc=? WHERE id=? AND durum='dogrulamada'")
      .run(v.aday, vakaId);
  } else if (toplam - (onay ? onay.n : 0) >= ESIK2) {
    // çoğunluk reddetti: 1. aşamaya geri döndür, 2. aşama oylarını temizle
    db.prepare("UPDATE vaka SET durum='oylamada', aday=NULL WHERE id=?").run(vakaId);
    db.prepare("DELETE FROM oy WHERE vaka_id=? AND asama=2").run(vakaId);
  }
}

function kimlik(req, verilen) {
  return (verilen && String(verilen).slice(0, 64)) ||
    crypto.createHash("sha256").update(gercekIp(req) + (req.headers["user-agent"] || "")).digest("hex").slice(0, 16);
}

function ipOzet(req) {
  return crypto.createHash("sha256").update(gercekIp(req)).digest("hex").slice(0, 16);
}

// Aynı vaka+aşamaya aynı IP'den VAKA_ASAMA_IP_OY_SINIRI'ndan fazla oy verilemez.
function ipOySiniriAsildi(vakaId, asama, ipo) {
  const n = db.prepare("SELECT COUNT(*) n FROM oy WHERE vaka_id=? AND asama=? AND ip_ozet=?")
    .get(vakaId, asama, ipo).n;
  return n >= VAKA_ASAMA_IP_OY_SINIRI;
}

// IP başına günlük toplam oy sınırı (iki aşama toplamı).
function gunlukIpSiniriAsildi(ipo) {
  const esik = Date.now() - 24 * 3600 * 1000;
  const n = db.prepare("SELECT COUNT(*) n FROM oy WHERE ip_ozet=? AND zaman>?").get(ipo, esik).n;
  return n >= GUNLUK_IP_OY_SINIRI;
}

// 1. aşama oyu (çoktan seçmeli; ürün listesi + ortak seçenekler dışı reddedilir)
app.post("/api/vaka/:id/oy", (req, res) => {
  if (!hizSiniri("oy:" + gercekIp(req), 60))
    return res.status(429).json({ hata: "saatlik oy sınırına ulaşıldı" });
  const { teshis, oylayan } = req.body || {};
  const vaka = db.prepare("SELECT id, durum, bitki FROM vaka WHERE id=?").get(req.params.id);
  if (!vaka) return res.status(404).json({ hata: "vaka yok" });
  if (vaka.durum !== "oylamada") return res.status(409).json({ hata: "bu vaka bu aşamada oylanmıyor" });
  const gecerli = [...(URUNLER[vaka.bitki] || []), ...ORTAK_SECENEK];
  const t = (teshis || "").trim().toLocaleLowerCase("tr-TR");
  if (!gecerli.includes(t)) return res.status(400).json({ hata: "geçersiz seçenek", secenekler: gecerli });
  const ipo = ipOzet(req);
  if (gunlukIpSiniriAsildi(ipo)) return res.status(429).json({ hata: "günlük oy sınırına ulaşıldı" });
  if (ipOySiniriAsildi(vaka.id, 1, ipo)) return res.status(409).json({ hata: "bu vakaya zaten oy verdiniz" });
  try {
    db.prepare("INSERT INTO oy (vaka_id, asama, teshis, oylayan, zaman, ip_ozet) VALUES (?,1,?,?,?,?)")
      .run(vaka.id, t, kimlik(req, oylayan), Date.now(), ipo);
  } catch { return res.status(409).json({ hata: "bu vakaya zaten oy verdiniz" }); }
  asama1Kontrol(vaka.id);
  const v = db.prepare("SELECT durum, aday FROM vaka WHERE id=?").get(vaka.id);
  res.json({ ok: true, ...ozet(vaka.id, 1), durum: v.durum, aday: v.aday });
});

// 2. aşama onay testi: {karar:"onay"} ya da {karar:"hayir", alternatif:"..."}
app.post("/api/vaka/:id/dogrula", (req, res) => {
  if (!hizSiniri("oy:" + gercekIp(req), 60))
    return res.status(429).json({ hata: "saatlik oy sınırına ulaşıldı" });
  const { karar, alternatif, oylayan } = req.body || {};
  const vaka = db.prepare("SELECT id, durum, bitki, aday FROM vaka WHERE id=?").get(req.params.id);
  if (!vaka) return res.status(404).json({ hata: "vaka yok" });
  if (vaka.durum !== "dogrulamada") return res.status(409).json({ hata: "bu vaka doğrulama aşamasında değil" });
  let oyDeger;
  if (karar === "onay") oyDeger = "onay";
  else if (karar === "hayir") oyDeger = "hayir:" + (String(alternatif || "").trim().toLocaleLowerCase("tr-TR").slice(0, 60) || "belirsiz");
  else return res.status(400).json({ hata: "karar 'onay' ya da 'hayir' olmalı" });
  const ipo = ipOzet(req);
  if (gunlukIpSiniriAsildi(ipo)) return res.status(429).json({ hata: "günlük oy sınırına ulaşıldı" });
  if (ipOySiniriAsildi(vaka.id, 2, ipo)) return res.status(409).json({ hata: "bu vakayı zaten değerlendirdiniz" });
  try {
    db.prepare("INSERT INTO oy (vaka_id, asama, teshis, oylayan, zaman, ip_ozet) VALUES (?,2,?,?,?,?)")
      .run(vaka.id, oyDeger, kimlik(req, oylayan), Date.now(), ipo);
  } catch { return res.status(409).json({ hata: "bu vakayı zaten değerlendirdiniz" }); }
  asama2Kontrol(vaka.id);
  const v = db.prepare("SELECT durum, sonuc FROM vaka WHERE id=?").get(vaka.id);
  res.json({ ok: true, ...ozet(vaka.id, 2), durum: v.durum, sonuc: v.sonuc });
});

// ---- Listeler ----
app.get("/api/vakalar", (req, res) => {
  const durum = ["oylamada", "dogrulamada", "kesin"].includes(req.query.durum) ? req.query.durum : "oylamada";
  const rows = db.prepare("SELECT * FROM vaka WHERE durum=? ORDER BY olusturma DESC LIMIT 200").all(durum);
  res.json(rows.map(r => ({ ...r,
    asama1: ozet(r.id, 1), asama2: ozet(r.id, 2),
    secenekler: [...(URUNLER[r.bitki] || []), ...ORTAK_SECENEK] })));
});

// ---- Harita ----
app.get("/api/harita/noktalar", (_req, res) => {
  const rows = db.prepare(`SELECT id, enlem, boylam, il, bitki,
      COALESCE(sonuc, aday, model_tahmini) teshis, model_guven, durum, olusturma
      FROM vaka WHERE enlem IS NOT NULL AND boylam IS NOT NULL
      AND COALESCE(sonuc, aday, model_tahmini) IS NOT NULL AND durum != 'reddedildi'
      ORDER BY olusturma DESC LIMIT 2000`).all();
  res.json(rows);
});

// Yalnız aday (dogrulamada) ve kesin vakaları sayar; ham model_tahmini (oylamada) dahil edilmez.
app.get("/api/harita/iller", (_req, res) => {
  const rows = db.prepare(`SELECT il, bitki, COALESCE(sonuc, aday) teshis, COUNT(*) n
      FROM vaka WHERE il IS NOT NULL AND durum IN ('dogrulamada', 'kesin')
      GROUP BY il, bitki, teshis`).all();
  const iller = {};
  for (const r of rows) {
    iller[r.il] = iller[r.il] || { toplam: 0, teshisler: [] };
    iller[r.il].toplam += r.n;
    iller[r.il].teshisler.push({ teshis: (r.bitki ? r.bitki + " " : "") + r.teshis, n: r.n });
  }
  for (const il of Object.values(iller)) {
    il.teshisler.sort((a, b) => b.n - a.n);
    il.teshisler = il.teshisler.slice(0, 5).map(t => ({ ...t, yuzde: Math.round(100 * t.n / il.toplam) }));
  }
  res.json(iller);
});

app.get("/api/egitim-verisi", (_req, res) => {
  res.json(db.prepare("SELECT id, foto, bitki, sonuc, il, olusturma FROM vaka WHERE durum='kesin'").all());
});

// ---- Bildir (şikayet) ----
const SIKAYET_SEBEPLERI = ["bitki değil / alakasız", "uygunsuz içerik", "yanlış teşhis kesinleşmiş",
                           "kişisel bilgi içeriyor", "tekrar / kopya", "diğer"];
app.get("/api/sikayet-sebepleri", (_req, res) => res.json(SIKAYET_SEBEPLERI));

app.post("/api/vaka/:id/bildir", (req, res) => {
  if (!hizSiniri("bildir:" + gercekIp(req), 20))
    return res.status(429).json({ hata: "saatlik bildirim sınırına ulaşıldı" });
  const vaka = db.prepare("SELECT id FROM vaka WHERE id=?").get(req.params.id);
  if (!vaka) return res.status(404).json({ hata: "vaka yok" });
  const { sebep, detay, bildiren } = req.body || {};
  if (!sebep || !SIKAYET_SEBEPLERI.includes(sebep))
    return res.status(400).json({ hata: "geçersiz sebep", sebepler: SIKAYET_SEBEPLERI });
  db.prepare("INSERT INTO sikayet (vaka_id, sebep, detay, bildiren, zaman) VALUES (?,?,?,?,?)")
    .run(vaka.id, sebep, (detay || "").slice(0, 500), (bildiren || "").slice(0, 64), Date.now());
  res.json({ ok: true });
});

// ---- Yönetim paneli API (anahtar korumalı) ----
const YONETIM_ANAHTAR = process.env.YONETIM_ANAHTAR || "";
// Zamanlama-güvenli karşılaştırma + kaba kuvvet freni (IP başına saatte 10 hatalı deneme)
function anahtarDogru(verilen) {
  if (!YONETIM_ANAHTAR || typeof verilen !== "string") return false;
  const a = Buffer.from(verilen), b = Buffer.from(YONETIM_ANAHTAR);
  return a.length === b.length && crypto.timingSafeEqual(a, b);
}
function yetkili(req, res, next) {
  // yalnız HATALI denemeler sayılır; doğru anahtarla çalışan panel sınıra takılmaz
  const saat = Math.floor(Date.now() / 3600000);
  const k = "yonetim-hata:" + gercekIp(req) + ":" + saat;
  if ((sayaclar.get(k) || 0) >= 10)
    return res.status(429).json({ hata: "çok fazla hatalı deneme, bir saat bekleyin" });
  if (!anahtarDogru(req.headers["x-yonetim-anahtar"])) {
    sayaclar.set(k, (sayaclar.get(k) || 0) + 1);
    return res.status(401).json({ hata: "yetkisiz" });
  }
  next();
}

app.get("/api/yonetim/ozet", yetkili, (_req, res) => {
  const say = q => db.prepare(q).get().n;
  res.json({
    acikSikayet: say("SELECT COUNT(*) n FROM sikayet WHERE durum='acik'"),
    oylamada: say("SELECT COUNT(*) n FROM vaka WHERE durum='oylamada'"),
    dogrulamada: say("SELECT COUNT(*) n FROM vaka WHERE durum='dogrulamada'"),
    kesin: say("SELECT COUNT(*) n FROM vaka WHERE durum='kesin'"),
    depoMB: Math.round(fotoBoyutToplam() / 1048576),
  });
});

app.get("/api/yonetim/sikayetler", yetkili, (_req, res) => {
  const rows = db.prepare(`SELECT s.*, v.foto, v.bitki, v.il, v.durum vakaDurum,
      COALESCE(v.sonuc, v.aday, v.model_tahmini) teshis
      FROM sikayet s LEFT JOIN vaka v ON v.id = s.vaka_id
      WHERE s.durum='acik' ORDER BY s.zaman DESC LIMIT 300`).all();
  res.json(rows);
});

app.get("/api/yonetim/vakalar", yetkili, (req, res) => {
  const rows = db.prepare("SELECT * FROM vaka ORDER BY olusturma DESC LIMIT 500").all();
  res.json(rows);
});

// Vakayı tamamen sil (foto + oylar + ilgili şikayetler kapatılır)
app.delete("/api/yonetim/vaka/:id", yetkili, (req, res) => {
  const v = db.prepare("SELECT foto FROM vaka WHERE id=?").get(req.params.id);
  if (!v) return res.status(404).json({ hata: "vaka yok" });
  fotoSil(v.foto);
  db.prepare("DELETE FROM oy WHERE vaka_id=?").run(req.params.id);
  db.prepare("UPDATE sikayet SET durum='cozuldu' WHERE vaka_id=?").run(req.params.id);
  db.prepare("DELETE FROM vaka WHERE id=?").run(req.params.id);
  res.json({ ok: true });
});

// Şikayeti işlem yapmadan kapat
app.post("/api/yonetim/sikayet/:id/kapat", yetkili, (req, res) => {
  db.prepare("UPDATE sikayet SET durum='cozuldu' WHERE id=?").run(req.params.id);
  res.json({ ok: true });
});

app.get("/api/saglik", (_req, res) => res.json({ ok: true }));

app.get("/api/durum", (_req, res) => {
  const say = d => db.prepare("SELECT COUNT(*) n FROM vaka WHERE durum=?").get(d).n;
  res.json({
    depoMB: Math.round(fotoBoyutToplam() / 1048576), kotaMB: 1024,
    oylamada: say("oylamada"), dogrulamada: say("dogrulamada"), kesin: say("kesin"),
  });
});

app.listen(PORT, "127.0.0.1", () => console.log("Tarım Doktoru sunucusu:", PORT));
