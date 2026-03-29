"""
Build all game assets from imported art:
1. Terrain atlas (544x32, 17 tiles)
2. Colonist spritesheet (384x32, 12 frames)
3. Designation atlas (64x32, 2 tiles)
"""
from PIL import Image, ImageDraw, ImageEnhance
import os

TILE = 32
BASE = "G:/Projects/colsim"

# ============================================================
# Step 0: Examine the industrial tileset
# ============================================================
tileset_path = os.path.join(BASE, "assets/imports/industrial/FREE/5. Industrial Tileset - Starter Pack 32p/1_Industrial_Tileset_1.png")
tileset = Image.open(tileset_path).convert("RGBA")
print(f"Industrial tileset size: {tileset.size}")

# Print center pixel color for each tile in the 6x4 grid
for row in range(4):
    for col in range(6):
        cx = col * 32 + 16
        cy = row * 32 + 16
        pixel = tileset.getpixel((cx, cy))
        print(f"  Grid ({col},{row}): center pixel = {pixel}")

def get_tile(col, row):
    """Extract a 32x32 tile from the industrial tileset grid."""
    return tileset.crop((col * 32, row * 32, (col + 1) * 32, (row + 1) * 32))

def tint_tile(tile, color, blend=0.4):
    """Tint a tile with a color overlay."""
    overlay = Image.new("RGBA", tile.size, color)
    result = Image.new("RGBA", tile.size)
    for x in range(tile.width):
        for y in range(tile.height):
            r, g, b, a = tile.getpixel((x, y))
            if a == 0:
                result.putpixel((x, y), (0, 0, 0, 0))
                continue
            or2, og2, ob2, _ = overlay.getpixel((x, y))
            nr = int(r * (1 - blend) + or2 * blend)
            ng = int(g * (1 - blend) + og2 * blend)
            nb = int(b * (1 - blend) + ob2 * blend)
            result.putpixel((x, y), (nr, ng, nb, a))
    return result

def darken_tile(tile, factor=0.7):
    """Darken a tile."""
    result = tile.copy()
    for x in range(tile.width):
        for y in range(tile.height):
            r, g, b, a = result.getpixel((x, y))
            if a == 0:
                continue
            result.putpixel((x, y), (int(r * factor), int(g * factor), int(b * factor), a))
    return result

def lighten_tile(tile, factor=1.3):
    """Lighten a tile."""
    result = tile.copy()
    for x in range(tile.width):
        for y in range(tile.height):
            r, g, b, a = result.getpixel((x, y))
            if a == 0:
                continue
            result.putpixel((x, y), (min(255, int(r * factor)), min(255, int(g * factor)), min(255, int(b * factor)), a))
    return result

def make_transparent():
    """Create transparent 32x32 tile."""
    return Image.new("RGBA", (32, 32), (0, 0, 0, 0))

def make_ladder(base_tile):
    """Create a ladder tile: two vertical rails with horizontal rungs on transparent bg."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    # Rails
    rail_color = (140, 130, 120, 220)
    draw.rectangle([8, 0, 10, 31], fill=rail_color)
    draw.rectangle([21, 0, 23, 31], fill=rail_color)
    # Rungs
    rung_color = (160, 150, 140, 200)
    for ry in [4, 12, 20, 28]:
        draw.rectangle([9, ry, 22, ry + 2], fill=rung_color)
    return img

def make_torch():
    """Create a small torch/light tile."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    # Bracket on wall
    draw.rectangle([14, 12, 17, 24], fill=(100, 90, 80, 255))
    # Flame
    draw.ellipse([12, 6, 19, 14], fill=(255, 180, 50, 230))
    draw.ellipse([13, 4, 18, 10], fill=(255, 220, 100, 200))
    # Glow
    draw.ellipse([9, 2, 22, 16], fill=(255, 200, 80, 40))
    return img

def make_mushroom_farm(dirt_tile):
    """Overlay mushroom sprites on a dirt tile."""
    img = dirt_tile.copy()
    draw = ImageDraw.Draw(img)
    # Little mushroom caps
    mush_color = (120, 200, 140, 220)
    stem_color = (180, 170, 160, 200)
    for mx in [6, 16, 24]:
        draw.rectangle([mx, 20, mx + 2, 26], fill=stem_color)
        draw.ellipse([mx - 2, 16, mx + 4, 22], fill=mush_color)
    return img

