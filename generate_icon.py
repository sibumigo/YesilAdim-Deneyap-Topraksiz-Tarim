from pathlib import Path
from PIL import Image, ImageDraw


def create_app_icons() -> None:
    assets_dir = Path(__file__).resolve().parent / "assets"
    assets_dir.mkdir(parents=True, exist_ok=True)

    size = 512
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Rounded green background badge
    margin = 24
    draw.rounded_rectangle(
        [margin, margin, size - margin, size - margin],
        radius=110,
        fill=(21, 128, 61, 255),
        outline=(22, 101, 52, 255),
        width=14,
    )

    # Subtle inner highlight ring
    draw.rounded_rectangle(
        [margin + 18, margin + 18, size - margin - 18, size - margin - 18],
        radius=94,
        outline=(74, 222, 128, 90),
        width=6,
    )

    # Water droplet (bottom-right accent in cyan/sky)
    drop_points = [
        (345, 255),
        (395, 325),
        (405, 360),
        (395, 392),
        (368, 412),
        (345, 418),
        (322, 412),
        (295, 392),
        (285, 360),
        (295, 325),
    ]
    draw.polygon(drop_points, fill=(56, 189, 248, 255))
    draw.ellipse([292, 318, 398, 418], fill=(56, 189, 248, 255))
    draw.polygon([(345, 248), (392, 336), (298, 336)], fill=(56, 189, 248, 255))
    draw.ellipse([320, 344, 344, 374], fill=(224, 242, 254, 210))

    # Stylized hydroponic leaf (white / mint)
    leaf_poly = [
        (132, 342),
        (124, 258),
        (158, 174),
        (242, 120),
        (338, 114),
        (324, 206),
        (274, 286),
        (194, 332),
    ]
    draw.polygon(leaf_poly, fill=(240, 253, 244, 255))

    # Leaf central vein and stem
    draw.line([(122, 364), (296, 152)], fill=(21, 128, 61, 255), width=16)
    draw.line([(204, 266), (254, 254)], fill=(21, 128, 61, 255), width=10)
    draw.line([(238, 224), (226, 174)], fill=(21, 128, 61, 255), width=10)

    png_out = img.resize((256, 256), Image.Resampling.LANCZOS)
    png_path = assets_dir / "icon.png"
    ico_path = assets_dir / "icon.ico"

    png_out.save(png_path, format="PNG")
    img.save(
        ico_path,
        format="ICO",
        sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)],
    )
    print(f"Generated {png_path} and {ico_path}")


if __name__ == "__main__":
    create_app_icons()
