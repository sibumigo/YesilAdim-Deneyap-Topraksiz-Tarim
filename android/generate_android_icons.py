from pathlib import Path
from PIL import Image, ImageDraw

DENSITIES = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}


def make_round_icon(src: Image.Image, size: int) -> Image.Image:
    resized = src.resize((size, size), Image.Resampling.LANCZOS).convert("RGBA")
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)
    draw.ellipse([0, 0, size - 1, size - 1], fill=255)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(resized, (0, 0), mask)
    return out


def main() -> None:
    android_dir = Path(__file__).resolve().parent
    root_dir = android_dir.parent
    src_icon = root_dir / "assets" / "icon.png"
    if not src_icon.is_file():
        raise FileNotFoundError(f"Kaynak simge bulunamadi: {src_icon}")

    base = Image.open(src_icon).convert("RGBA")
    res_dir = android_dir / "res"

    for folder, px in DENSITIES.items():
        out_dir = res_dir / folder
        out_dir.mkdir(parents=True, exist_ok=True)
        square = base.resize((px, px), Image.Resampling.LANCZOS)
        square.save(out_dir / "ic_launcher.png", format="PNG")
        round_img = make_round_icon(base, px)
        round_img.save(out_dir / "ic_launcher_round.png", format="PNG")

    print("Generated Android mipmap icons.")


if __name__ == "__main__":
    main()
