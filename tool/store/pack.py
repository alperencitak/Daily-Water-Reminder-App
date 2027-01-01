"""Puts the pictures from build/store into a folder that is ready for uploading.

    python tool/store/pack.py <folder>

Both stores refuse pictures with transparency, so they are saved without. The
smaller iPhone has the same shape as the large one.
"""
import sys
from pathlib import Path

from PIL import Image

root = Path(__file__).parents[2]
source, target = root / "build/store", Path(sys.argv[1])
languages = {"tr": "Türkçe", "en": "English"}
devices = {
    "phone": ("Android - Google Play", "Telefon", (1440, 2560)),
    "tablet": ("Android - Google Play", "Tablet", (1620, 2880)),
    "iphone-6.9": ("iOS - App Store", "iPhone 6.9 inç", (1320, 2868)),
    "iphone-6.3": ("iOS - App Store", "iPhone 6.3 inç", (1206, 2622)),
    "ipad-13": ("iOS - App Store", "iPad 13 inç", (2064, 2752)),
}


def save(picture, path, size):
    path.parent.mkdir(parents=True, exist_ok=True)
    picture = picture.convert("RGB")
    if picture.size != size:
        picture = picture.resize(size, Image.LANCZOS)
    picture.save(path, optimize=True)


for lang, language in languages.items():
    for device, (store, folder, size) in devices.items():
        kind = "ios" if store.startswith("iOS") else "android"
        found = source / kind / lang / device.replace("6.3", "6.9")
        for file in sorted(found.glob("*.png")):
            save(Image.open(file), target / store / language / folder / file.name, size)
    graphic = Image.open(source / "android" / lang / "feature-graphic.png")
    save(
        graphic,
        target / "Android - Google Play" / language / "Öne çıkan görsel 1024x500.png",
        (1024, 500),
    )

for store, size in (("Android - Google Play", 512), ("iOS - App Store", 1024)):
    icon = Image.open(root / f"store/icon-{size}.png")
    save(icon, target / store / f"Uygulama simgesi {size}.png", (size, size))
