"""Generate NovaStore launcher bitmaps with Pillow. Run from the repo root."""

from pathlib import Path

from PIL import Image, ImageDraw


INK = "#182822"
LEAF = "#D9EDB7"
ROOT = Path(__file__).resolve().parents[1]


def nova_icon(pixels):
    """Draw the same four-point nova used by the Flutter wordmark."""
    icon = Image.new("RGB", (1024, 1024), INK)
    draw = ImageDraw.Draw(icon)
    corners = [(512, 226), (798, 512), (512, 798), (226, 512)]
    controls = [(566, 458), (566, 566), (458, 566), (458, 458)]
    path = []
    for index, (start, control) in enumerate(zip(corners, controls)):
        end = corners[(index + 1) % 4]
        for step in range(33):
            t = step / 32
            path.append(tuple(round((1 - t) ** 2 * a + 2 * t * (1 - t) * b + t ** 2 * c)
                              for a, b, c in zip(start, control, end)))
    draw.polygon(path, fill=LEAF)
    return icon.resize((pixels, pixels), Image.Resampling.LANCZOS)


def main():
    res = ROOT / "android/app/src/main/res"
    for density, pixels in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        output = res / f"mipmap-{density}/ic_launcher.png"
        output.parent.mkdir(parents=True, exist_ok=True)
        nova_icon(pixels).save(output, optimize=True)
    ios = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for icon in ios.glob("*.png"):
        with Image.open(icon) as source:
            pixels = source.width
        nova_icon(pixels).save(icon, optimize=True)


if __name__ == "__main__":
    main()
