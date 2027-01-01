# 零依赖图标生成：无 PIL，直接手写 PNG（zlib 压缩）
# 蓝色渐变圆角方块 + 白色圆环 + 中心圆点（与 Agent 平台「连接」语义一致）
import struct, zlib, os, math

def write_png(path, w, h, get_px):
    def chunk(t, d):
        return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    rows = bytearray()
    for y in range(h):
        rows.append(0)  # filter none
        for x in range(w):
            rows += bytes(get_px(x, y))
    data = (b'\x89PNG\r\n\x1a\n'
            + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0))
            + chunk(b'IDAT', zlib.compress(bytes(rows), 9))
            + chunk(b'IEND', b''))
    with open(path, 'wb') as f:
        f.write(data)

def make_icon(size):
    cx = cy = size / 2.0
    corner = size * 0.22
    def inside_rounded(x, y):
        # 圆角矩形判定
        dx = max(corner - x, x - (size - corner), 0)
        dy = max(corner - y, y - (size - corner), 0)
        return dx * dx + dy * dy <= corner * corner * 1.0001
    ring_r = size * 0.30
    ring_w = size * 0.055
    dot_r = size * 0.105
    def px(x, y):
        if not inside_rounded(x, y):
            return (0, 0, 0, 0)
        t = y / size
        r = int(30 + 23 * t)   # #1E63E9 -> #377BFF 渐变
        g = int(99 + 26 * t)
        b = int(233 + 22 * t)
        d = math.hypot(x - cx, y - cy)
        if abs(d - ring_r) <= ring_w / 2 or d <= dot_r:
            return (255, 255, 255, 255)
        return (r, g, b, 255)
    return px

out = os.path.join(os.path.dirname(__file__), 'res')
sizes = {
    'mipmap-mdpi': 48, 'mipmap-hdpi': 72, 'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144, 'mipmap-xxxhdpi': 192,
}
for d, s in sizes.items():
    p = os.path.join(out, d)
    os.makedirs(p, exist_ok=True)
    write_png(os.path.join(p, 'ic_launcher.png'), s, s, make_icon(s))
    print('generated', d, s)
