#!/usr/bin/env python3
"""
ANU v16 Story Expansion — Art-Directed Anime Dialogue Portrait Generator
Produces consistent 256x256 cel-shaded anime bust portraits (4x supersampled LANCZOS)
for 28 characters x 7 emotional expressions = 196 portraits in assets/portraits/<key>/<expr>.png.
"""
import math
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "assets", "portraits")
EXPRESSIONS = ["neutral", "happy", "angry", "surprised", "serious", "worried", "determined", "sad"]

# Canonical character specs (matching in-game models & anime designs)
CHARS = {
    "luffy":      {"bg": (190, 42, 46),  "skin": (244, 202, 168), "hair": (24, 24, 30),   "eye": (32, 28, 28),   "outfit": (212, 36, 42),  "accent": (242, 202, 62), "hair_type": "spiky_short", "hat": "straw", "marks": ["luffy_scar"]},
    "zoro":       {"bg": (34, 146, 76),  "skin": (240, 198, 164), "hair": (46, 152, 74),  "eye": (36, 44, 40),   "outfit": (28, 88, 52),   "accent": (182, 36, 40),  "hair_type": "zoro_spiky",  "hat": None,    "marks": ["zoro_scar", "earrings"]},
    "sanji":      {"bg": (44, 92, 168),  "skin": (244, 204, 172), "hair": (240, 200, 62), "eye": (36, 62, 108),  "outfit": (26, 28, 38),   "accent": (52, 122, 214), "hair_type": "sanji_swept", "hat": None,    "marks": ["sanji_brow", "goatee"]},
    "nami":       {"bg": (228, 118, 38), "skin": (248, 208, 178), "hair": (242, 110, 32), "eye": (122, 66, 30),  "outfit": (32, 174, 158), "accent": (244, 198, 56), "hair_type": "nami_wavy",   "hat": None,    "marks": ["lashes"]},
    "shanks":     {"bg": (158, 32, 38),  "skin": (238, 192, 158), "hair": (184, 30, 36),  "eye": (46, 40, 40),   "outfit": (28, 28, 36),   "accent": (234, 228, 216),"hair_type": "parted_mid",  "hat": None,    "marks": ["shanks_scars", "stubble"]},
    "whitebeard": {"bg": (166, 134, 54), "skin": (232, 184, 148), "hair": (244, 244, 248),"eye": (188, 154, 48), "outfit": (238, 238, 244),"accent": (224, 174, 46), "hair_type": "bandana",     "hat": "wb_band","marks": ["wb_mustache"]},
    "law":        {"bg": (196, 158, 32), "skin": (240, 198, 166), "hair": (22, 24, 32),   "eye": (174, 142, 60), "outfit": (26, 26, 34),   "accent": (244, 198, 32), "hair_type": "law_hat",     "hat": "law",   "marks": ["goatee", "tired_eyes"]},
    "naruto":     {"bg": (236, 128, 28), "skin": (246, 204, 170), "hair": (248, 210, 56), "eye": (42, 136, 232), "outfit": (238, 114, 26), "accent": (30, 32, 42),   "hair_type": "spiky_short", "hat": "konoha","marks": ["whiskers"]},
    "kakashi":    {"bg": (72, 108, 148), "skin": (238, 202, 174), "hair": (214, 220, 228),"eye": (46, 48, 56),   "outfit": (56, 98, 66),   "accent": (36, 44, 62),   "hair_type": "kakashi_tilt","hat": "konoha_tilt","marks": ["mask"]},
    "sasuke":     {"bg": (78, 56, 144),  "skin": (244, 208, 180), "hair": (22, 26, 46),   "eye": (212, 32, 38),  "outfit": (230, 234, 244),"accent": (112, 62, 174), "hair_type": "sasuke_spiky","hat": None,    "marks": ["sharingan"]},
    "sakura":     {"bg": (224, 106, 146),"skin": (248, 210, 184), "hair": (246, 144, 178),"eye": (42, 184, 88),  "outfit": (214, 36, 62),  "accent": (240, 240, 246),"hair_type": "bob",         "hat": "red_band","marks": ["lashes"]},
    "itachi":     {"bg": (128, 26, 34),  "skin": (240, 204, 180), "hair": (18, 18, 26),   "eye": (220, 26, 36),  "outfit": (22, 22, 28),   "accent": (218, 32, 36),  "hair_type": "long_frame",  "hat": "akatsuki_band","marks": ["sharingan", "itachi_lines"]},
    "gaara":      {"bg": (152, 62, 52),  "skin": (244, 214, 194), "hair": (164, 36, 36),  "eye": (66, 174, 168), "outfit": (138, 26, 36),  "accent": (230, 224, 208),"hair_type": "spiky_short", "hat": None,    "marks": ["gaara_kanji", "eyeliner"]},
    "madara":     {"bg": (118, 26, 44),  "skin": (238, 202, 174), "hair": (16, 16, 24),   "eye": (216, 32, 42),  "outfit": (174, 26, 36),  "accent": (38, 42, 72),   "hair_type": "wild_mane",   "hat": None,    "marks": ["sharingan"]},
    "goku":       {"bg": (232, 114, 24), "skin": (242, 196, 160), "hair": (18, 18, 24),   "eye": (24, 24, 30),   "outfit": (236, 108, 22), "accent": (32, 72, 178),  "hair_type": "goku_wild",   "hat": None,    "marks": []},
    "vegeta":     {"bg": (38, 72, 168),  "skin": (240, 194, 158), "hair": (18, 18, 24),   "eye": (24, 24, 30),   "outfit": (240, 240, 246),"accent": (234, 184, 42), "hair_type": "vegeta_flame","hat": None,    "marks": ["widows_peak"]},
    "gohan":      {"bg": (96, 46, 154),  "skin": (242, 200, 166), "hair": (18, 18, 24),   "eye": (24, 24, 30),   "outfit": (88, 42, 148),  "accent": (238, 238, 246),"hair_type": "gohan_spiky", "hat": None,    "marks": []},
    "piccolo":    {"bg": (56, 146, 62),  "skin": (92, 188, 76),   "hair": (242, 242, 248),"eye": (28, 28, 34),   "outfit": (242, 242, 248),"accent": (88, 42, 144),  "hair_type": "turban",      "hat": "turban","marks": ["antennae", "pointy_ears"]},
    "frieza":     {"bg": (122, 48, 174), "skin": (238, 236, 246), "hair": (118, 42, 174), "eye": (214, 26, 42),  "outfit": (234, 232, 244),"accent": (122, 42, 184), "hair_type": "frieza_dome", "hat": None,    "marks": ["frieza_lines"]},
    "trunks":     {"bg": (114, 96, 186), "skin": (242, 202, 172), "hair": (174, 154, 224),"eye": (46, 138, 214), "outfit": (46, 88, 194),  "accent": (26, 26, 34),   "hair_type": "parted_mid",  "hat": None,    "marks": []},
    "a18":        {"bg": (54, 114, 192), "skin": (248, 212, 188), "hair": (242, 214, 92), "eye": (42, 144, 234), "outfit": (52, 98, 188),  "accent": (236, 236, 242),"hair_type": "bob",         "hat": None,    "marks": ["lashes"]},
    # Story Opponents, Bosses & Key NPCs
    "lucci":      {"bg": (42, 48, 66),   "skin": (236, 196, 166), "hair": (22, 22, 28),   "eye": (196, 156, 42), "outfit": (24, 26, 34),   "accent": (224, 182, 46), "hair_type": "long_frame",  "hat": "tophat","marks": ["goatee"]},
    "cell":       {"bg": (46, 128, 72),  "skin": (112, 178, 86),  "hair": (24, 48, 32),   "eye": (218, 62, 122), "outfit": (46, 118, 56),  "accent": (118, 52, 164), "hair_type": "cell_crown",  "hat": None,    "marks": ["cell_lines"]},
    "buggy":      {"bg": (46, 122, 196), "skin": (244, 208, 184), "hair": (46, 164, 232), "eye": (36, 36, 44),   "outfit": (214, 38, 46),  "accent": (242, 242, 246),"hair_type": "long_frame",  "hat": "pirate","marks": ["clown_nose"]},
    "arlong":     {"bg": (32, 114, 164), "skin": (98, 168, 214),  "hair": (20, 22, 30),   "eye": (234, 198, 42), "outfit": (184, 92, 38),  "accent": (234, 204, 88), "hair_type": "spiky_short", "hat": None,    "marks": ["shark_nose"]},
    "zabuza":     {"bg": (68, 96, 112),  "skin": (226, 196, 176), "hair": (32, 34, 40),   "eye": (36, 36, 44),   "outfit": (48, 56, 68),   "accent": (226, 226, 232),"hair_type": "spiky_short", "hat": "mist",  "marks": ["bandage_mask"]},
    "shenron":    {"bg": (22, 116, 56),  "skin": (46, 168, 76),   "hair": (236, 188, 38), "eye": (228, 32, 32),  "outfit": (34, 134, 58),  "accent": (242, 204, 46), "hair_type": "dragon_horns","hat": None,    "marks": ["dragon_whiskers"]},
    "scout":      {"bg": (78, 94, 118),  "skin": (238, 200, 170), "hair": (86, 64, 46),   "eye": (54, 82, 126),  "outfit": (62, 82, 114),  "accent": (224, 186, 68), "hair_type": "spiky_short", "hat": None,    "marks": []},
}

