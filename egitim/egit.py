# Tarım Doktoru model eğitimi — kesintiye dayanıklı (kaldığı yerden devam eder)
from pathlib import Path

import torch
from ultralytics import YOLO


def cihaz_sec():
    if torch.cuda.is_available():
        return 0
    if getattr(torch.backends, "mps", None) and torch.backends.mps.is_available():
        return "mps"
    return "cpu"


ROOT = Path(__file__).resolve().parent
BEST = str(Path(__file__).resolve().parent.parent / "model" / "best.pt")
LAST = ROOT / "kosu" / "egitim" / "weights" / "last.pt"

if LAST.exists():
    print("Devam ediliyor:", LAST, flush=True)
    model = YOLO(str(LAST))
    model.train(resume=True)
else:
    print("Yeni koşu, taban:", BEST, flush=True)
    model = YOLO(BEST)
    model.train(
        data=str(ROOT / "data.yaml"),
        epochs=30, imgsz=640, batch=8, device=cihaz_sec(),
        workers=4, save_period=1, patience=0,
        project=str(ROOT / "kosu"), name="egitim", exist_ok=True,
    )

print("EGITIM-TAMAM", flush=True)
