"""
Generate all custom art assets for the post-apocalyptic colony sim.
Outputs 16 images total: terrain atlas, colonist sheet, designation atlas,
12 build icons, and cityscape background.
"""

import random
import math
from PIL import Image, ImageDraw

random.seed(42)

ASSETS = "G:/Projects/colsim/assets/sprites"
S = 32  # tile size


# ─── helpers ───────────────────────────────────────────────────────────────────

def clamp(v, lo=0, hi=255):
    return max(lo, min(hi, int(v)))

def vary(base, amt=10):
    """Return a color tuple with random per-channel variation."""
    return tuple(clamp(c + random.randint(-amt, amt)) for c in base)

def noise_fill(draw, x0, y0, x1, y1, base, amt=12, density=0.35):
    """Fill a rect region with noisy pixels."""
    for y in range(y0, y1):
        for x in range(x0, x1):
            if random.random() < density:
                draw.point((x, y), fill=vary(base, amt))

def gradient_fill(img, x0, y0, x1, y1, top_col, bot_col):
    """Vertical gradient fill."""
    h = y1 - y0
    if h <= 0:
        return
    for y in range(y0, y1):
        t = (y - y0) / max(h - 1, 1)
        r = clamp(top_col[0] + (bot_col[0] - top_col[0]) * t)
        g = clamp(top_col[1] + (bot_col[1] - top_col[1]) * t)
        b = clamp(top_col[2] + (bot_col[2] - top_col[2]) * t)
        for x in range(x0, x1):
            img.putpixel((x, y), (r, g, b, 255))

def edge_shade(draw, x0, y0, x1, y1, depth=2, alpha=60):
    """Darken edges of a rectangular region for depth."""
    for d in range(depth):
        a = alpha - d * 20
        if a <= 0:
            break
        c = (0, 0, 0, a)
        # top
        draw.line([(x0 + d, y0 + d), (x1 - 1 - d, y0 + d)], fill=c)
        # bottom
        draw.line([(x0 + d, y1 - 1 - d), (x1 - 1 - d, y1 - 1 - d)], fill=c)
        # left
        draw.line([(x0 + d, y0 + d), (x0 + d, y1 - 1 - d)], fill=c)
        # right
        draw.line([(x1 - 1 - d, y0 + d), (x1 - 1 - d, y1 - 1 - d)], fill=c)

def highlight_pixels(draw, x0, y0, x1, y1, col, count=3):
    """Add a few bright highlight pixels."""
    for _ in range(count):
        hx = random.randint(x0 + 2, x1 - 3)
        hy = random.randint(y0 + 2, y1 - 3)
        draw.point((hx, hy), fill=col)


# ─── TERRAIN ATLAS  (544 x 32) ────────────────────────────────────────────────

