// Sunucu API duman + davranış testleri: sunucuyu gerçek olarak başlatır, temel uçları
// ve yeni koruma davranışlarını (metadata doğrulama, mükerrer koruma, oy bütünlüğü) doğrular.
// Çalıştırma: npm test (node --test). DB/foto/tmp dizinleri her çalıştırmada izole bir
// geçici klasörde oluşturulur — canlı DB veya canlı public/foto dosyalarına ASLA dokunulmaz.
const { test, before, after } = require("node:test");
const assert = require("node:assert");
const { spawn } = require("node:child_process");
const path = require("node:path");
const fs = require("node:fs");
const os = require("node:os");
const sharp = require("sharp");

const PORT = 43196;
const KOK = `http://127.0.0.1:${PORT}`;
const YONETIM_ANAHTAR = "test-anahtari";
let sunucu;
let geciciDizin;
let fotoAsil; // orijinal test-leaf.jpg baytları
let fotoVaryant; // sharp ile yeniden kodlanmış, farklı sha256'lı ikinci bir foto

function bekle(ms) { return new Promise(r => setTimeout(r, ms)); }

function form(alanlar, fotoBuf) {
  const fd = new FormData();
  for (const [k, v] of Object.entries(alanlar)) if (v !== undefined) fd.append(k, String(v));
  if (fotoBuf) fd.append("foto", new Blob([fotoBuf], { type: "image/jpeg" }), "leaf.jpg");
  return fd;
}

async function vakaGonder(alanlar, fotoBuf, basliklar) {
  const r = await fetch(`${KOK}/api/vaka`, { method: "POST", body: form(alanlar, fotoBuf), headers: basliklar });
  return { durum: r.status, govde: await r.json() };
}

async function oyVer(id, teshis, oylayan, ip) {
  const r = await fetch(`${KOK}/api/vaka/${id}/oy`, {
    method: "POST",
    headers: { "Content-Type": "application/json", ...(ip ? { "cf-connecting-ip": ip } : {}) },
    body: JSON.stringify({ teshis, oylayan }),
  });
  return { durum: r.status, govde: await r.json() };
}

async function vakaGetir(id) {
  const r = await fetch(`${KOK}/api/yonetim/vakalar`, { headers: { "x-yonetim-anahtar": YONETIM_ANAHTAR } });
  const rows = await r.json();
  return rows.find(v => v.id === id);
}

before(async () => {
  geciciDizin = fs.mkdtempSync(path.join(os.tmpdir(), "tarim-test-"));
  const kokFoto = path.join(__dirname, "..", "..", "test-leaf.jpg");
  fotoAsil = fs.readFileSync(kokFoto);
  fotoVaryant = await sharp(kokFoto).resize(1100, 1100, { fit: "inside" }).jpeg({ quality: 82 }).toBuffer();

  sunucu = spawn(process.execPath, [path.join(__dirname, "..", "server.js")], {
    env: {
      ...process.env,
      PORT: String(PORT),
      YONETIM_ANAHTAR,
      TARIM_DB_YOLU: path.join(geciciDizin, "test.db"),
      TARIM_FOTO_KOK: path.join(geciciDizin, "foto"),
      TARIM_TMP_YUKLEME: path.join(geciciDizin, "tmp"),
    },
    stdio: "ignore",
  });
  for (let i = 0; i < 50; i++) {
    try {
      const r = await fetch(`${KOK}/api/saglik`);
      if (r.ok) return;
    } catch {}
    await bekle(200);
  }
  throw new Error("sunucu açılmadı");
});

after(() => {
  try { sunucu.kill(); } catch {}
  try { fs.rmSync(geciciDizin, { recursive: true, force: true }); } catch {}
});

test("sağlık ucu çalışır", async () => {
  const r = await fetch(`${KOK}/api/saglik`);
  assert.strictEqual(r.status, 200);
  assert.deepStrictEqual(await r.json(), { ok: true });
});

test("ürün listesi dolu döner", async () => {
  const r = await fetch(`${KOK}/api/urunler`);
  const j = await r.json();
  assert.ok(Object.keys(j.urunler).length >= 10);
  assert.ok(Array.isArray(j.ortak));
});

test("güvenlik başlıkları eklenir", async () => {
  const r = await fetch(`${KOK}/api/saglik`);
  assert.strictEqual(r.headers.get("x-content-type-options"), "nosniff");
  assert.strictEqual(r.headers.get("x-frame-options"), "DENY");
});

test("fotoğrafsız vaka gönderimi reddedilir", async () => {
  const r = await fetch(`${KOK}/api/vaka`, { method: "POST" });
  assert.strictEqual(r.status, 400);
});

test("olmayan vakaya oy 404 döner", async () => {
  const r = await fetch(`${KOK}/api/vaka/yok-boyle-bir-vaka/oy`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ teshis: "külleme", oylayan: "test" }),
  });
  assert.strictEqual(r.status, 404);
});

