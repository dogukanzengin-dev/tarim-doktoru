// Sunucu API duman testleri: sunucuyu gerçek olarak başlatır, temel uçları
// ve koruma davranışlarını doğrular. Çalıştırma: node --test
const { test, before, after } = require("node:test");
const assert = require("node:assert");
const { spawn } = require("node:child_process");
const path = require("node:path");
const fs = require("node:fs");

const PORT = 43190;
const KOK = `http://127.0.0.1:${PORT}`;
let sunucu;

function bekle(ms) { return new Promise((r) => setTimeout(r, ms)); }

before(async () => {
  // test veritabanı temiz başlasın
  for (const f of ["tarim-doktoru.db", "tarim-doktoru.db-wal", "tarim-doktoru.db-shm"]) {
    try { fs.unlinkSync(path.join(__dirname, "..", f)); } catch {}
  }
  sunucu = spawn(process.execPath, [path.join(__dirname, "..", "server.js")], {
    env: { ...process.env, PORT: String(PORT), YONETIM_ANAHTAR: "test-anahtari" },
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

after(() => { try { sunucu.kill(); } catch {} });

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
  const kotu = await fetch(`${KOK}/api/yonetim/ozet`, {
    headers: { "x-yonetim-anahtar": "yanlis" },
  });
  assert.strictEqual(kotu.status, 401);
  const iyi = await fetch(`${KOK}/api/yonetim/ozet`, {
    headers: { "x-yonetim-anahtar": "test-anahtari" },
  });
  assert.strictEqual(iyi.status, 200);
});
