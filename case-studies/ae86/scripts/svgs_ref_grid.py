import os
from PIL import Image, ImageDraw
import numpy as np

ART = r"C:\Users\LENOVO\.gemini\antigravity\brain\556e02f3-b977-447e-ad2e-0f00e381b9af"
OUT = os.path.join(ART, "scratch")
os.makedirs(OUT, exist_ok=True)

REFS = {
    "front": os.path.join(ART, "ae86_studio_front_view_1796773194568.jpg"),
    "side":  os.path.join(ART, "ae86_studio_side_nose_left_1796773210623.jpg"),
    "rear":  os.path.join(ART, "ae86_studio_rear_view_1796773338089.jpg"),
    "top":   os.path.join(ART, "ae86_studio_top_view_1796773231391.jpg"),
}

def car_mask(arr):
    r, g, b = arr[:,:,0].astype(int), arr[:,:,1].astype(int), arr[:,:,2].astype(int)
    # Green screen is high G relative to R and B
    is_green = (g > 90) & ((g - r) > 30) & ((g - b) > 25)
    return ~is_green

def analyze_view(name, path):
    im = Image.open(path).convert("RGB")
    arr = np.array(im)
    mask = car_mask(arr)
    ys, xs = np.where(mask)
    x0, x1 = int(xs.min()), int(xs.max())
    y0, y1 = int(ys.min()), int(ys.max())
    w, h = x1 - x0, y1 - y0
    print(f"=== {name.upper()} ===")
    print(f"  BBox px: x=[{x0},{x1}] (w={w}), y=[{y0},{y1}] (h={h}), W/H = {w/h:.4f}")

    # Sample horizontal silhouette width at 10% vertical slices (from 0=top to 1=bottom)
    print("  Horizontal span by height (0=top, 1=bottom):")
    for pct in [0.02, 0.08, 0.15, 0.25, 0.35, 0.45, 0.55, 0.65, 0.75, 0.85, 0.95]:
        yy = int(y0 + pct * h)
        row_xs = np.where(mask[max(0,yy-2):min(arr.shape[0],yy+3), :])[1]
        if len(row_xs) > 0:
            rx0 = (row_xs.min() - x0) / w
            rx1 = (row_xs.max() - x0) / w
            print(f"    y={pct:.2f} (from_bot={1-pct:.2f}): x=[{rx0:.3f}, {rx1:.3f}] span={rx1-rx0:.3f}")

    # Sample vertical top/bottom silhouette along 10% horizontal slices (0=left, 1=right)
    print("  Vertical top/bot by x (0=left, 1=right):")
    for pct in [0.05, 0.12, 0.20, 0.30, 0.40, 0.50, 0.60, 0.70, 0.80, 0.88, 0.95]:
        xx = int(x0 + pct * w)
        col_ys = np.where(mask[:, max(0,xx-2):min(arr.shape[1],xx+3)])[0]
        if len(col_ys) > 0:
            ry_top = 1.0 - (col_ys.min() - y0) / h
            ry_bot = 1.0 - (col_ys.max() - y0) / h
            print(f"    x={pct:.2f}: top_from_bot={ry_top:.3f}, bot_from_bot={ry_bot:.3f}")

    # Draw fine 20x20 SVGS grid + XYZ axes + control circles on cropped car with 8% margin
    pad_x, pad_y = int(w * 0.08), int(h * 0.08)
    cx0, cy0 = max(0, x0 - pad_x), max(0, y0 - pad_y)
    cx1, cy1 = min(arr.shape[1], x1 + pad_x), min(arr.shape[0], y1 + pad_y)
    crop = im.crop((cx0, cy0, cx1, cy1))
    draw = ImageDraw.Draw(crop, "RGBA")
    ox, oy = x0 - cx0, y0 - cy0

    # 20x20 fine grid (major every 2 = 10%, minor every 1 = 5%)
    for i in range(21):
        t = i / 20.0
        gx = int(ox + t * w)
        gy = int(oy + t * h)
        col = (255, 230, 40, 190) if (i % 2 == 0) else (70, 210, 255, 110)
        lw = 2 if (i % 2 == 0) else 1
        draw.line([(gx, oy), (gx, oy + h)], fill=col, width=lw)
        draw.line([(ox, gy), (ox + w, gy)], fill=col, width=lw)

    # Bounding box + center axes
    draw.rectangle([ox, oy, ox + w, oy + h], outline=(255, 60, 200, 230), width=3)
    # Mark key silhouette control spheres (magenta dots)
    for pct in [0.05, 0.15, 0.25, 0.35, 0.50, 0.65, 0.75, 0.85, 0.95]:
        xx = int(x0 + pct * w)
        col_ys = np.where(mask[:, max(0,xx-2):min(arr.shape[1],xx+3)])[0]
        if len(col_ys) > 0:
            sy = col_ys.min() - cy0
            sx = xx - cx0
            draw.ellipse([sx-5, sy-5, sx+5, sy+5], fill=(255, 50, 220, 230), outline=(255,255,255,255))

    out_path = os.path.join(OUT, f"ref_grid_{name}.jpg")
    crop.save(out_path, quality=92)
    return out_path

for k, p in REFS.items():
    analyze_view(k, p)
print("ALL_REFS_ANALYZED")