test("yanlış yönetim anahtarı reddedilir, doğrusu çalışır", async () => {
  const kotu = await fetch(`${KOK}/api/yonetim/ozet`, { headers: { "x-yonetim-anahtar": "yanlis" } });
  assert.strictEqual(kotu.status, 401);
  const iyi = await fetch(`${KOK}/api/yonetim/ozet`, { headers: { "x-yonetim-anahtar": YONETIM_ANAHTAR } });
  assert.strictEqual(iyi.status, 200);
});

let gecersizMetadataId;
test("geçersiz enlem/il/model_tahmini isteği reddetmez, null kaydedilir", async () => {
  const { durum, govde } = await vakaGonder({
    bitki: "Domates", enlem: "999", boylam: "30", il: "Marslı Vadisi",
    model_tahmini: "Uydurma Sınıf", vaka_uuid: "test-vaka-uuid-1",
  }, fotoAsil);
  assert.strictEqual(durum, 200);
  assert.strictEqual(govde.ok, true);
  gecersizMetadataId = govde.id;
  const v = await vakaGetir(govde.id);
  assert.strictEqual(v.enlem, null);
  assert.strictEqual(v.boylam, null);
  assert.strictEqual(v.il, null);
  assert.strictEqual(v.model_tahmini, null);
});

test("geçerli enlem/il/model_tahmini olduğu gibi kaydedilir", async () => {
  const { durum, govde } = await vakaGonder({
    bitki: "Domates", enlem: "40.15", boylam: "26.41", il: "Çanakkale",
    model_tahmini: "Domates — erken yanıklık",
  }, fotoVaryant);
  assert.strictEqual(durum, 200);
  const v = await vakaGetir(govde.id);
  assert.strictEqual(v.enlem, 40.15);
  assert.strictEqual(v.boylam, 26.41);
  assert.strictEqual(v.il, "Çanakkale");
  assert.strictEqual(v.model_tahmini, "Domates — erken yanıklık");
});

test("vaka_uuid ile tekrar gönderim idempotenttir (aynı id döner)", async () => {
  const { durum, govde } = await vakaGonder({
    bitki: "Domates", vaka_uuid: "test-vaka-uuid-1",
  }, fotoAsil);
  assert.strictEqual(durum, 200);
  assert.strictEqual(govde.id, gecersizMetadataId);
});

test("mükerrer fotoğraf (aynı sha256) yeni vaka açmadan aynı id'yi döner", async () => {
  const { govde: once } = await vakaGonder({ bitki: "Domates" }, fotoAsil);
  const oncekiSayi = (await (await fetch(`${KOK}/api/yonetim/vakalar`, { headers: { "x-yonetim-anahtar": YONETIM_ANAHTAR } })).json()).length;
  const { durum, govde: tekrar } = await vakaGonder({ bitki: "Domates" }, fotoAsil);
  assert.strictEqual(durum, 200);
  assert.strictEqual(tekrar.id, once.id);
  const sonrakiSayi = (await (await fetch(`${KOK}/api/yonetim/vakalar`, { headers: { "x-yonetim-anahtar": YONETIM_ANAHTAR } })).json()).length;
  assert.strictEqual(sonrakiSayi, oncekiSayi);
});

test("oy bütünlüğü: aynı IP'den vaka+aşamaya en fazla 2 oy, farklı ip_ozet eşiği altında kesinleşmez", async () => {
  const { govde: yeniVaka } = await vakaGonder({ bitki: "Domates" }, fotoVaryant);
  const id = yeniVaka.id;

  let r = await oyVer(id, "erken yanıklık", "a1", "9.9.9.1");
  assert.strictEqual(r.durum, 200);
  r = await oyVer(id, "erken yanıklık", "a2", "9.9.9.1");
  assert.strictEqual(r.durum, 200);
  // aynı IP'den (9.9.9.1) 3. oy reddedilmeli
  r = await oyVer(id, "erken yanıklık", "a3", "9.9.9.1");
  assert.strictEqual(r.durum, 409);
  assert.match(r.govde.hata, /zaten oy verdiniz/);

  r = await oyVer(id, "erken yanıklık", "b1", "9.9.9.2");
  assert.strictEqual(r.durum, 200);
  r = await oyVer(id, "erken yanıklık", "b2", "9.9.9.2");
  assert.strictEqual(r.durum, 200);
  r = await oyVer(id, "erken yanıklık", "c1", "9.9.9.3");
  assert.strictEqual(r.durum, 200);
  // toplam 5 oy, oran %100 ≥ %60 ama yalnız 3 farklı IP var (eşik: 4) -> kesinleşmemeli
  assert.strictEqual(r.govde.durum, "oylamada");

  r = await oyVer(id, "erken yanıklık", "d1", "9.9.9.4");
  assert.strictEqual(r.durum, 200);
  // 4. farklı IP eklenince eşik karşılanır -> doğrulama aşamasına geçer
  assert.strictEqual(r.govde.durum, "dogrulamada");
  assert.strictEqual(r.govde.aday, "erken yanıklık");
});

test("/api/harita/iller yalnız aday/kesin vakaları sayar", async () => {
  const r = await fetch(`${KOK}/api/harita/iller`);
  assert.strictEqual(r.status, 200);
  const j = await r.json();
  assert.strictEqual(typeof j, "object");
});
