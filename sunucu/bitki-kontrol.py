#!/usr/bin/env python3
# Yüklenen fotoğrafta bitki/yaprak var mı? YOLO (PlantDoc) + yeşillik payı ile karar.
import sys, json

def yesillik_orani(yol):
    from PIL import Image
    img = Image.open(yol).convert("RGB").resize((128, 128))
    p = list(img.getdata())
    yesil = sum(1 for r, g, b in p if g > 60 and g > r * 1.1 and g > b * 1.1)
    return yesil / len(p)

def yolo_bulgu(yol):
    from ultralytics import YOLO
    import os
    m = YOLO(os.path.join(os.path.dirname(__file__), "..", "model", "best.pt"))
    r = m.predict(yol, conf=0.1, verbose=False)[0]
    return len(r.boxes), float(max((float(b.conf) for b in r.boxes), default=0))

if __name__ == "__main__":
    yol = sys.argv[1]
    try:
        n, guven = yolo_bulgu(yol)
    except Exception:
        n, guven = 0, 0.0
    try:
        yesil = yesillik_orani(yol)
    except Exception:
        yesil = 0.0
    # Karar: model bir yaprak gördüyse VEYA kare ciddi oranda yeşilse kabul
    bitki = (n > 0 and guven >= 0.15) or yesil >= 0.18
    print(json.dumps({"bitki": bool(bitki), "kutu": n, "guven": round(guven, 3), "yesil": round(yesil, 3)}))
