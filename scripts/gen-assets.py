#!/usr/bin/env python3
"""Генерирует обои, картинки для Plymouth и кнопки окон Openbox (без внешних библиотек)."""
import zlib, struct, math, random, os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def write_png(path, w, h, rows):
    raw = b''.join(b'\x00' + bytes(r) for r in rows)
    def chunk(t, d):
        return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    data = (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0))
            + chunk(b'IDAT', zlib.compress(raw, 9)) + chunk(b'IEND', b''))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, 'wb').write(data)

def lerp(a, b, t):
    t = max(0.0, min(1.0, t))
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))

def wallpaper(path, W=1920, H=1080, seed=7, night=False):
    rnd = random.Random(seed)
    top, bot = ((0x1B, 0x3A, 0x5C), (0x6F, 0xA8, 0xD8)) if night else ((0x9D, 0xC9, 0xF0), (0xEA, 0xF5, 0xFF))
    def ridge(base, amp, f):
        ph = [rnd.random() * 6 for _ in range(3)]
        return [int(base + amp * (0.6 * math.sin(x * f + ph[0]) + 0.3 * math.sin(x * f * 2.3 + ph[1])
                + 0.1 * math.sin(x * f * 5.1 + ph[2]))) for x in range(W)]
    far, mid, near = ridge(H * .55, 70, .0035), ridge(H * .68, 50, .0050), ridge(H * .82, 28, .0065)
    c_far, c_mid = ((0x7F, 0xA3, 0xC8), (0x5F, 0x8B, 0xB5)) if night else ((0xBF, 0xD9, 0xF1), (0x8F, 0xB8, 0xE0))
    by_y = {}
    for _ in range(260):
        x, y, r = rnd.randrange(W), rnd.randrange(int(H * .75)), rnd.choice((1, 1, 2, 2, 3))
        for dy in range(-r, r + 1):
            by_y.setdefault(y + dy, []).append((x, y, r))
    rows = []
    for y in range(H):
        sky = lerp(top, bot, y / (H * .8))
        row = bytearray()
        for x in range(W):
            if y >= near[x]:
                c = lerp((255, 255, 255), (0xDC, 0xEC, 0xFA), (y - near[x]) / (H - near[x] + 1))
            elif y >= mid[x]:
                c = lerp(c_mid, (0xC4, 0xDC, 0xF2), (y - mid[x]) / (H * .25))
            elif y >= far[x]:
                c = lerp(c_far, (0xE3, 0xF0, 0xFB), (y - far[x]) / (H * .25))
            else:
                c = sky
            row += bytes(c)
        for fx, fy, r in by_y.get(y, ()):
            dy = y - fy
            for dx in range(-r, r + 1):
                px = fx + dx
                if 0 <= px < W and dx * dx + dy * dy <= r * r + 1 and y < far[px]:
                    row[px * 3:px * 3 + 3] = b'\xff\xff\xff'
        rows.append(row)
    write_png(path, W, H, rows)

def solid(path, w, h, color):
    write_png(path, w, h, [bytes(color) * w for _ in range(h)])

def xbm(path, name, art):
    bits = [sum(1 << i for i, ch in enumerate(row) if ch == 'X') for row in art]
    body = ', '.join('0x%02x' % b for b in bits)
    open(path, 'w').write('#define %s_width 8\n#define %s_height 8\nstatic unsigned char %s_bits[] = { %s };\n' % (name, name, name, body))

if __name__ == '__main__':
    wallpaper(os.path.join(ROOT, 'wallpapers', 'winter.png'))
    wallpaper(os.path.join(ROOT, 'wallpapers', 'winter-night.png'), seed=21, night=True)
    p = os.path.join(ROOT, 'boot', 'plymouth-kuplinov')
    solid(os.path.join(p, 'bar_bg.png'), 8, 8, (0xCF, 0xE3, 0xF5))
    solid(os.path.join(p, 'bar_fg.png'), 8, 8, (0x2F, 0x7F, 0xD0))
    circle = ["..XXXX..", ".XXXXXX.", "XXXXXXXX", "XXXXXXXX", "XXXXXXXX", "XXXXXXXX", ".XXXXXX.", "..XXXX.."]
    t = os.path.join(ROOT, 'themes', 'openbox', 'Kuplinov', 'openbox-3')
    for n in ('close', 'iconify', 'max', 'max_toggled', 'shade', 'shade_toggled', 'desk', 'desk_toggled'):
        xbm(os.path.join(t, n + '.xbm'), n, circle)
    print('assets OK')
