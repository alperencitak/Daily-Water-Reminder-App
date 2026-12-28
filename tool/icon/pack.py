"""Puts the layers from build/icon into every size Android and the store need."""
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

root = Path(__file__).resolve().parents[2]
res = root / "android/app/src/main/res"
layers = {
    n: Image.open(root / f"build/icon/{n}.png").convert("RGBA")
    for n in ("background", "foreground")
}
width = layers["background"].width


def sized(image, size):
    return image.resize((size, size), Image.LANCZOS)


# Themed icons only use the shape: the glow goes, the fins stay lighter.
alpha = layers["foreground"].getchannel("A").point(
    lambda a: max(0, min(255, round((a / 255 - 0.32) / 0.5 * 255)))
)
eye = Image.new("L", alpha.size, 0)
bright = layers["foreground"].convert("L").point(lambda v: 255 if v < 62 else 0)
eye = ImageChops.multiply(bright, alpha)
monochrome = Image.new("RGBA", alpha.size, "white")
monochrome.putalpha(ImageChops.subtract(alpha, eye))

# What a launcher shows: the middle 72 of 108 dp.
whole = Image.alpha_composite(layers["background"], layers["foreground"])
edge = width // 6
visible = whole.crop((edge, edge, width - edge, width - edge))


def masked(image, radius):
    size = image.width
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, size - 1, size - 1), radius, 255)
    result = image.copy()
    result.putalpha(mask)
    return result


def save(image, folder, name, size):
    sized(image, size).save(folder / f"{name}.webp", quality=92, method=6)


for density, scale in {
    "mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4,
}.items():
    folder = res / f"mipmap-{density}"
    for name, image in {**layers, "monochrome": monochrome}.items():
        save(image, folder, f"app_icon_{name}", round(108 * scale))
    # Android 7 has no layers yet.
    save(masked(visible, visible.width * 0.22), folder, "app_icon", round(48 * scale))
    save(masked(visible, visible.width / 2), folder, "app_icon_round", round(48 * scale))

sized(visible, 512).convert("RGB").save(root / "store/icon-512.png", optimize=True)