def make_terrain_atlas():
    img = Image.new("RGBA", (17 * S, S), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    def ox(tile_idx):
        return tile_idx * S

    # ── Tile 0: AIR (transparent) ──
    # nothing

    # ── Tile 1: DIRT ──
    def draw_dirt():
        tx = ox(1)
        base = (75, 60, 45)
        # gradient fill – lighter at top
        gradient_fill(img, tx, 0, tx + S, S, (90, 72, 55), (60, 48, 35))
        d = ImageDraw.Draw(img)
        # scattered soil noise
        for y in range(S):
            for x in range(S):
                if random.random() < 0.45:
                    d.point((tx + x, y), fill=vary(base, 15))
        # pebbles
        for _ in range(3):
            px = tx + random.randint(4, 27)
            py = random.randint(8, 27)
            d.ellipse([px, py, px + random.randint(2, 4), py + 2], fill=vary((100, 85, 68), 10))
        # crack lines
        for _ in range(2):
            cx = tx + random.randint(4, 28)
            cy = random.randint(6, 26)
            pts = [(cx, cy)]
            for seg in range(random.randint(3, 6)):
                cx += random.randint(-3, 3)
                cy += random.randint(1, 4)
                cx = clamp(cx, tx + 1, tx + 30)
                cy = clamp(cy, 1, 30)
                pts.append((cx, cy))
            d.line(pts, fill=(50, 38, 28, 200), width=1)
        # top edge lighter
        for x in range(S):
            d.point((tx + x, 0), fill=vary((105, 88, 68), 8))
            if random.random() < 0.6:
                d.point((tx + x, 1), fill=vary((95, 78, 60), 8))
        # edge shading
        edge_shade(d, tx, 0, tx + S, S, depth=2, alpha=50)
        # highlights
        highlight_pixels(d, tx, 0, tx + S, S, (130, 115, 90, 180), 4)

    draw_dirt()

    # ── Tile 2: ROCK ──
    def draw_rock():
        tx = ox(2)
        base = (55, 60, 50)
        gradient_fill(img, tx, 0, tx + S, S, (62, 68, 56), (45, 50, 42))
        d = ImageDraw.Draw(img)
        # heavy noise
        for y in range(S):
            for x in range(S):
                if random.random() < 0.5:
                    d.point((tx + x, y), fill=vary(base, 12))
        # fracture lines
        for _ in range(3):
            cx = tx + random.randint(3, 28)
            cy = random.randint(2, 28)
            pts = [(cx, cy)]
            for _ in range(random.randint(4, 8)):
                cx += random.randint(-4, 4)
                cy += random.randint(-3, 5)
                cx = clamp(cx, tx + 1, tx + 30)
                cy = clamp(cy, 1, 30)
                pts.append((cx, cy))
            d.line(pts, fill=(35, 38, 32, 220), width=1)
        # toxic green vein pixels
        for _ in range(6):
            vx = tx + random.randint(3, 28)
            vy = random.randint(3, 28)
            d.point((vx, vy), fill=(80, 120, 50, 200))
            if random.random() < 0.5:
                d.point((vx + 1, vy), fill=(70, 110, 45, 160))
        # mineral specks
        for _ in range(8):
            mx = tx + random.randint(2, 29)
            my = random.randint(2, 29)
            d.point((mx, my), fill=vary((90, 95, 85), 15))
        edge_shade(d, tx, 0, tx + S, S, depth=2, alpha=55)
        highlight_pixels(d, tx, 0, tx + S, S, (110, 115, 100, 180), 4)

    draw_rock()

    # ── Tile 3: LADDER ──
    def draw_ladder():
        tx = ox(3)
        d = ImageDraw.Draw(img)
        rust = (130, 75, 40)
        # two vertical rails
        for rail_x in [tx + 6, tx + 23]:
            for y in range(S):
                for dx in range(3):
                    c = vary(rust, 12)
                    d.point((rail_x + dx, y), fill=c)
        # 4 rungs
        for ri, ry in enumerate([4, 11, 18, 25]):
            bend = random.choice([-1, 0, 0, 1])
            for x in range(tx + 6, tx + 26):
                ey = ry + (bend if abs(x - tx - 16) < 4 else 0)
                d.point((x, ey), fill=vary(rust, 10))
                d.point((x, ey + 1), fill=vary(rust, 10))
                # shadow under rung
                d.point((x, ey + 2), fill=(40, 25, 15, 80))
        # rust patches
        for _ in range(6):
            rx = tx + random.randint(6, 25)
            ry2 = random.randint(0, 31)
            d.point((rx, ry2), fill=vary((90, 45, 20), 10))

    draw_ladder()

    # ── Tile 4: BUILT_WALL ──
    def draw_wall():
        tx = ox(4)
        base = (95, 90, 85)
        gradient_fill(img, tx, 0, tx + S, S, (105, 100, 95), (85, 80, 75))
        d = ImageDraw.Draw(img)
        # noise
        for y in range(S):
            for x in range(S):
                if random.random() < 0.3:
                    d.point((tx + x, y), fill=vary(base, 8))
        # seams
        for x in range(S):
            d.point((tx + x, 15), fill=(60, 58, 55, 200))
            d.point((tx + x, 16), fill=(120, 115, 110, 150))
        for y in range(S):
            d.point((tx + 15, y), fill=(60, 58, 55, 200))
            d.point((tx + 16, y), fill=(120, 115, 110, 150))
        # rivets at seam intersections and corners
        rivet_positions = [(tx + 15, 15), (tx + 15, 0), (tx + 15, 31),
                           (tx + 0, 15), (tx + 31, 15), (tx + 4, 4),
                           (tx + 27, 4), (tx + 4, 27), (tx + 27, 27)]
        for rvx, rvy in rivet_positions:
            d.ellipse([rvx - 1, rvy - 1, rvx + 1, rvy + 1], fill=(140, 135, 130))
            d.point((rvx - 1, rvy - 1), fill=(160, 155, 150))
        # rust streaks
        for _ in range(2):
            sx = tx + random.randint(4, 28)
            sy = random.randint(4, 20)
            for i in range(random.randint(4, 10)):
                d.point((sx + random.randint(-1, 1), sy + i), fill=vary((140, 85, 45), 15))
        # scratch marks
        for _ in range(3):
            sx = tx + random.randint(2, 28)
            sy = random.randint(2, 28)
            d.line([(sx, sy), (sx + random.randint(2, 6), sy + random.randint(-2, 2))],
                   fill=(130, 125, 120, 160))
        edge_shade(d, tx, 0, tx + S, S, depth=2, alpha=50)

    draw_wall()

    # ── Tile 5: ORE ──
    def draw_ore():
        tx = ox(5)
        base = (55, 60, 50)
        gradient_fill(img, tx, 0, tx + S, S, (60, 65, 54), (48, 52, 44))
        d = ImageDraw.Draw(img)
        for y in range(S):
            for x in range(S):
                if random.random() < 0.45:
                    d.point((tx + x, y), fill=vary(base, 10))
        # crystal clusters
        for _ in range(3):
            cx = tx + random.randint(6, 24)
            cy = random.randint(6, 24)
            amber = (180, 140, 50)
            bright = (220, 200, 100)
            # crystal shape: small diamond-ish
            for dy in range(-3, 4):
                w = 3 - abs(dy)
                for dx in range(-w, w + 1):
                    px, py = cx + dx, cy + dy
                    if 0 <= px - tx < S and 0 <= py < S:
                        if abs(dx) + abs(dy) <= 1:
                            d.point((px, py), fill=bright)
                        else:
                            d.point((px, py), fill=vary(amber, 12))
        # mineral specks
        for _ in range(12):
            d.point((tx + random.randint(1, 30), random.randint(1, 30)),
                    fill=vary((160, 130, 60), 20))
        edge_shade(d, tx, 0, tx + S, S, depth=2, alpha=50)
        highlight_pixels(d, tx, 0, tx + S, S, (240, 220, 130, 200), 3)

    draw_ore()

    # ── Tile 6: STORAGE_CRATE ──
    def draw_crate():
        tx = ox(6)
        base = (95, 70, 45)
        gradient_fill(img, tx, 0, tx + S, S, (105, 78, 50), (80, 58, 38))
        d = ImageDraw.Draw(img)
        # wood grain noise
        for y in range(S):
            for x in range(S):
                if random.random() < 0.3:
                    d.point((tx + x, y), fill=vary(base, 10))
        # plank lines
        for py in [10, 21]:
            d.line([(tx, py), (tx + 31, py)], fill=(55, 38, 22, 200))
            d.line([(tx, py + 1), (tx + 31, py + 1)], fill=(115, 88, 58, 140))
        # wood grain horizontal streaks
        for _ in range(8):
            gy = random.randint(1, 30)
            gx = tx + random.randint(2, 10)
            d.line([(gx, gy), (gx + random.randint(6, 18), gy)], fill=vary((85, 62, 40), 8))
        # metal corner brackets
        bracket_col = (140, 135, 125)
        for cx2, cy2, xd, yd in [(tx + 1, 1, 1, 1), (tx + 25, 1, -1, 1),
                                  (tx + 1, 25, 1, -1), (tx + 25, 25, -1, -1)]:
            d.line([(cx2, cy2), (cx2 + 5 * xd, cy2)], fill=bracket_col)
            d.line([(cx2, cy2), (cx2, cy2 + 5 * yd)], fill=bracket_col)
        edge_shade(d, tx, 0, tx + S, S, depth=2, alpha=55)

    draw_crate()

    # ── Tile 7: BED ──
    def draw_bed():
        tx = ox(7)
        d = ImageDraw.Draw(img)
        fabric = (75, 85, 65)
        # frame/legs
        d.rectangle([tx + 2, 28, tx + 29, 31], fill=(50, 48, 45))
        d.line([(tx + 3, 28), (tx + 3, 31)], fill=(60, 58, 55))
        d.line([(tx + 28, 28), (tx + 28, 31)], fill=(60, 58, 55))
        # bedroll
        d.rectangle([tx + 2, 14, tx + 29, 27], fill=fabric)
        for y in range(14, 28):
            for x in range(2, 30):
                if random.random() < 0.3:
                    d.point((tx + x, y), fill=vary(fabric, 10))
        # pillow
        d.ellipse([tx + 3, 14, tx + 12, 20], fill=(95, 105, 85))
        d.ellipse([tx + 4, 15, tx + 11, 19], fill=(105, 115, 95))
        # wrinkle lines
        for wy in [18, 22, 25]:
            d.line([(tx + 8, wy), (tx + 8 + random.randint(8, 18), wy)],
                   fill=(60, 70, 52, 120))

    draw_bed()

    # ── Tile 8: FLOOR ──
    def draw_floor():
        tx = ox(8)
        d = ImageDraw.Draw(img)
        metal = (110, 105, 100)
        # main beam
        y0, y1 = 12, 21
        d.rectangle([tx, y0, tx + 31, y1], fill=metal)
        # grate pattern
        for gx in range(0, 32, 4):
            d.line([(tx + gx, y0), (tx + gx, y1)], fill=(80, 75, 70))
        for gy in range(y0, y1 + 1, 3):
            d.line([(tx, gy), (tx + 31, gy)], fill=(80, 75, 70))
        # noise on beam
        for y in range(y0, y1 + 1):
            for x in range(S):
                if random.random() < 0.2:
                    d.point((tx + x, y), fill=vary(metal, 8))
        # support brackets at edges
        for ex in [tx, tx + 28]:
            d.rectangle([ex, y0 - 2, ex + 3, y0], fill=(90, 85, 80))
            d.rectangle([ex, y1, ex + 3, y1 + 2], fill=(90, 85, 80))
        # highlight
        d.line([(tx + 1, y0 + 1), (tx + 30, y0 + 1)], fill=(140, 135, 130, 120))

    draw_floor()

    # ── Tile 9: DOOR ──
    def draw_door():
        tx = ox(9)
        d = ImageDraw.Draw(img)
        frame = (100, 95, 90)
        # left frame
        d.rectangle([tx, 0, tx + 4, 31], fill=frame)
        # right frame
        d.rectangle([tx + 27, 0, tx + 31, 31], fill=frame)
        # texture on frames
        for y in range(S):
            for dx in range(5):
                if random.random() < 0.25:
                    d.point((tx + dx, y), fill=vary(frame, 8))
                    d.point((tx + 27 + dx, y), fill=vary(frame, 8))
        # hinges
        for hy in [6, 16, 26]:
            d.rectangle([tx + 3, hy, tx + 6, hy + 2], fill=(130, 125, 115))
        # threshold
        d.line([(tx, 31), (tx + 31, 31)], fill=(80, 75, 70))
        # faint sliding door lines in center
        for sx in range(8, 25, 3):
            d.line([(tx + sx, 2), (tx + sx, 29)], fill=(80, 78, 75, 40))
        # top beam
        d.rectangle([tx, 0, tx + 31, 2], fill=(90, 85, 80))

    draw_door()

    # ── Tile 10: TORCH ──
    def draw_torch():
        tx = ox(10)
        d = ImageDraw.Draw(img)
        # bracket arm
        d.line([(tx + 4, 16), (tx + 12, 16)], fill=(100, 90, 80), width=2)
        d.line([(tx + 4, 14), (tx + 4, 18)], fill=(100, 90, 80), width=2)
        # torch shaft
        d.line([(tx + 12, 12), (tx + 12, 18)], fill=(80, 55, 30), width=2)
        # flame layers
        flame_center = (tx + 12, 8)
        # outer glow
        for dy in range(-5, 2):
            for dx in range(-3, 4):
                dist = abs(dx) + abs(-dy)
                if dist < 5:
                    a = max(0, 60 - dist * 15)
                    d.point((flame_center[0] + dx, flame_center[1] + dy),
                            fill=(255, 160, 50, a))
        # orange layer
        for dy in range(-4, 1):
            for dx in range(-2, 3):
                if abs(dx) + abs(-dy) < 4:
                    d.point((flame_center[0] + dx, flame_center[1] + dy),
                            fill=(255, 140, 30, 200))
        # bright center
        d.point(flame_center, fill=(255, 255, 180))
        d.point((flame_center[0], flame_center[1] - 1), fill=(255, 240, 140))
        d.point((flame_center[0], flame_center[1] - 2), fill=(255, 200, 80))
        # warm glow pixels around
        for _ in range(10):
            gx = flame_center[0] + random.randint(-5, 5)
            gy = flame_center[1] + random.randint(-6, 3)
            if 0 <= gx - tx < S and 0 <= gy < S:
                d.point((gx, gy), fill=(255, 180, 80, 40))

    draw_torch()

    # ── Tile 11: PILLAR ──
    def draw_pillar():
        tx = ox(11)
        d = ImageDraw.Draw(img)
        stone = (90, 85, 78)
        # main column (10px wide centered)
        cx0, cx1 = tx + 11, tx + 20
        d.rectangle([cx0, 3, cx1, 28], fill=stone)
        # texture
        for y in range(3, 29):
            for x in range(cx0, cx1 + 1):
                if random.random() < 0.35:
                    d.point((x, y), fill=vary(stone, 10))
        # capital (wider top)
        d.rectangle([tx + 9, 0, tx + 22, 3], fill=vary(stone, 5))
        d.line([(tx + 9, 3), (tx + 22, 3)], fill=(70, 65, 58))
        # base (wider bottom)
        d.rectangle([tx + 9, 28, tx + 22, 31], fill=vary(stone, 5))
        d.line([(tx + 9, 28), (tx + 22, 28)], fill=(110, 105, 98))
        # vertical highlight
        d.line([(cx0 + 1, 4), (cx0 + 1, 27)], fill=(115, 110, 102, 120))
        # shadow on right
        d.line([(cx1 - 1, 4), (cx1 - 1, 27)], fill=(65, 60, 55, 120))

    draw_pillar()

    # ── Tile 12: MUSHROOM_FARM ──
    def draw_mushroom_farm():
        tx = ox(12)
        d = ImageDraw.Draw(img)
        soil = (60, 50, 35)
        # bottom half soil
        gradient_fill(img, tx, 16, tx + S, S, (70, 58, 40), (50, 40, 28))
        for y in range(16, S):
            for x in range(S):
                if random.random() < 0.4:
                    d.point((tx + x, y), fill=vary(soil, 10))
        # mycelium dots
        for _ in range(10):
            d.point((tx + random.randint(1, 30), random.randint(18, 30)),
                    fill=(200, 195, 185, 160))
        # mushrooms
        mush_positions = [(8, 15), (17, 13), (25, 14)]
        for mx, my in mush_positions:
            stem_col = (170, 160, 140)
            cap_col = (195, 180, 155)
            # stem
            d.line([(tx + mx, my + 3), (tx + mx, my + 7)], fill=stem_col, width=1)
            d.line([(tx + mx + 1, my + 3), (tx + mx + 1, my + 7)], fill=vary(stem_col, 10))
            # cap
            d.ellipse([tx + mx - 3, my - 1, tx + mx + 4, my + 3], fill=cap_col)
            # cap highlight
            d.point((tx + mx, my), fill=(220, 210, 195))

    draw_mushroom_farm()

    # ── Tile 13: SCAVENGER_POST ──
    def draw_scavenger_post():
        tx = ox(13)
        d = ImageDraw.Draw(img)
        metal = (110, 100, 85)
        # base structure
        d.rectangle([tx + 10, 26, tx + 21, 31], fill=(80, 75, 65))
        d.rectangle([tx + 12, 24, tx + 19, 26], fill=(90, 85, 75))
        # vertical pole
        d.line([(tx + 15, 3), (tx + 15, 24)], fill=metal, width=2)
        d.line([(tx + 16, 3), (tx + 16, 24)], fill=vary(metal, 8))
        # dish at top
        d.arc([tx + 8, 2, tx + 20, 12], 200, 340, fill=(120, 115, 105), width=2)
        # wires
        d.line([(tx + 10, 14), (tx + 15, 18)], fill=(90, 80, 70))
        d.line([(tx + 21, 14), (tx + 16, 18)], fill=(90, 80, 70))
        # red blinker
        d.point((tx + 15, 2), fill=(255, 40, 30))
        d.point((tx + 16, 2), fill=(255, 40, 30))
        # glow around blinker
        d.point((tx + 14, 2), fill=(255, 60, 50, 80))
        d.point((tx + 17, 2), fill=(255, 60, 50, 80))
        d.point((tx + 15, 1), fill=(255, 60, 50, 80))

    draw_scavenger_post()

    # ── Tile 14: WATER_SOURCE ──
    def draw_water():
        tx = ox(14)
        base = (25, 50, 90)
        gradient_fill(img, tx, 0, tx + S, S, (35, 65, 110), (15, 35, 70))
        d = ImageDraw.Draw(img)
        # wave-like noise
        for y in range(S):
            for x in range(S):
                wave = math.sin((x + y * 0.5) * 0.4) * 8
                if random.random() < 0.35:
                    c = clamp(base[0] + wave), clamp(base[1] + wave + 5), clamp(base[2] + wave + 10)
                    d.point((tx + x, y), fill=(int(c[0]), int(c[1]), int(c[2]), 255))
        # lighter wave curves
        for wy in range(3, 30, 5):
            pts = []
            for wx in range(0, 32, 2):
                oy = int(math.sin(wx * 0.5 + wy) * 1.5)
                pts.append((tx + wx, wy + oy))
            if len(pts) > 1:
                d.line(pts, fill=(60, 100, 150, 140))
        # surface highlights
        for _ in range(4):
            hx = tx + random.randint(3, 28)
            hy = random.randint(2, 8)
            d.point((hx, hy), fill=(140, 180, 220, 200))
        edge_shade(d, tx, 0, tx + S, S, depth=2, alpha=60)

    draw_water()

    # ── Tile 15: WELL ──
    def draw_well():
        tx = ox(15)
        d = ImageDraw.Draw(img)
        stone = (105, 100, 92)
        # stone base
        d.rectangle([tx + 4, 14, tx + 27, 31], fill=stone)
        for y in range(14, 32):
            for x in range(4, 28):
                if random.random() < 0.3:
                    d.point((tx + x, y), fill=vary(stone, 8))
        # stone line courses
        for sy in [18, 22, 26, 30]:
            d.line([(tx + 4, sy), (tx + 27, sy)], fill=(80, 75, 68))
        # water opening
        d.rectangle([tx + 10, 14, tx + 21, 18], fill=(25, 45, 80))
        d.point((tx + 15, 15), fill=(50, 80, 130))
        # support posts
        d.line([(tx + 8, 4), (tx + 8, 14)], fill=(85, 75, 60), width=2)
        d.line([(tx + 23, 4), (tx + 23, 14)], fill=(85, 75, 60), width=2)
        # crossbeam
        d.line([(tx + 7, 4), (tx + 24, 4)], fill=(85, 75, 60), width=2)
        # rope
        d.line([(tx + 16, 5), (tx + 16, 13)], fill=(140, 120, 80))
        # bucket
        d.rectangle([tx + 14, 11, tx + 18, 14], fill=(100, 90, 70))

    draw_well()

    # ── Tile 16: RESEARCH_STATION ──
    def draw_research():
        tx = ox(16)
        d = ImageDraw.Draw(img)
        desk = (70, 60, 50)
        # desk surface
        d.rectangle([tx + 1, 16, tx + 30, 19], fill=desk)
        for x in range(1, 31):
            if random.random() < 0.3:
                d.point((tx + x, 17), fill=vary(desk, 8))
        # legs
        d.line([(tx + 3, 19), (tx + 3, 31)], fill=(60, 55, 48), width=2)
        d.line([(tx + 28, 19), (tx + 28, 31)], fill=(60, 55, 48), width=2)
        # glowing crystal on desk
        crystal_col = (100, 80, 200)
        cx2, cy2 = tx + 20, 12
        d.polygon([(cx2, cy2 - 4), (cx2 + 2, cy2), (cx2, cy2 + 1), (cx2 - 2, cy2)],
                  fill=crystal_col)
        d.point((cx2, cy2 - 2), fill=(160, 140, 255))
        # glow
        for dx2 in range(-2, 3):
            for dy2 in range(-2, 3):
                if abs(dx2) + abs(dy2) <= 2:
                    d.point((cx2 + dx2, cy2 + dy2), fill=(120, 100, 220, 50))
        # small device with green light
        d.rectangle([tx + 8, 13, tx + 12, 16], fill=(80, 78, 75))
        d.point((tx + 10, 14), fill=(50, 220, 50))
        # papers
        for _ in range(3):
            px = tx + random.randint(4, 25)
            d.rectangle([px, 14, px + 3, 16], fill=(190, 185, 170))

    draw_research()

    img.save(f"{ASSETS}/tiles/terrain_atlas.png")
    print("  terrain_atlas.png (544x32)")


# ─── COLONIST SPRITESHEET  (384 x 32) ─────────────────────────────────────────

def make_colonist_sheet():
    img = Image.new("RGBA", (12 * S, S), (0, 0, 0, 0))

    def draw_colonist(frame_idx, body_y_off=0, left_arm_angle=0, right_arm_angle=0,
                      left_leg_spread=0, right_leg_spread=0, pick_phase=None,
                      eat_hand=False, fall=False):
        """Draw one colonist frame. All positions relative to frame origin."""
        tx = frame_idx * S
        d = ImageDraw.Draw(img)

        # Colors
        skin = (165, 130, 100)
        mask_col = (80, 75, 65)
        goggle_col = (60, 80, 90)
        jacket = (85, 70, 55)
        jacket_dk = (65, 52, 40)
        belt_col = (60, 50, 35)
        pants = (75, 72, 65)
        boot = (55, 45, 35)
        glove = (70, 60, 45)

        by = body_y_off  # vertical offset

        # ── Head (goggles + face wrap) ──
        head_x, head_y = tx + 13, 2 + by
        # head shape
        d.rectangle([head_x, head_y, head_x + 5, head_y + 6], fill=skin)
        # goggles on forehead
        d.rectangle([head_x - 1, head_y, head_x + 6, head_y + 2], fill=goggle_col)
        d.point((head_x, head_y + 1), fill=(90, 120, 140))  # lens glint
        d.point((head_x + 4, head_y + 1), fill=(90, 120, 140))
        # face wrap / mask (lower face)
        d.rectangle([head_x, head_y + 4, head_x + 5, head_y + 6], fill=mask_col)
        # eyes
        d.point((head_x + 1, head_y + 3), fill=(40, 35, 30))
        d.point((head_x + 4, head_y + 3), fill=(40, 35, 30))

        # ── Torso (jacket) ──
        torso_x, torso_y = tx + 12, 9 + by
        d.rectangle([torso_x, torso_y, torso_x + 7, torso_y + 7], fill=jacket)
        # seams
        d.line([(torso_x + 3, torso_y), (torso_x + 3, torso_y + 7)], fill=jacket_dk)
        # patch
        d.rectangle([torso_x + 5, torso_y + 1, torso_x + 6, torso_y + 3],
                     fill=vary(jacket, 15))
        # collar
        d.line([(torso_x + 1, torso_y), (torso_x + 6, torso_y)], fill=(75, 62, 48))

        # ── Belt ──
        belt_y = torso_y + 8
        d.rectangle([torso_x, belt_y, torso_x + 7, belt_y + 1], fill=belt_col)
        # pouches
        d.rectangle([torso_x + 1, belt_y, torso_x + 3, belt_y + 2], fill=(70, 58, 42))
        d.rectangle([torso_x + 5, belt_y, torso_x + 7, belt_y + 2], fill=(70, 58, 42))

        # ── Arms ──
        la_x = torso_x - 2
        ra_x = torso_x + 8

        if pick_phase is not None:
            # Dig animation
            if pick_phase == 0:  # arms up
                # left arm up
                d.rectangle([la_x, torso_y - 4, la_x + 2, torso_y + 1], fill=jacket)
                d.rectangle([la_x, torso_y - 5, la_x + 2, torso_y - 4], fill=glove)
                # right arm up
                d.rectangle([ra_x, torso_y - 4, ra_x + 2, torso_y + 1], fill=jacket)
                d.rectangle([ra_x, torso_y - 5, ra_x + 2, torso_y - 4], fill=glove)
                # pickaxe
                d.line([(la_x + 1, torso_y - 5), (ra_x + 1, torso_y - 5)], fill=(100, 90, 80))
                d.line([(tx + 15, torso_y - 7), (tx + 15, torso_y - 5)], fill=(100, 90, 80))
                d.point((tx + 14, torso_y - 7), fill=(140, 130, 120))
                d.point((tx + 16, torso_y - 7), fill=(140, 130, 120))
            elif pick_phase == 1:  # mid swing
                d.rectangle([ra_x, torso_y - 1, ra_x + 4, torso_y + 2], fill=jacket)
                d.rectangle([ra_x + 4, torso_y - 1, ra_x + 5, torso_y + 1], fill=glove)
                d.rectangle([la_x - 1, torso_y, la_x + 2, torso_y + 3], fill=jacket)
                # pickaxe angled
                d.line([(ra_x + 5, torso_y), (ra_x + 8, torso_y - 2)], fill=(100, 90, 80))
            elif pick_phase == 2:  # impact
                d.rectangle([ra_x, torso_y + 2, ra_x + 5, torso_y + 4], fill=jacket)
                d.rectangle([ra_x + 5, torso_y + 3, ra_x + 6, torso_y + 5], fill=glove)
                d.rectangle([la_x - 1, torso_y + 2, la_x + 2, torso_y + 5], fill=jacket)
                # pickaxe forward
                d.line([(ra_x + 5, torso_y + 4), (ra_x + 9, torso_y + 5)], fill=(100, 90, 80))
                d.point((ra_x + 9, torso_y + 4), fill=(140, 130, 120))
                d.point((ra_x + 9, torso_y + 6), fill=(140, 130, 120))
                # impact sparks
                d.point((ra_x + 10, torso_y + 4), fill=(255, 220, 100))
                d.point((ra_x + 10, torso_y + 6), fill=(255, 200, 80))
        elif eat_hand:
            # right hand to mouth
            d.rectangle([ra_x, torso_y, ra_x + 2, torso_y + 5], fill=jacket)
            d.rectangle([la_x, torso_y, la_x + 2, torso_y + 5], fill=jacket)
            d.rectangle([la_x, torso_y + 5, la_x + 2, torso_y + 6], fill=glove)
            # raised hand with food
            d.rectangle([torso_x + 4, head_y + 4, torso_x + 8, head_y + 6], fill=glove)
            d.point((torso_x + 6, head_y + 3), fill=(160, 120, 80))  # food morsel
        elif fall:
            # arms up spread
            d.rectangle([la_x - 2, torso_y - 3, la_x, torso_y + 2], fill=jacket)
            d.rectangle([la_x - 2, torso_y - 4, la_x, torso_y - 3], fill=glove)
            d.rectangle([ra_x + 1, torso_y - 3, ra_x + 3, torso_y + 2], fill=jacket)
            d.rectangle([ra_x + 1, torso_y - 4, ra_x + 3, torso_y - 3], fill=glove)
        else:
            # normal arms with swing offsets
            la_len = 6
            ra_len = 6
            # left arm
            la_y_end = torso_y + la_len + left_arm_angle
            d.rectangle([la_x, torso_y, la_x + 2, min(la_y_end, 30)], fill=jacket)
            d.rectangle([la_x, min(la_y_end, 29), la_x + 2, min(la_y_end + 1, 30)], fill=glove)
            # right arm
            ra_y_end = torso_y + ra_len + right_arm_angle
            d.rectangle([ra_x, torso_y, ra_x + 2, min(ra_y_end, 30)], fill=jacket)
            d.rectangle([ra_x, min(ra_y_end, 29), ra_x + 2, min(ra_y_end + 1, 30)], fill=glove)

        # ── Legs / pants ──
        leg_y = belt_y + 2
        if fall:
            # legs spread apart
            d.rectangle([torso_x - 1, leg_y, torso_x + 2, leg_y + 5], fill=pants)
            d.rectangle([torso_x + 5, leg_y, torso_x + 8, leg_y + 5], fill=pants)
            d.rectangle([torso_x - 1, leg_y + 5, torso_x + 2, leg_y + 7], fill=boot)
            d.rectangle([torso_x + 5, leg_y + 5, torso_x + 8, leg_y + 7], fill=boot)
        else:
            # left leg
            ll_x = torso_x + 1 + left_leg_spread
            d.rectangle([ll_x, leg_y, ll_x + 2, leg_y + 5], fill=pants)
            d.rectangle([ll_x, leg_y + 5, ll_x + 3, leg_y + 7], fill=boot)
            # right leg
            rl_x = torso_x + 4 + right_leg_spread
            d.rectangle([rl_x, leg_y, rl_x + 2, leg_y + 5], fill=pants)
            d.rectangle([rl_x, leg_y + 5, rl_x + 3, leg_y + 7], fill=boot)

    # Frame 0: IDLE 1
    draw_colonist(0)
    # Frame 1: IDLE 2 (bob 1px)
    draw_colonist(1, body_y_off=1)
    # Frame 2-5: WALK cycle
    draw_colonist(2, left_arm_angle=-2, right_arm_angle=2, left_leg_spread=-1, right_leg_spread=1)
    draw_colonist(3, body_y_off=-1, left_arm_angle=0, right_arm_angle=0)
    draw_colonist(4, left_arm_angle=2, right_arm_angle=-2, left_leg_spread=1, right_leg_spread=-1)
    draw_colonist(5, body_y_off=-1, left_arm_angle=0, right_arm_angle=0)
    # Frame 6-8: DIG
    draw_colonist(6, pick_phase=0)
    draw_colonist(7, pick_phase=1)
    draw_colonist(8, pick_phase=2)
    # Frame 9-10: EAT
    draw_colonist(9)
    draw_colonist(10, eat_hand=True)
    # Frame 11: FALL
    draw_colonist(11, fall=True)

    img.save(f"{ASSETS}/colonist/colonist_sheet.png")
    print("  colonist_sheet.png (384x32)")


# ─── DESIGNATION ATLAS  (64 x 32) ─────────────────────────────────────────────

def make_designation_atlas():
    img = Image.new("RGBA", (64, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # Tile 0: DIG marker – hazard orange dashed border + X
    orange = (230, 140, 30, 180)
    for i in range(0, 32, 4):
        d.line([(i, 0), (min(i + 2, 31), 0)], fill=orange)
        d.line([(i, 31), (min(i + 2, 31), 31)], fill=orange)
        d.line([(0, i), (0, min(i + 2, 31))], fill=orange)
        d.line([(31, i), (31, min(i + 2, 31))], fill=orange)
    # X pattern
    d.line([(4, 4), (27, 27)], fill=(230, 140, 30, 140), width=1)
    d.line([(27, 4), (4, 27)], fill=(230, 140, 30, 140), width=1)
    # corner marks
    for cx3, cy3 in [(2, 2), (29, 2), (2, 29), (29, 29)]:
        d.rectangle([cx3 - 1, cy3 - 1, cx3 + 1, cy3 + 1], fill=orange)

    # Tile 1: BUILD marker – teal outline + plus + corner brackets
    teal = (50, 200, 180, 180)
    tx = 32
    # corner brackets
    for cx4, cy4, xd2, yd2 in [(tx + 2, 2, 1, 1), (tx + 29, 2, -1, 1),
                                (tx + 2, 29, 1, -1), (tx + 29, 29, -1, -1)]:
        d.line([(cx4, cy4), (cx4 + 5 * xd2, cy4)], fill=teal)
        d.line([(cx4, cy4), (cx4, cy4 + 5 * yd2)], fill=teal)
    # plus sign
    d.line([(tx + 12, 16), (tx + 19, 16)], fill=teal, width=1)
    d.line([(tx + 16, 12), (tx + 16, 19)], fill=teal, width=1)

    img.save(f"{ASSETS}/tiles/designation_atlas.png")
    print("  designation_atlas.png (64x32)")


# ─── BUILD ICONS  (24 x 24 each) ──────────────────────────────────────────────

def make_build_icons():
    IS = 24  # icon size

    def save_icon(name, draw_fn):
        icon = Image.new("RGBA", (IS, IS), (0, 0, 0, 0))
        d = ImageDraw.Draw(icon)
        draw_fn(d, IS)
        icon.save(f"{ASSETS}/ui/{name}.png")

    def icon_ladder(d, s):
        rust = (130, 75, 40)
        for rx in [4, 17]:
            d.line([(rx, 1), (rx, 22)], fill=rust, width=2)
        for ry in [4, 10, 16, 22]:
            d.line([(4, ry), (18, ry)], fill=rust, width=1)

    def icon_wall(d, s):
        d.rectangle([1, 1, 22, 22], fill=(95, 90, 85))
        d.line([(1, 12), (22, 12)], fill=(65, 60, 55))
        d.line([(12, 1), (12, 22)], fill=(65, 60, 55))
        for cx5, cy5 in [(12, 12), (12, 1), (12, 22), (1, 12), (22, 12)]:
            d.ellipse([cx5 - 1, cy5 - 1, cx5 + 1, cy5 + 1], fill=(135, 130, 125))

    def icon_crate(d, s):
        d.rectangle([2, 2, 21, 21], fill=(95, 70, 45))
        d.line([(2, 9), (21, 9)], fill=(55, 38, 22))
        d.line([(2, 16), (21, 16)], fill=(55, 38, 22))
        for cx6, cy6, xd3, yd3 in [(3, 3, 1, 1), (19, 3, -1, 1),
                                    (3, 19, 1, -1), (19, 19, -1, -1)]:
            d.line([(cx6, cy6), (cx6 + 3 * xd3, cy6)], fill=(140, 135, 125))
            d.line([(cx6, cy6), (cx6, cy6 + 3 * yd3)], fill=(140, 135, 125))

    def icon_bed(d, s):
        d.rectangle([2, 14, 21, 19], fill=(75, 85, 65))
        d.ellipse([3, 12, 9, 16], fill=(95, 105, 85))
        d.rectangle([2, 20, 21, 22], fill=(50, 48, 45))
        d.line([(3, 20), (3, 22)], fill=(60, 58, 55))
        d.line([(20, 20), (20, 22)], fill=(60, 58, 55))

    def icon_floor(d, s):
        d.rectangle([0, 9, 23, 15], fill=(110, 105, 100))
        for gx in range(0, 24, 4):
            d.line([(gx, 9), (gx, 15)], fill=(80, 75, 70))
        d.line([(0, 12), (23, 12)], fill=(80, 75, 70))

    def icon_door(d, s):
        d.rectangle([1, 0, 4, 23], fill=(100, 95, 90))
        d.rectangle([19, 0, 22, 23], fill=(100, 95, 90))
        d.rectangle([1, 0, 22, 2], fill=(90, 85, 80))
        for hy in [5, 12, 19]:
            d.rectangle([3, hy, 5, hy + 2], fill=(130, 125, 115))

    def icon_torch(d, s):
        d.line([(4, 14), (10, 14)], fill=(100, 90, 80), width=2)
        d.line([(4, 12), (4, 16)], fill=(100, 90, 80), width=2)
        d.line([(10, 10), (10, 16)], fill=(80, 55, 30), width=2)
        d.ellipse([8, 3, 14, 10], fill=(255, 160, 50, 150))
        d.ellipse([9, 4, 13, 9], fill=(255, 200, 80))
        d.point((11, 6), fill=(255, 255, 180))

    def icon_pillar(d, s):
        d.rectangle([8, 3, 15, 20], fill=(90, 85, 78))
        d.rectangle([6, 0, 17, 3], fill=(100, 95, 88))
        d.rectangle([6, 20, 17, 23], fill=(100, 95, 88))
        d.line([(9, 4), (9, 19)], fill=(110, 105, 98, 120))

    def icon_mushroom_farm(d, s):
        d.rectangle([1, 14, 22, 23], fill=(60, 50, 35))
        for mx, my in [(7, 12), (14, 10), (20, 11)]:
            d.line([(mx, my + 2), (mx, my + 5)], fill=(170, 160, 140))
            d.ellipse([mx - 2, my - 1, mx + 3, my + 2], fill=(195, 180, 155))

    def icon_scavenger_post(d, s):
        d.rectangle([8, 18, 15, 23], fill=(80, 75, 65))
        d.line([(11, 3), (11, 18)], fill=(110, 100, 85), width=2)
        d.arc([5, 1, 16, 10], 200, 340, fill=(120, 115, 105), width=2)
        d.point((11, 2), fill=(255, 40, 30))

    def icon_well(d, s):
        d.rectangle([4, 12, 19, 23], fill=(105, 100, 92))
        d.rectangle([8, 12, 15, 15], fill=(25, 45, 80))
        d.line([(6, 4), (6, 12)], fill=(85, 75, 60), width=2)
        d.line([(17, 4), (17, 12)], fill=(85, 75, 60), width=2)
        d.line([(5, 4), (18, 4)], fill=(85, 75, 60), width=2)

    def icon_research(d, s):
        d.rectangle([2, 12, 21, 14], fill=(70, 60, 50))
        d.line([(4, 14), (4, 22)], fill=(60, 55, 48), width=2)
        d.line([(19, 14), (19, 22)], fill=(60, 55, 48), width=2)
        d.polygon([(14, 5), (16, 11), (12, 11)], fill=(100, 80, 200))
        d.point((14, 8), fill=(160, 140, 255))
        d.rectangle([6, 9, 10, 12], fill=(80, 78, 75))
        d.point((8, 10), fill=(50, 220, 50))

    icons = [
        ("build_ladder", icon_ladder), ("build_wall", icon_wall),
        ("build_crate", icon_crate), ("build_bed", icon_bed),
        ("build_floor", icon_floor), ("build_door", icon_door),
        ("build_torch", icon_torch), ("build_pillar", icon_pillar),
        ("build_mushroom_farm", icon_mushroom_farm),
        ("build_scavenger_post", icon_scavenger_post),
        ("build_well", icon_well), ("build_research_station", icon_research),
    ]
    for name, fn in icons:
        save_icon(name, fn)
    print(f"  {len(icons)} build icons (24x24)")


# ─── CITYSCAPE BACKGROUND  (3200 x 200) ───────────────────────────────────────

def make_cityscape():
    W, H = 3200, 200
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    random.seed(42)

    # Generate buildings
    x = 0
    while x < W:
        bw = random.randint(40, 120)
        bh = random.randint(60, 180)
        by = H - bh

        # base shade
        shade = random.randint(15, 35)
        base_col = (shade, shade + 2, shade + 5, 230)

        # building body
        d.rectangle([x, by, x + bw, H], fill=base_col)

        # jagged/broken top
        for jx in range(x, x + bw):
            jag = random.randint(0, 6)
            for jy in range(by, by + jag):
                img.putpixel((min(jx, W - 1), jy), (0, 0, 0, 0))

        # window holes
        win_w, win_h = 4, 5
        for wy in range(by + 10, H - 15, random.randint(14, 22)):
            for wx in range(x + 6, x + bw - 8, random.randint(10, 18)):
                if wx + win_w < x + bw - 4 and wx < W:
                    dark = (shade - 10, shade - 8, shade - 5, 240)
                    d.rectangle([wx, wy, wx + win_w, wy + win_h], fill=dark)
                    # occasional warm glow
                    if random.random() < 0.08:
                        glow = (180, 140, 60, random.randint(40, 100))
                        d.rectangle([wx + 1, wy + 1, wx + win_w - 1, wy + win_h - 1],
                                    fill=glow)

        # antenna spires on some buildings
        if random.random() < 0.3:
            ax = x + bw // 2
            d.line([(ax, by - random.randint(5, 20)), (ax, by)],
                   fill=(shade + 10, shade + 10, shade + 12, 200), width=1)
            # tip light
            if random.random() < 0.5:
                d.point((ax, by - random.randint(5, 20)), fill=(255, 40, 30, 180))

        # subtle edge highlights
        d.line([(x, by + 3), (x, H)], fill=(shade + 8, shade + 8, shade + 10, 100))

        x += bw + random.randint(5, 25)

    img.save(f"{ASSETS}/background/cityscape.png")
    print("  cityscape.png (3200x200)")


# ─── MAIN ─────────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    print("Generating art assets...")
    make_terrain_atlas()
    make_colonist_sheet()
    make_designation_atlas()
    make_build_icons()
    make_cityscape()
    print("Done! 16 images generated.")
