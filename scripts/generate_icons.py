import os
from PIL import Image, ImageDraw, ImageFont

def create_app_icon(size=512):
    # Create high-res canvas with smooth anti-aliased rendering
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # 1. Background rounded rectangle with deep indigo gradient
    radius = int(size * 0.22)
    # Base background
    draw.rounded_rectangle([(0, 0), (size, size)], radius=radius, fill=(30, 58, 138, 255))
    
    # Subtle inner gradient overlay / highlight
    inner_pad = int(size * 0.04)
    draw.rounded_rectangle(
        [(inner_pad, inner_pad), (size - inner_pad, int(size * 0.55))],
        radius=radius - inner_pad,
        fill=(59, 130, 246, 50)
    )

    # 2. Sleek Wallet / Room Shape in center
    cx, cy = size // 2, size // 2
    w_width = int(size * 0.54)
    w_height = int(size * 0.40)
    w_left = cx - w_width // 2
    w_top = cy - w_height // 2 + int(size * 0.02)
    w_radius = int(size * 0.08)

    # Shadow for wallet
    draw.rounded_rectangle(
        [(w_left + 4, w_top + 10), (w_left + w_width + 4, w_top + w_height + 10)],
        radius=w_radius,
        fill=(15, 23, 42, 100)
    )

    # Main Wallet Body (White / Pale Ivory)
    draw.rounded_rectangle(
        [(w_left, w_top), (w_left + w_width, w_top + w_height)],
        radius=w_radius,
        fill=(255, 255, 255, 255)
    )

    # Wallet Flap / Top accent bar
    flap_height = int(w_height * 0.32)
    draw.rounded_rectangle(
        [(w_left, w_top), (w_left + w_width, w_top + flap_height)],
        radius=w_radius,
        fill=(241, 245, 249, 255)
    )
    # Flap line
    draw.line(
        [(w_left, w_top + flap_height), (w_left + w_width, w_top + flap_height)],
        fill=(203, 213, 225, 255),
        width=max(2, size // 150)
    )

    # Coin / Clasp Badge on the right
    clasp_cx = w_left + w_width - int(size * 0.12)
    clasp_cy = w_top + w_height // 2
    clasp_r = int(size * 0.065)

    draw.ellipse(
        [(clasp_cx - clasp_r, clasp_cy - clasp_r), (clasp_cx + clasp_r, clasp_cy + clasp_r)],
        fill=(30, 58, 138, 255)
    )
    draw.ellipse(
        [(clasp_cx - clasp_r + 3, clasp_cy - clasp_r + 3), (clasp_cx + clasp_r - 3, clasp_cy + clasp_r - 3)],
        outline=(255, 255, 255, 220),
        width=max(2, size // 200)
    )

    # Draw Rupee symbol ₹ or sleek geometric currency motif
    # Center Rupee on left portion of wallet
    r_cx = w_left + int(w_width * 0.32)
    r_cy = w_top + int(w_height * 0.58)

    # Stroke for Rupee symbol
    stroke_w = max(4, int(size * 0.024))
    r_color = (30, 58, 138, 255)

    # Horizontal top bars
    bar_len = int(size * 0.11)
    bar_y1 = r_cy - int(size * 0.08)
    bar_y2 = r_cy - int(size * 0.035)
    draw.line([(r_cx - bar_len // 2, bar_y1), (r_cx + bar_len // 2, bar_y1)], fill=r_color, width=stroke_w)
    draw.line([(r_cx - bar_len // 2, bar_y2), (r_cx + bar_len // 2, bar_y2)], fill=r_color, width=stroke_w)

    # Vertical stem & arc
    stem_x = r_cx - bar_len // 4
    draw.line([(stem_x, bar_y1), (stem_x, r_cy + int(size * 0.01))], fill=r_color, width=stroke_w)
    
    # Arc of R
    arc_box = [(stem_x - int(size*0.01), bar_y1), (r_cx + int(size * 0.04), r_cy + int(size * 0.01))]
    draw.arc(arc_box, start=270, end=90, fill=r_color, width=stroke_w)

    # Diagonal leg of R
    draw.line([(stem_x, r_cy + int(size * 0.01)), (r_cx + int(size * 0.05), r_cy + int(size * 0.09))], fill=r_color, width=stroke_w)

    return img

def main():
    base_dir = os.path.dirname(os.path.abspath(__file__))
    project_dir = os.path.dirname(base_dir)

    icon_512 = create_app_icon(512)
    icon_192 = icon_512.resize((192, 192), Image.Resampling.LANCZOS)
    icon_64 = icon_512.resize((64, 64), Image.Resampling.LANCZOS)
    icon_32 = icon_512.resize((32, 32), Image.Resampling.LANCZOS)

    # 1. Web assets
    web_dir = os.path.join(project_dir, 'web')
    web_icons = os.path.join(web_dir, 'icons')
    os.makedirs(web_icons, exist_ok=True)

    icon_32.save(os.path.join(web_dir, 'favicon.png'), 'PNG')
    icon_192.save(os.path.join(web_icons, 'Icon-192.png'), 'PNG')
    icon_512.save(os.path.join(web_icons, 'Icon-512.png'), 'PNG')
    icon_192.save(os.path.join(web_icons, 'Icon-maskable-192.png'), 'PNG')
    icon_512.save(os.path.join(web_icons, 'Icon-maskable-512.png'), 'PNG')
    print("Saved web icons successfully.")

    # 2. Android mipmaps
    res_dir = os.path.join(project_dir, 'android', 'app', 'src', 'main', 'res')
    android_sizes = {
        'mipmap-mdpi': 48,
        'mipmap-hdpi': 72,
        'mipmap-xhdpi': 96,
        'mipmap-xxhdpi': 144,
        'mipmap-xxxhdpi': 192,
    }
    for folder, s in android_sizes.items():
        f_path = os.path.join(res_dir, folder)
        if os.path.exists(f_path):
            resized = icon_512.resize((s, s), Image.Resampling.LANCZOS)
            resized.save(os.path.join(f_path, 'ic_launcher.png'), 'PNG')
            print(f"Saved {folder}/ic_launcher.png ({s}x{s})")

if __name__ == '__main__':
    main()
