# -*- coding: utf-8 -*-
import random
import shutil
from pathlib import Path

import yaml
from ultralytics import YOLO

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "veri" / "plantwild_v2"
OUT = ROOT / "veri" / "hazir"
BEST = Path(str(Path(__file__).resolve().parent.parent / "model" / "best.pt"))

# Taban modeldeki 27 sinif - id sirasi best.pt'den okundu, KORUNUYOR (id 0-26)
OLD_CLASSES = [
    'Apple Scab Leaf', 'Apple leaf', 'Apple rust leaf', 'Bell_pepper leaf spot',
    'Bell_pepper leaf', 'Blueberry leaf', 'Cherry leaf', 'Corn Gray leaf spot',
    'Corn leaf blight', 'Corn rust leaf', 'Peach leaf', 'Potato leaf late blight',
    'Potato leaf', 'Raspberry leaf', 'Soyabean leaf', 'Squash Powdery mildew leaf',
    'Strawberry leaf', 'Tomato Early blight leaf', 'Tomato Septoria leaf spot',
    'Tomato leaf bacterial spot', 'Tomato leaf late blight', 'Tomato leaf mosaic virus',
    'Tomato leaf yellow virus', 'Tomato leaf', 'Tomato mold leaf', 'grape leaf black rot',
    'grape leaf',
]

# Turkiye'de yetistirilen urunler - PlantWild_v2 klasor adi bu on eklerden biriyle
# basliyorsa TUTULUR (domates/patates/uzum/elma/biber/misir/bugday/kabak/cilek/
# seftali/kiraz/sogan/salatalik/narenciye); cassava/mango/guava/coffee/banana ve
# listede olmayan diger urunler (fasulye, lahana, havuc, marul, ahududu, pirinc,
# soya, tutun, vb.) elenir.
TR_KEEP_PREFIXES = [
    'apple', 'bell pepper', 'cherry', 'citrus', 'corn', 'cucumber', 'grape',
    'grapevine', 'peach', 'potato', 'squash', 'strawberry', 'tomato', 'wheat',
    'zucchini',
]


def tutulsun_mu(klasor_adi):
    ad = klasor_adi.lower()
    return any(ad.startswith(on_ek) for on_ek in TR_KEEP_PREFIXES)


def main():
    yeni_klasorler = sorted(
        d for d in SRC.iterdir() if d.is_dir() and tutulsun_mu(d.name)
    )
    yeni_isimler = [d.name for d in yeni_klasorler]
    tum_isimler = OLD_CLASSES + yeni_isimler
    print(
        f"Eski sinif: {len(OLD_CLASSES)}, yeni sinif: {len(yeni_isimler)}, "
        f"toplam: {len(tum_isimler)}",
        flush=True,
    )

    for split in ("train", "val"):
        (OUT / split / "images").mkdir(parents=True, exist_ok=True)
        (OUT / split / "labels").mkdir(parents=True, exist_ok=True)

    model = YOLO(str(BEST))
    random.seed(42)

    toplam = 0
    for idx, klasor in enumerate(yeni_klasorler):
        cls_id = len(OLD_CLASSES) + idx
        imgs = sorted(
            p for p in klasor.iterdir() if p.suffix.lower() in (".jpg", ".jpeg", ".png")
        )
        random.shuffle(imgs)
        n_val = max(1, int(len(imgs) * 0.1)) if len(imgs) > 1 else 0
        val_set = set(imgs[:n_val])

        paths = [str(p) for p in imgs]
        sonuclar = model.predict(
            paths, conf=0.2, device="mps", verbose=False, stream=True
        ) if paths else []

        for img_path, res in zip(imgs, sonuclar):
            split = "val" if img_path in val_set else "train"
            kutu = [0.5, 0.5, 0.9, 0.9]
            if res is not None and len(res.boxes) > 0:
                en_iyi = max(res.boxes, key=lambda b: float(b.conf[0]))
                kutu = en_iyi.xywhn[0].tolist()

            hedef_ad = f"pw_{cls_id}_{img_path.stem}{img_path.suffix.lower()}"
            shutil.copy2(img_path, OUT / split / "images" / hedef_ad)
            etiket = OUT / split / "labels" / f"pw_{cls_id}_{img_path.stem}.txt"
            with open(etiket, "w") as f:
                f.write(
                    f"{cls_id} {kutu[0]:.6f} {kutu[1]:.6f} {kutu[2]:.6f} {kutu[3]:.6f}\n"
                )
            toplam += 1

        print(
            f"[{idx + 1}/{len(yeni_klasorler)}] {klasor.name} -> {len(imgs)} "
            f"gorsel islendi (id={cls_id})",
            flush=True,
        )

    data_yaml = {
        "path": str(OUT),
        "train": "train/images",
        "val": "val/images",
        "nc": len(tum_isimler),
        "names": tum_isimler,
    }
    with open(ROOT / "data.yaml", "w", encoding="utf-8") as f:
        yaml.safe_dump(data_yaml, f, allow_unicode=True, sort_keys=False)

    print(f"HAZIRLIK-TAMAM toplam={toplam} siniflar={len(tum_isimler)}", flush=True)


if __name__ == "__main__":
    main()