MOOD_TINT = {
    "neutral":    (1.0, 1.0, 1.0),
    "happy":      (1.15, 1.12, 0.96),
    "angry":      (1.25, 0.72, 0.68),
    "surprised":  (1.12, 1.14, 1.18),
    "serious":    (0.76, 0.80, 0.92),
    "worried":    (0.78, 0.86, 1.08),
    "determined": (1.18, 0.96, 0.74),
    "sad":        (0.66, 0.76, 1.06),
}


def clamp_rgb(r, g, b):
    return (max(0, min(255, int(r))), max(0, min(255, int(g))), max(0, min(255, int(b))))


def shade(col, f):
    return clamp_rgb(col[0] * f, col[1] * f, col[2] * f)


def draw_portrait(key, spec, expr):
    S = 512  # 2x supersample -> LANCZOS to 256x256
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    dr = ImageDraw.Draw(img)

    # 1. Mood-tinted gradient anime backdrop + diagonal speedlines
    mt = MOOD_TINT[expr]
    bg0 = clamp_rgb(spec["bg"][0] * mt[0] * 0.55, spec["bg"][1] * mt[1] * 0.55, spec["bg"][2] * mt[2] * 0.55)
    bg1 = clamp_rgb(spec["bg"][0] * mt[0] * 1.15, spec["bg"][1] * mt[1] * 1.15, spec["bg"][2] * mt[2] * 1.15)
    for y in range(0, S, 4):
        t = y / float(S)
        c = clamp_rgb(bg0[0] + (bg1[0] - bg0[0]) * t, bg0[1] + (bg1[1] - bg0[1]) * t, bg0[2] + (bg1[2] - bg0[2]) * t)
        dr.rectangle([0, y, S, y + 4], fill=c + (255,))
    # Radial anime focus lines
    line_col = clamp_rgb(bg1[0] + 45, bg1[1] + 45, bg1[2] + 45) + (90,)
    for deg in range(0, 360, 18):
        rad = math.radians(deg)
        dr.line([(256 + math.cos(rad) * 140, 220 + math.sin(rad) * 140),
                 (256 + math.cos(rad) * 380, 220 + math.sin(rad) * 380)], fill=line_col, width=4)

    skin = spec["skin"]
    skin_sh = shade(skin, 0.80)
    hair = spec["hair"]
    hair_hi = shade(hair, 1.32) if sum(hair) > 100 else (72, 78, 96)
    outfit = spec["outfit"]
    accent = spec["accent"]
    ink = (22, 20, 28, 255)
    marks = spec.get("marks", [])

    # 2. Back hair layer for long hairstyles
    ht = spec["hair_type"]
    if ht in ("nami_wavy", "long_frame", "wild_mane", "bob"):
        w_ext = 155 if ht == "wild_mane" else 128
        dr.ellipse([256 - w_ext, 108, 256 + w_ext, 448], fill=hair + (255,), outline=ink, width=6)

    # 3. Shoulders & Outfit bust
    dr.polygon([(56, 512), (112, 366), (400, 366), (456, 512)], fill=outfit + (255,), outline=ink)
    dr.line([(56, 512), (112, 366), (400, 366), (456, 512)], fill=ink, width=7)
    # Collar / Scarf / Accent V-neck
    dr.polygon([(176, 366), (256, 466), (336, 366)], fill=accent + (255,), outline=ink)
    dr.line([(176, 366), (256, 466), (336, 366)], fill=ink, width=5)

    # 4. Neck + cel shadow
    dr.rectangle([218, 304, 294, 386], fill=skin + (255,), outline=ink, width=5)
    dr.polygon([(218, 304), (294, 304), (294, 344), (218, 330)], fill=skin_sh + (255,))

    # 5. Ears
    if "pointy_ears" in marks:
        dr.polygon([(136, 212), (96, 178), (144, 260)], fill=skin + (255,), outline=ink)
        dr.polygon([(376, 212), (416, 178), (368, 260)], fill=skin + (255,), outline=ink)
    else:
        dr.ellipse([126, 210, 160, 266], fill=skin + (255,), outline=ink, width=5)
        dr.ellipse([352, 210, 386, 266], fill=skin + (255,), outline=ink, width=5)
    if "earrings" in marks:
        for ey in (256, 268, 280):
            dr.ellipse([130, ey, 144, ey + 10], fill=(244, 206, 48, 255), outline=ink, width=2)

    # 6. Head (anime tapered jaw)
    head_poly = [
        (146, 190), (156, 128), (206, 98), (306, 98), (356, 128), (366, 190),
        (354, 262), (314, 316), (256, 334), (198, 316), (158, 262)
    ]
    dr.polygon(head_poly, fill=skin + (255,))
    dr.line(head_poly + [head_poly[0]], fill=ink, width=6)
    # Cel side shadow
    dr.polygon([(146, 190), (168, 190), (180, 272), (218, 316), (198, 316), (158, 262)], fill=skin_sh + (255,))

    # 7. Eyes (expression-driven!)
    eye_col = spec["eye"]
    for side in (-1, 1):
        ex = 256 + side * 48
        ey = 222
        ew = 28
        eh = 22 if expr == "surprised" else (15 if expr in ("angry", "serious", "determined") else 19)
        if "eyeliner" in marks:
            dr.ellipse([ex - ew - 5, ey - eh - 5, ex + ew + 5, ey + eh + 5], fill=(38, 32, 38, 255))
        if expr == "happy":
            # Joyful anime curved eyes
            dr.arc([ex - ew, ey - 14, ex + ew, ey + 18], 190, 350, fill=ink, width=7)
        else:
            dr.ellipse([ex - ew, ey - eh, ex + ew, ey + eh], fill=(252, 252, 255, 255), outline=ink, width=4)
            ir = 12 if expr != "surprised" else 9
            dr.ellipse([ex - ir, ey - ir, ex + ir, ey + ir], fill=eye_col + (255,), outline=ink, width=3)
            dr.ellipse([ex - 5, ey - 5, ex + 5, ey + 5], fill=(18, 16, 22, 255))
            dr.ellipse([ex - 8, ey - 9, ex - 2, ey - 3], fill=(255, 255, 255, 255))
            if "sharingan" in marks:
                dr.ellipse([ex - 9, ey - 9, ex + 9, ey + 9], outline=(18, 16, 22, 255), width=2)
            # Upper anime lash
            dr.line([(ex - ew - 2, ey - eh + 2), (ex + ew + 2, ey - eh + 2)], fill=ink, width=6 if "lashes" in marks else 4)

        # Eyebrows (expression-driven!)
        by = ey - eh - 14
        if expr == "angry":
            dr.line([(ex - side * 26, by + 10), (ex + side * 26, by - 12)], fill=ink, width=7)
        elif expr == "determined":
            dr.line([(ex - side * 26, by + 6), (ex + side * 26, by - 8)], fill=ink, width=7)
        elif expr == "worried":
            dr.line([(ex - side * 26, by - 10), (ex + side * 26, by + 8)], fill=ink, width=6)
        elif expr == "surprised":
            dr.arc([ex - 26, by - 22, ex + 26, by + 4], 195, 345, fill=ink, width=6)
        elif expr == "serious":
            dr.line([(ex - 26, by + 2), (ex + 26, by + 2)], fill=ink, width=7)
        else:
            dr.line([(ex - 24, by), (ex + 24, by - 2)], fill=ink, width=6)

    # 8. Nose & Character Facial Marks
    if "clown_nose" in marks:
        dr.ellipse([240, 236, 272, 268], fill=(228, 32, 36, 255), outline=ink, width=4)
    else:
        dr.line([(256, 240), (250, 258), (260, 260)], fill=ink, width=4)

    if "luffy_scar" in marks:
        dr.arc([186, 244, 232, 262], 15, 165, fill=(142, 42, 42, 255), width=4)
    if "zoro_scar" in marks:
        dr.line([(208, 186), (204, 258)], fill=(148, 52, 52, 255), width=5)
    if "shanks_scars" in marks:
        for dx in (-8, 0, 8):
            dr.line([(206 + dx, 186), (202 + dx, 256)], fill=(154, 44, 44, 255), width=4)
    if "whiskers" in marks:
        for dy in (-10, 0, 10):
            dr.line([(164, 254 + dy), (196, 258 + dy)], fill=ink, width=4)
            dr.line([(316, 258 + dy), (348, 254 + dy)], fill=ink, width=4)
    if "itachi_lines" in marks:
        dr.line([(206, 244), (218, 278)], fill=(116, 86, 78, 255), width=4)
        dr.line([(306, 244), (294, 278)], fill=(116, 86, 78, 255), width=4)
    if "gaara_kanji" in marks:
        dr.rectangle([188, 138, 224, 174], outline=(176, 26, 30, 255), width=4)
        dr.line([(194, 156), (218, 156)], fill=(176, 26, 30, 255), width=4)
        dr.line([(206, 142), (206, 170)], fill=(176, 26, 30, 255), width=4)
    if "frieza_lines" in marks or "cell_lines" in marks:
        lc = (122, 46, 168, 255) if "frieza_lines" in marks else (38, 62, 42, 255)
        dr.line([(198, 244), (198, 286)], fill=lc, width=5)
        dr.line([(314, 244), (314, 286)], fill=lc, width=5)
    if "wb_mustache" in marks:
        dr.polygon([(256, 274), (156, 294), (112, 246), (174, 266), (256, 262), (338, 266), (400, 246), (356, 294)],
                   fill=(248, 248, 252, 255), outline=ink)

    # 9. Mouth (expression-driven, unless masked!)
    my = 286
    if "mask" in marks or "bandage_mask" in marks:
        mc = (38, 44, 58, 255) if "mask" in marks else (228, 226, 222, 255)
        dr.polygon([(156, 246), (356, 246), (340, 316), (256, 336), (172, 316)], fill=mc, outline=ink)
    else:
        if expr == "happy":
            dr.pieslice([222, my - 12, 290, my + 26], 0, 180, fill=(198, 62, 68, 255), outline=ink, width=4)
            dr.rectangle([228, my - 4, 284, my + 6], fill=(252, 252, 255, 255))
        elif expr == "angry":
            dr.polygon([(224, my + 12), (238, my - 6), (274, my - 6), (288, my + 12)], fill=(184, 48, 56, 255), outline=ink)
            dr.line([(226, my + 4), (286, my + 4)], fill=(252, 252, 255, 255), width=4)
        elif expr == "surprised":
            dr.ellipse([238, my - 10, 274, my + 24], fill=(176, 54, 62, 255), outline=ink, width=4)
        elif expr == "worried":
            dr.arc([226, my, 286, my + 24], 200, 340, fill=ink, width=5)
        elif expr == "determined":
            dr.line([(228, my + 4), (258, my + 2), (284, my - 4)], fill=ink, width=5)
        elif expr == "serious":
            dr.line([(230, my + 2), (282, my + 2)], fill=ink, width=5)
        else:
            dr.arc([230, my - 8, 282, my + 14], 15, 165, fill=ink, width=5)

    if "goatee" in marks:
        dr.polygon([(240, 316), (272, 316), (256, 336)], fill=hair + (255,))

    # 10. Front Hair & Signature Hats/Headbands
    if ht == "frieza_dome":
        dr.pieslice([156, 76, 356, 210], 180, 360, fill=hair + (255,), outline=ink, width=5)
    elif ht == "turban":
        dr.ellipse([128, 54, 384, 190], fill=(246, 246, 250, 255), outline=ink, width=6)
        dr.ellipse([228, 128, 284, 168], fill=(214, 178, 52, 255), outline=ink, width=4)
        # Piccolo antennae
        dr.line([(220, 178), (206, 206)], fill=skin + (255,), width=7)
        dr.line([(292, 178), (306, 206)], fill=skin + (255,), width=7)
    elif ht == "cell_crown":
        dr.polygon([(152, 160), (144, 46), (218, 108), (294, 108), (368, 46), (360, 160)], fill=(26, 44, 30, 255), outline=ink)
        dr.ellipse([236, 118, 276, 152], fill=(122, 54, 172, 255), outline=ink, width=4)
    elif ht == "vegeta_flame":
        pts = [(146, 180), (138, 102), (176, 32), (222, 68), (256, 16), (290, 68), (336, 32), (374, 102), (366, 180),
               (330, 148), (294, 160), (256, 192), (218, 160), (182, 148)]
        dr.polygon(pts, fill=hair + (255,), outline=ink)
    elif ht == "goku_wild":
        pts = [(132, 194), (92, 126), (148, 118), (118, 52), (192, 84), (248, 24), (288, 76), (356, 44), (344, 106),
               (416, 118), (372, 186), (332, 156), (288, 182), (256, 150), (212, 182), (174, 154)]
        dr.polygon(pts, fill=hair + (255,), outline=ink)
    elif ht == "sanji_swept":
        pts = [(144, 186), (148, 92), (256, 68), (364, 96), (368, 194), (324, 166), (284, 174), (218, 266), (166, 244)]
        dr.polygon(pts, fill=hair + (255,), outline=ink)
    elif ht == "dragon_horns":
        dr.polygon([(176, 130), (136, 34), (210, 106)], fill=hair + (255,), outline=ink)
        dr.polygon([(336, 130), (376, 34), (302, 106)], fill=hair + (255,), outline=ink)
    else:
        # Crisp spiky / parted anime bangs
        pts = [(142, 192), (134, 114), (174, 68), (224, 58), (256, 44), (296, 60), (344, 72), (378, 118), (370, 192),
               (338, 152), (308, 186), (276, 148), (256, 190), (232, 148), (196, 186), (168, 152)]
        dr.polygon(pts, fill=hair + (255,), outline=ink)
        # Anime hair highlight arc
        dr.arc([182, 88, 330, 148], 200, 340, fill=hair_hi + (255,), width=7)

    # Hats & Headbands
    hat = spec.get("hat")
    if hat == "straw":
        dr.ellipse([86, 108, 426, 162], fill=(242, 204, 68, 255), outline=ink, width=6)
        dr.pieslice([144, 48, 368, 168], 180, 360, fill=(242, 204, 68, 255), outline=ink, width=6)
        dr.rectangle([148, 110, 364, 132], fill=(212, 34, 38, 255), outline=ink, width=4)
    elif hat == "law":
        dr.ellipse([126, 56, 386, 174], fill=(244, 242, 236, 255), outline=ink, width=6)
        for sx, sy in [(176, 98), (224, 86), (286, 94), (336, 108), (256, 126), (198, 136), (316, 140)]:
            dr.ellipse([sx - 12, sy - 9, sx + 12, sy + 9], fill=(26, 26, 32, 255))
    elif hat in ("konoha", "konoha_tilt", "akatsuki_band", "mist"):
        dr.rectangle([146, 132, 366, 164], fill=(32, 38, 56, 255), outline=ink, width=4)
        dr.rectangle([206, 134, 306, 162], fill=(198, 206, 218, 255), outline=ink, width=3)
        if hat == "akatsuki_band":
            dr.line([(212, 148), (300, 148)], fill=ink, width=5)
    elif hat == "wb_band":
        dr.pieslice([142, 66, 370, 186], 180, 360, fill=(28, 30, 38, 255), outline=ink, width=5)
    elif hat == "tophat":
        dr.rectangle([136, 114, 376, 134], fill=(26, 26, 32, 255), outline=ink, width=5)
        dr.rectangle([176, 26, 336, 118], fill=(26, 26, 32, 255), outline=ink, width=5)
    elif hat == "red_band":
        dr.rectangle([152, 126, 360, 148], fill=(214, 36, 52, 255), outline=ink, width=4)

    # 11. Comic emotion accents + gold portrait frame
    if expr == "angry":
        # Anime anger vein icon top-right
        dr.line([(396, 86), (416, 106)], fill=(238, 52, 52, 255), width=6)
        dr.line([(416, 86), (396, 106)], fill=(238, 52, 52, 255), width=6)
    elif expr == "worried":
        # Anime sweat drop
        dr.polygon([(386, 148), (374, 184), (398, 184)], fill=(116, 206, 252, 255), outline=ink)
        dr.ellipse([374, 174, 398, 198], fill=(116, 206, 252, 255), outline=ink, width=3)
    elif expr == "surprised":
        dr.rectangle([404, 62, 420, 116], fill=(252, 224, 62, 255), outline=ink, width=3)
        dr.ellipse([404, 124, 420, 140], fill=(252, 224, 62, 255), outline=ink, width=3)

    # Crisp anime border frame
    dr.rectangle([4, 4, S - 5, S - 5], outline=(244, 206, 72, 255), width=8)
    dr.rectangle([12, 12, S - 13, S - 13], outline=ink, width=4)

    out_img = img.resize((256, 256), Image.Resampling.LANCZOS)
    cdir = os.path.join(OUT_DIR, key)
    os.makedirs(cdir, exist_ok=True)
    out_img.save(os.path.join(cdir, f"{expr}.png"), "PNG", optimize=True)


def main():
    total = 0
    for key, spec in CHARS.items():
        for expr in EXPRESSIONS:
            draw_portrait(key, spec, expr)
            total += 1
    print(f"Generated {total} anime dialogue portraits ({len(CHARS)} characters x {len(EXPRESSIONS)} expressions) in {OUT_DIR}")


if __name__ == "__main__":
    main()