def make_scavenger_post(base_tile):
    """Create scavenger post: base tile with antenna/flag."""
    img = base_tile.copy()
    draw = ImageDraw.Draw(img)
    # Pole
    draw.rectangle([15, 2, 16, 20], fill=(130, 120, 110, 255))
    # Flag/antenna
    draw.polygon([(16, 2), (24, 5), (16, 8)], fill=(200, 60, 60, 200))
    return img

def make_well(base_tile):
    """Create well: base with water indication."""
    img = base_tile.copy()
    draw = ImageDraw.Draw(img)
    # Walls on sides
    draw.rectangle([4, 8, 8, 28], fill=(120, 110, 100, 255))
    draw.rectangle([24, 8, 28, 28], fill=(120, 110, 100, 255))
    # Water inside
    draw.rectangle([9, 16, 23, 28], fill=(40, 80, 160, 180))
    # Roof beam
    draw.rectangle([6, 6, 26, 8], fill=(110, 100, 90, 255))
    return img

def make_door(base_tile):
    """Create door: frame with gap."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    frame_color = (110, 100, 90, 255)
    # Left frame
    draw.rectangle([4, 0, 8, 31], fill=frame_color)
    # Right frame
    draw.rectangle([24, 0, 28, 31], fill=frame_color)
    # Top beam
    draw.rectangle([4, 0, 28, 4], fill=frame_color)
    # Door panel (slightly transparent)
    draw.rectangle([9, 5, 23, 31], fill=(80, 70, 65, 140))
    return img

def make_research_station(base_tile):
    """Create research station: terminal-like appearance."""
    img = base_tile.copy()
    draw = ImageDraw.Draw(img)
    # Screen
    draw.rectangle([8, 4, 24, 16], fill=(20, 40, 30, 255))
    draw.rectangle([10, 6, 22, 14], fill=(40, 200, 120, 200))
    # Blinking dots
    draw.rectangle([12, 8, 14, 10], fill=(100, 255, 150, 255))
    draw.rectangle([16, 10, 18, 12], fill=(100, 255, 150, 255))
    return img

# ============================================================
# Step 1: Build terrain atlas
# ============================================================
print("\nBuilding terrain atlas...")

# Pick tiles from tileset based on examination
# We'll use general mappings - solid blocks from row 0-1, platforms from row 2-3
terrain_atlas = Image.new("RGBA", (544, 32), (0, 0, 0, 0))

tile_map = {
    0: make_transparent(),                          # AIR
    1: get_tile(0, 0),                              # DIRT - main terrain
    2: darken_tile(get_tile(1, 0), 0.6),           # ROCK - darker terrain
    3: make_ladder(get_tile(0, 2)),                  # LADDER
    4: get_tile(2, 0),                              # BUILT_WALL
    5: tint_tile(get_tile(0, 0), (100, 200, 255, 255), 0.3),  # ORE - blue crystal tint
    6: darken_tile(get_tile(3, 0), 0.8),           # STORAGE_CRATE
    7: get_tile(0, 2),                              # BED - platform piece
    8: get_tile(1, 2),                              # FLOOR - thin platform
    9: make_door(get_tile(2, 1)),                   # DOOR
    10: make_torch(),                                # TORCH
    11: get_tile(4, 0),                              # PILLAR
    12: make_mushroom_farm(get_tile(0, 0)),          # MUSHROOM_FARM
    13: make_scavenger_post(get_tile(1, 1)),         # SCAVENGER_POST
    14: tint_tile(get_tile(0, 0), (30, 80, 180, 255), 0.45),  # WATER_SOURCE
    15: make_well(get_tile(2, 0)),                   # WELL
    16: make_research_station(get_tile(3, 1)),       # RESEARCH_STATION
}

for idx in range(17):
    tile = tile_map[idx]
    terrain_atlas.paste(tile, (idx * 32, 0))

out_terrain = os.path.join(BASE, "assets/sprites/tiles/terrain_atlas.png")
terrain_atlas.save(out_terrain)
print(f"Saved terrain atlas: {terrain_atlas.size} -> {out_terrain}")

# ============================================================
# Step 2: Build colonist spritesheet
# ============================================================
print("\nBuilding colonist spritesheet...")

sprite_base = os.path.join(BASE, "assets/imports/scifi/Sideview Sci-Fi - Patreon Collection/Sprites/cyberpunk-detective/PNG/spritesheets")

walk_sheet = Image.open(os.path.join(sprite_base, "walk.png")).convert("RGBA")
crouch_sheet = Image.open(os.path.join(sprite_base, "crouch.png")).convert("RGBA")
punch_sheet = Image.open(os.path.join(sprite_base, "punch.png")).convert("RGBA")
death_sheet = Image.open(os.path.join(sprite_base, "death.png")).convert("RGBA")

print(f"  walk: {walk_sheet.size}")
print(f"  crouch: {crouch_sheet.size}")
print(f"  punch: {punch_sheet.size}")
print(f"  death: {death_sheet.size}")

colonist = Image.new("RGBA", (384, 32), (0, 0, 0, 0))

def get_frame(sheet, frame_idx, frame_w=32, frame_h=32):
    """Extract a frame from a spritesheet."""
    return sheet.crop((frame_idx * frame_w, 0, (frame_idx + 1) * frame_w, frame_h))

def get_death_frame(sheet, frame_idx, frame_w=46, frame_h=32):
    """Extract frame from death sheet (46x32 frames), crop/center to 32x32."""
    frame = sheet.crop((frame_idx * frame_w, 0, (frame_idx + 1) * frame_w, frame_h))
    # Center the 46px wide frame into 32px
    result = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    offset_x = (32 - frame_w) // 2  # will be negative, so we crop from center
    if frame_w > 32:
        # Crop center 32 pixels
        crop_x = (frame_w - 32) // 2
        cropped = frame.crop((crop_x, 0, crop_x + 32, 32))
        result.paste(cropped, (0, 0))
    else:
        result.paste(frame, (-offset_x, 0))
    return result

# Frame layout: 12 frames total
# 0-1: idle (crouch frames 0-1)
# 2-5: walk (walk frames 1-4)
# 6-8: dig (punch frames 1-3)
# 9-10: eat (crouch frames 1-2)
# 11: fall (death frame 1, cropped to 32x32)

frames = []
frames.append(get_frame(crouch_sheet, 0))   # idle 0
frames.append(get_frame(crouch_sheet, 1))   # idle 1
frames.append(get_frame(walk_sheet, 1))     # walk 0
frames.append(get_frame(walk_sheet, 2))     # walk 1
frames.append(get_frame(walk_sheet, 3))     # walk 2
frames.append(get_frame(walk_sheet, 4))     # walk 3
frames.append(get_frame(punch_sheet, 1))    # dig 0
frames.append(get_frame(punch_sheet, 2))    # dig 1
frames.append(get_frame(punch_sheet, 3))    # dig 2
frames.append(get_frame(crouch_sheet, 1))   # eat 0
frames.append(get_frame(crouch_sheet, 2))   # eat 1
frames.append(get_death_frame(death_sheet, 1))  # fall

for i, frame in enumerate(frames):
    colonist.paste(frame, (i * 32, 0))

out_colonist = os.path.join(BASE, "assets/sprites/colonist/colonist_sheet.png")
colonist.save(out_colonist)
print(f"Saved colonist sheet: {colonist.size} -> {out_colonist}")

# ============================================================
# Step 3: Build designation atlas
# ============================================================
print("\nBuilding designation atlas...")

desig = Image.new("RGBA", (64, 32), (0, 0, 0, 0))
draw = ImageDraw.Draw(desig)

# Tile 0: Dig designation - red hazard X
draw.rectangle([0, 0, 31, 31], outline=(200, 40, 40, 180), width=2)
draw.line([2, 2, 29, 29], fill=(200, 40, 40, 160), width=2)
draw.line([29, 2, 2, 29], fill=(200, 40, 40, 160), width=2)
# Hazard stripes
for i in range(0, 32, 8):
    draw.rectangle([i, 0, i + 3, 1], fill=(200, 40, 40, 100))
    draw.rectangle([i, 30, i + 3, 31], fill=(200, 40, 40, 100))

# Tile 1: Build designation - green/cyan frame
draw.rectangle([32, 0, 63, 31], outline=(40, 200, 120, 180), width=2)
# Corner brackets
for cx, cy in [(34, 2), (58, 2), (34, 26), (58, 26)]:
    draw.rectangle([cx, cy, cx + 3, cy + 3], fill=(40, 200, 120, 200))
# Center dot
draw.rectangle([45, 13, 50, 18], fill=(40, 200, 120, 150))

out_desig = os.path.join(BASE, "assets/sprites/tiles/designation_atlas.png")
desig.save(out_desig)
print(f"Saved designation atlas: {desig.size} -> {out_desig}")

print("\nAll assets built successfully!")
