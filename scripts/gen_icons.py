"""Tạo icon app (Android, iOS, web) và icon landing từ ảnh gốc.

Ảnh gốc `mobile/assets/icon/icon_app.png` là ảnh minh hoạ: ô vuông bo góc có bóng
trên nền xám. Không dùng thẳng được (hệ điều hành tự bo góc, sẽ thành "icon trong
icon"), nên script tách phần nét vẽ trong ô rồi đặt lên nền kem đồng màu.

Chạy (Python có Pillow, vd server/.venv):
    python scripts/gen_icons.py
"""

from __future__ import annotations

import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
MOBILE = ROOT / "mobile"
SOURCE = MOBILE / "assets/icon/icon_app.png"

# Vùng chứa nét vẽ trong ảnh gốc 1024px (đo từ ảnh, chừa lề 15px).
ART_BOX = (286, 269, 736, 755)
# Màu nền icon.
CREAM = (251, 248, 244)
CREAM_HEX = "#FBF8F4"


def extract_art() -> Image.Image:
    """Trả về ảnh "độ đậm" RGB của nét vẽ: 255 = nền, càng thấp càng đậm."""
    src = Image.open(SOURCE).convert("RGB").crop(ART_BOX)
    a = np.asarray(src, dtype=np.float64)
    h, w, _ = a.shape
    # Ô trong ảnh gốc có bóng đổ nhạt (tối dần về góc phải dưới). Ước lượng nền
    # bằng mặt cong bậc 2 khớp với các điểm sáng, gần như không màu, rồi chia cho nó.
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    is_bg = (a.min(axis=2) > 222) & ((r - g) < 12) & ((a.max(axis=2) - a.min(axis=2)) < 22)
    yy, xx = np.mgrid[0:h, 0:w]
    xn, yn = xx / w, yy / h
    basis = np.stack([np.ones_like(xn), xn, yn, xn * xn, yn * yn, xn * yn], axis=-1)
    model = np.empty_like(a)
    for c in range(3):
        coef, *_ = np.linalg.lstsq(basis[is_bg], a[..., c][is_bg], rcond=None)
        model[..., c] = basis @ coef
    v = np.clip(a / model, 0.0, 1.0)
    # Nhiễu rất nhạt -> nền, chuyển mềm để không lộ viền.
    m = v.min(axis=2, keepdims=True)
    t = np.clip((m - 0.955) / 0.03, 0.0, 1.0)
    v = v + (1.0 - v) * t
    return Image.fromarray(np.round(v * 255).astype(np.uint8), "RGB")


def compose(art: Image.Image, size: int, art_frac: float, bg=CREAM) -> Image.Image:
    """Đặt nét vẽ lên nền vuông `size`, cạnh dài nét vẽ chiếm `art_frac`."""
    scale = size * art_frac / max(art.size)
    a = art.resize((max(1, round(art.width * scale)), max(1, round(art.height * scale))), Image.LANCZOS)
    canvas = Image.new("RGB", (size, size), bg)
    layer = Image.new("RGB", (size, size), (255, 255, 255))
    layer.paste(a, ((size - a.width) // 2, (size - a.height) // 2))
    return ImageChops.multiply(canvas, layer)


def monochrome(art: Image.Image, size: int, art_frac: float) -> Image.Image:
    """Lớp đơn sắc (trắng + alpha) cho icon theo chủ đề Android 13."""
    gray = compose(art, size, art_frac, bg=(255, 255, 255)).convert("L")
    alpha = gray.point(lambda p: max(0, min(255, int((255 - p) * 2.2))))
    out = Image.new("RGBA", (size, size), (255, 255, 255, 0))
    out.putalpha(alpha)
    return out


def rounded(img: Image.Image, radius_frac: float = 0.225) -> Image.Image:
    size = img.width
    mask = Image.new("L", (size * 4, size * 4), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, size * 4 - 1, size * 4 - 1), radius=int(size * 4 * radius_frac), fill=255)
    mask = mask.resize((size, size), Image.LANCZOS)
    out = img.convert("RGBA")
    out.putalpha(mask)
    return out


def main() -> None:
    art = extract_art()
    # Ảnh đủ lớn để thu nhỏ đẹp ở mọi kích thước.
    master = compose(art, 1024, 0.62)  # iOS, web, legacy: lề vừa phải
    master.save(MOBILE / "assets/icon/app_icon.png")
    # Logo dùng trong giao diện app (màn chào mừng, Về ứng dụng).
    rounded(compose(art, 256, 0.86)).save(MOBILE / "assets/icon/logo.png")

    # ---- Android ----
    res = MOBILE / "android/app/src/main/res"
    legacy = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    adaptive = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}
    for d, s in legacy.items():
        rounded(master.resize((s, s), Image.LANCZOS)).save(res / f"mipmap-{d}/ic_launcher.png")
    # Lớp trước của icon thích ứng: nét vẽ nằm trong vùng an toàn (đường tròn 66/108).
    fg = compose(art, 1024, 0.50)
    mono = monochrome(art, 1024, 0.50)
    for d, s in adaptive.items():
        fg.resize((s, s), Image.LANCZOS).save(res / f"mipmap-{d}/ic_launcher_foreground.png")
        mono.resize((s, s), Image.LANCZOS).save(res / f"mipmap-{d}/ic_launcher_monochrome.png")
    anydpi = res / "mipmap-anydpi-v26"
    anydpi.mkdir(exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
        '    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />\n'
        "</adaptive-icon>\n",
        encoding="utf-8",
    )
    (res / "values/ic_launcher_background.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <color name="ic_launcher_background">{CREAM_HEX}</color>\n</resources>\n',
        encoding="utf-8",
    )

    # ---- iOS (không được có kênh alpha) ----
    appicon = MOBILE / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for img in json.loads((appicon / "Contents.json").read_text(encoding="utf-8"))["images"]:
        if "filename" not in img:
            continue
        px = round(float(img["size"].split("x")[0]) * int(img["scale"].rstrip("x")))
        master.resize((px, px), Image.LANCZOS).save(appicon / img["filename"])

    # ---- Web (flutter build web) ----
    web = MOBILE / "web"
    if web.exists():
        rounded(master.resize((32, 32), Image.LANCZOS)).save(web / "favicon.png")
        for name, s in (("Icon-192.png", 192), ("Icon-512.png", 512)):
            rounded(master.resize((s, s), Image.LANCZOS)).save(web / "icons" / name)
        for name, s in (("Icon-maskable-192.png", 192), ("Icon-maskable-512.png", 512)):
            compose(art, s, 0.50).save(web / "icons" / name)

    # ---- Landing ----
    landing = ROOT / "landing"
    # Logo đầu trang hiển thị ~36px: phóng nét vẽ to hơn để còn nhìn rõ.
    rounded(compose(art, 192, 0.86)).save(landing / "app-icon.png")
    master.resize((180, 180), Image.LANCZOS).save(landing / "apple-touch-icon.png")
    rounded(compose(art, 256, 0.80).resize((48, 48), Image.LANCZOS)).save(landing / "favicon.png")
    print("Da tao icon: Android, iOS, web, landing")


if __name__ == "__main__":
    main()
