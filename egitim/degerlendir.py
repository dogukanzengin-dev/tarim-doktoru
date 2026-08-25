# -*- coding: utf-8 -*-
"""Doğrulama kümesinde görüntü düzeyi değerlendirme.

README'deki "ilk tahmin isabeti" tablosunu yeniden üretir: her doğrulama
fotoğrafı için modelin en yüksek güvenli tespiti, o fotoğrafın gerçek
sınıflarından biriyle eşleşiyor mu diye bakılır. Sınıf bazlı döküm de yazılır.

Kullanım: python3 degerlendir.py [model_yolu]  (varsayılan: kosu/egitim/weights/best.pt)
"""
import sys
from collections import defaultdict
from pathlib import Path

from ultralytics import YOLO

ROOT = Path(__file__).resolve().parent
VAL = ROOT / "veri" / "hazir" / "val"
MODEL = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "kosu" / "egitim" / "weights" / "best.pt"
ESIK = 0.25  # uygulamayla aynı güven eşiği

model = YOLO(str(MODEL))
adlar = model.names

toplam = ilk_isabet = herhangi = bos = 0
sinif_dogru = defaultdict(int)
sinif_toplam = defaultdict(int)

for img in sorted((VAL / "images").glob("*")):
    etiket = VAL / "labels" / (img.stem + ".txt")
    if not etiket.exists():
        continue
    gercek = {int(satir.split()[0]) for satir in etiket.read_text().splitlines() if satir.strip()}
    if not gercek:
        continue
    toplam += 1
    for g in gercek:
        sinif_toplam[g] += 1
    sonuc = model.predict(str(img), conf=ESIK, verbose=False)[0]
    if len(sonuc.boxes) == 0:
        bos += 1
        continue
    kutular = sorted(sonuc.boxes, key=lambda b: -float(b.conf))
    tahminler = [int(b.cls) for b in kutular]
    if tahminler[0] in gercek:
        ilk_isabet += 1
        for g in gercek:
            if g == tahminler[0]:
                sinif_dogru[g] += 1
    if any(t in gercek for t in tahminler):
        herhangi += 1

if toplam == 0:
    sys.exit("Doğrulama kümesi bulunamadı (once hazirla.py çalıştırın).")

print(f"toplam görüntü      : {toplam}")
print(f"ilk tahmin isabeti  : {ilk_isabet} (%{100 * ilk_isabet / toplam:.1f})")
print(f"herhangi bir isabet : {herhangi} (%{100 * herhangi / toplam:.1f})")
print(f"tespitsiz görüntü   : {bos} (%{100 * bos / toplam:.1f})")
print("\nSınıf bazlı ilk tahmin isabeti (destek >= 8):")
dokum = sorted(
    ((100 * sinif_dogru[k] / sinif_toplam[k], sinif_toplam[k], adlar[k])
     for k in sinif_toplam if sinif_toplam[k] >= 8),
    reverse=True,
)
for oran, destek, ad in dokum:
    print(f"  {ad:45s} %{oran:5.1f}  ({destek} görüntü)")
