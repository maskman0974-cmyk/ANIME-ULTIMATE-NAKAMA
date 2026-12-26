#!/usr/bin/env python3
"""
ANU Character Visual Fidelity & Rigging Production Pipeline (v11.0)
Builds production-quality sculpted anime 3D characters with canonical proportions,
UV-mapped anime face & outfit textures, multi-tuft sculpted hairstyles, layered
clothing/armor, iconic weapons, full 29-37 bone skeletons, 9 facial morph targets,
and 17 animations — benchmarked against models/hero_zoro.glb & hero_goku.glb.

Immutable backups preserved untouched: assets/characters/anu_v9/<Name>.glb
Production output:                     assets/characters/anu_v10_rigged/<Name>.glb
"""

import json
import math
import os
import sys

PAINT_ONLY = "--paint-only" in sys.argv
if not PAINT_ONLY:
    import bpy
    import bmesh
    from mathutils import Vector, Euler, Matrix
    REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    sys.path.insert(0, os.path.join(REPO_ROOT, "tools"))
    import rig_and_animate_characters as base_rig
else:
    from PIL import Image, ImageDraw
    REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))

OUT_DIR = os.path.join(REPO_ROOT, "assets", "characters", "anu_v10_rigged")
TEX_TMP = "/tmp/anu_char_textures_v11"
os.makedirs(OUT_DIR, exist_ok=True)
os.makedirs(TEX_TMP, exist_ok=True)


# ==============================================================================
# CANONICAL CHARACTER VISUAL SPECIFICATIONS (ALL 16 CHARACTERS)
# ==============================================================================
CHAR_SPECS = {
    "Sanji": {
        "build": "athletic", "height": 3.16, "shoulder_w": 0.44, "waist_w": 0.28, "hip_w": 0.32,
        "skin": (0.95, 0.78, 0.65), "hair": (0.94, 0.78, 0.24), "eye": (0.14, 0.24, 0.42),
        "torso_col": (0.09, 0.10, 0.14), "pants_col": (0.09, 0.10, 0.14), "boot_col": (0.07, 0.06, 0.06),
        "accent": (0.20, 0.48, 0.84), "accent2": (0.86, 0.74, 0.22),
        "hair_style": "sanji_swept", "outfit": "suit_tie", "weapon": None,
        "face_fx": ["sanji_brow", "goatee"], "scene_scale": 0.59,
    },
    "Nami": {
        "build": "female", "height": 3.00, "shoulder_w": 0.35, "waist_w": 0.21, "hip_w": 0.33,
        "skin": (0.97, 0.80, 0.68), "hair": (0.95, 0.42, 0.12), "eye": (0.48, 0.26, 0.12),
        "torso_col": (0.12, 0.68, 0.62), "pants_col": (0.16, 0.34, 0.68), "boot_col": (0.46, 0.24, 0.14),
        "accent": (0.95, 0.78, 0.22), "accent2": (0.18, 0.62, 0.94),
        "hair_style": "nami_wavy", "outfit": "nami_jeans", "weapon": "clima_tact",
        "face_fx": ["feminine_lashes"], "scene_scale": 0.57,
    },
    "Shanks": {
        "build": "athletic", "height": 3.24, "shoulder_w": 0.47, "waist_w": 0.30, "hip_w": 0.34,
        "skin": (0.93, 0.75, 0.61), "hair": (0.72, 0.11, 0.14), "eye": (0.18, 0.16, 0.16),
        "torso_col": (0.92, 0.90, 0.85), "pants_col": (0.28, 0.24, 0.18), "boot_col": (0.34, 0.20, 0.12),
        "accent": (0.74, 0.14, 0.16), "accent2": (0.08, 0.08, 0.11),
        "hair_style": "shanks_parted", "outfit": "pirate_cloak", "weapon": "gryphon_saber",
        "face_fx": ["shanks_scars", "stubble"], "scene_scale": 0.60,
    },
    "Whitebeard": {
        "build": "heavy", "height": 3.50, "shoulder_w": 0.62, "waist_w": 0.38, "hip_w": 0.42,
        "skin": (0.91, 0.72, 0.58), "hair": (0.96, 0.96, 0.98), "eye": (0.86, 0.74, 0.24),
        "torso_col": (0.91, 0.72, 0.58), "pants_col": (0.15, 0.16, 0.20), "boot_col": (0.10, 0.08, 0.08),
        "accent": (0.94, 0.94, 0.96), "accent2": (0.88, 0.68, 0.18),
        "hair_style": "whitebeard_bandana", "outfit": "yonko_coat", "weapon": "bisento",
        "face_fx": ["chest_scars", "stern_brows"], "scene_scale": 0.69,
    },
    "Trafalgar_Law": {
        "build": "athletic", "height": 3.22, "shoulder_w": 0.43, "waist_w": 0.27, "hip_w": 0.31,
        "skin": (0.94, 0.77, 0.64), "hair": (0.08, 0.09, 0.12), "eye": (0.68, 0.56, 0.24),
        "torso_col": (0.10, 0.10, 0.13), "pants_col": (0.16, 0.28, 0.52), "boot_col": (0.08, 0.08, 0.10),
        "accent": (0.96, 0.78, 0.12), "accent2": (0.94, 0.93, 0.90),
        "hair_style": "law_fur_hat", "outfit": "heart_coat", "weapon": "kikoku_nodachi",
        "face_fx": ["law_eyes", "goatee"], "scene_scale": 0.60,
    },
    "Sasuke": {
        "build": "athletic", "height": 3.10, "shoulder_w": 0.42, "waist_w": 0.27, "hip_w": 0.31,
        "skin": (0.95, 0.81, 0.70), "hair": (0.08, 0.10, 0.18), "eye": (0.82, 0.12, 0.14),
        "torso_col": (0.90, 0.91, 0.95), "pants_col": (0.13, 0.15, 0.26), "boot_col": (0.10, 0.11, 0.16),
        "accent": (0.44, 0.24, 0.68), "accent2": (0.18, 0.20, 0.34),
        "hair_style": "sasuke_spiky", "outfit": "sasuke_shinobi", "weapon": "kusanagi",
        "face_fx": ["sharingan"], "scene_scale": 0.58,
    },
    "Sakura": {
        "build": "female", "height": 2.96, "shoulder_w": 0.34, "waist_w": 0.22, "hip_w": 0.31,
        "skin": (0.97, 0.82, 0.72), "hair": (0.96, 0.56, 0.70), "eye": (0.16, 0.72, 0.34),
        "torso_col": (0.84, 0.14, 0.24), "pants_col": (0.14, 0.14, 0.18), "boot_col": (0.12, 0.12, 0.16),
        "accent": (0.94, 0.94, 0.96), "accent2": (0.84, 0.14, 0.24),
        "hair_style": "sakura_bob", "outfit": "sakura_kunoichi", "weapon": None,
        "face_fx": ["feminine_lashes"], "scene_scale": 0.56,
    },
    "Itachi": {
        "build": "athletic", "height": 3.16, "shoulder_w": 0.43, "waist_w": 0.28, "hip_w": 0.32,
        "skin": (0.94, 0.80, 0.70), "hair": (0.07, 0.07, 0.10), "eye": (0.86, 0.10, 0.14),
        "torso_col": (0.08, 0.08, 0.11), "pants_col": (0.12, 0.14, 0.22), "boot_col": (0.10, 0.12, 0.18),
        "accent": (0.86, 0.12, 0.14), "accent2": (0.68, 0.72, 0.76),
        "hair_style": "itachi_ponytail", "outfit": "akatsuki_cloak", "weapon": None,
        "face_fx": ["sharingan", "itachi_lines"], "scene_scale": 0.59,
    },
    "Gaara": {
        "build": "athletic", "height": 3.06, "shoulder_w": 0.41, "waist_w": 0.26, "hip_w": 0.30,
        "skin": (0.95, 0.84, 0.76), "hair": (0.64, 0.14, 0.14), "eye": (0.26, 0.68, 0.66),
        "torso_col": (0.54, 0.10, 0.14), "pants_col": (0.18, 0.14, 0.16), "boot_col": (0.14, 0.12, 0.14),
        "accent": (0.90, 0.88, 0.82), "accent2": (0.74, 0.58, 0.38),
        "hair_style": "gaara_spiky", "outfit": "gaara_kazekage", "weapon": None,
        "face_fx": ["gaara_kanji", "dark_eyeliner"], "scene_scale": 0.58,
    },
    "Madara": {
        "build": "heavy", "height": 3.24, "shoulder_w": 0.49, "waist_w": 0.31, "hip_w": 0.35,
        "skin": (0.93, 0.79, 0.68), "hair": (0.06, 0.06, 0.09), "eye": (0.84, 0.12, 0.16),
        "torso_col": (0.68, 0.10, 0.14), "pants_col": (0.12, 0.14, 0.24), "boot_col": (0.10, 0.10, 0.14),
        "accent": (0.14, 0.16, 0.28), "accent2": (0.86, 0.82, 0.70),
        "hair_style": "madara_wild", "outfit": "uchiha_armor", "weapon": "gunbai_fan",
        "face_fx": ["sharingan", "stern_brows"], "scene_scale": 0.61,
    },
    "Vegeta": {
        "build": "compact", "height": 2.98, "shoulder_w": 0.47, "waist_w": 0.29, "hip_w": 0.33,
        "skin": (0.94, 0.76, 0.62), "hair": (0.06, 0.06, 0.09), "eye": (0.08, 0.08, 0.10),
        "torso_col": (0.94, 0.94, 0.96), "pants_col": (0.12, 0.24, 0.68), "boot_col": (0.94, 0.94, 0.96),
        "accent": (0.92, 0.72, 0.16), "accent2": (0.12, 0.24, 0.68),
        "hair_style": "vegeta_flame", "outfit": "saiyan_armor", "weapon": None,
        "face_fx": ["saiyan_scowl"], "scene_scale": 0.57,
    },
    "Gohan": {
        "build": "athletic", "height": 3.12, "shoulder_w": 0.44, "waist_w": 0.28, "hip_w": 0.32,
        "skin": (0.95, 0.78, 0.65), "hair": (0.06, 0.06, 0.09), "eye": (0.08, 0.08, 0.10),
        "torso_col": (0.34, 0.16, 0.58), "pants_col": (0.34, 0.16, 0.58), "boot_col": (0.28, 0.16, 0.10),
        "accent": (0.84, 0.14, 0.16), "accent2": (0.94, 0.94, 0.97),
        "hair_style": "gohan_spiky", "outfit": "piccolo_gi_cape", "weapon": None,
        "face_fx": ["determined_brows"], "scene_scale": 0.59,
    },
    "Piccolo": {
        "build": "tall", "height": 3.38, "shoulder_w": 0.52, "waist_w": 0.31, "hip_w": 0.35,
        "skin": (0.32, 0.72, 0.28), "hair": (0.95, 0.95, 0.97), "eye": (0.10, 0.10, 0.12),
        "torso_col": (0.32, 0.15, 0.54), "pants_col": (0.32, 0.15, 0.54), "boot_col": (0.46, 0.26, 0.14),
        "accent": (0.95, 0.95, 0.97), "accent2": (0.88, 0.56, 0.62),
        "hair_style": "piccolo_turban", "outfit": "piccolo_mantle", "weapon": None,
        "face_fx": ["piccolo_ears", "stern_brows"], "scene_scale": 0.65,
    },
    "Frieza": {
        "build": "alien", "height": 2.86, "shoulder_w": 0.37, "waist_w": 0.23, "hip_w": 0.28,
        "skin": (0.94, 0.93, 0.97), "hair": (0.46, 0.16, 0.68), "eye": (0.84, 0.10, 0.16),
        "torso_col": (0.94, 0.93, 0.97), "pants_col": (0.94, 0.93, 0.97), "boot_col": (0.94, 0.93, 0.97),
        "accent": (0.48, 0.16, 0.72), "accent2": (0.76, 0.66, 0.84),
        "hair_style": "frieza_dome", "outfit": "frieza_bio", "weapon": None,
        "face_fx": ["frieza_marks"], "scene_scale": 0.55,
    },
    "Future_Trunks": {
        "build": "athletic", "height": 3.12, "shoulder_w": 0.43, "waist_w": 0.27, "hip_w": 0.31,
        "skin": (0.95, 0.79, 0.67), "hair": (0.68, 0.60, 0.88), "eye": (0.18, 0.54, 0.84),
        "torso_col": (0.18, 0.34, 0.76), "pants_col": (0.24, 0.26, 0.30), "boot_col": (0.88, 0.70, 0.14),
        "accent": (0.10, 0.10, 0.13), "accent2": (0.76, 0.16, 0.16),
        "hair_style": "trunks_parted", "outfit": "capsule_jacket", "weapon": "trunks_sword",
        "face_fx": ["determined_brows"], "scene_scale": 0.59,
    },
    "Android_18": {
        "build": "female", "height": 3.00, "shoulder_w": 0.35, "waist_w": 0.21, "hip_w": 0.32,
        "skin": (0.97, 0.83, 0.74), "hair": (0.95, 0.84, 0.36), "eye": (0.16, 0.56, 0.92),
        "torso_col": (0.20, 0.38, 0.74), "pants_col": (0.10, 0.10, 0.13), "boot_col": (0.34, 0.20, 0.12),
        "accent": (0.92, 0.92, 0.95), "accent2": (0.58, 0.34, 0.16),
        "hair_style": "a18_bob", "outfit": "denim_vest_skirt", "weapon": None,
        "face_fx": ["feminine_lashes"], "scene_scale": 0.57,
    },
}


# ==============================================================================
# PROCEDURAL ANIME TEXTURE PAINTER (PIL -> 512x512 PACKED PNG)
# ==============================================================================
def _rgb255(c):
    return (int(c[0] * 255), int(c[1] * 255), int(c[2] * 255))

def _shade(c, f):
    return (max(0, min(255, int(c[0] * 255 * f))), max(0, min(255, int(c[1] * 255 * f))), max(0, min(255, int(c[2] * 255 * f))))

def paint_face_texture(char_name, spec):
    """Paint a crisp 512x512 anime face texture (cylindrical front UV: u=0.5 front center, v=0.5 eye line)."""
    W, H = 512, 512
    skin = _rgb255(spec["skin"])
    skin_sh = _shade(spec["skin"], 0.86)
    eye_col = _rgb255(spec["eye"])
    hair_col = _rgb255(spec["hair"])
    fx = set(spec.get("face_fx", []))

    img = Image.new("RGB", (W, H), skin)
    d = ImageDraw.Draw(img)

    # Soft anime cel-shaded nose bridge & subtle under-lip accent (no harsh chin band)
    d.polygon([(252, 260), (260, 260), (262, 310), (249, 310)], fill=skin_sh)
    d.line([(256, 262), (253, 306), (259, 310)], fill=_shade(spec["skin"], 0.72), width=3)

    # Subtle cheek blush for female characters
    if "feminine_lashes" in fx:
        blush = (min(255, skin[0]), max(0, skin[1] - 28), max(0, skin[2] - 22))
        d.ellipse([155, 290, 210, 315], fill=blush)
        d.ellipse([302, 290, 357, 315], fill=blush)

    # Gaara dark eye rings & forehead kanji
    if "dark_eyeliner" in fx:
        d.ellipse([156, 222, 232, 286], fill=(42, 34, 38))
        d.ellipse([280, 222, 356, 286], fill=(42, 34, 38))
    if "gaara_kanji" in fx:
        # Crisp stylized crimson 愛 mark on upper-right forehead (x~292, y~140)
        kc = (176, 22, 24)
        d.line([(282, 134), (314, 134)], fill=kc, width=4)
        d.line([(286, 144), (310, 144)], fill=kc, width=3)
        d.rectangle([285, 149, 311, 160], outline=kc, width=3)
        d.line([(298, 134), (298, 174)], fill=kc, width=3)
        d.line([(284, 165), (312, 165)], fill=kc, width=3)
        d.line([(286, 174), (310, 164)], fill=kc, width=3)

    # Stylized anime eyes (left eye cx=200, right eye cx=312, cy=252)
    for side, cx in ((-1, 198), (1, 314)):
        ew = 30
        eh = 20 if "feminine_lashes" in fx else (14 if "saiyan_scowl" in fx or "stern_brows" in fx else 17)
        # Eye white (sclera)
        d.polygon([
            (cx - ew, 250), (cx - ew + 8, 250 - eh), (cx + ew - 6, 250 - eh + 2),
            (cx + ew, 252), (cx + ew - 8, 250 + eh), (cx - ew + 8, 250 + eh - 2)
        ], fill=(248, 249, 252))
        # Upper anime eyeliner (bold dark arc)
        d.line([(cx - ew - 3, 251), (cx - ew + 7, 250 - eh - 2), (cx + ew - 5, 250 - eh), (cx + ew + 3, 252)], fill=(18, 16, 20), width=6)
        if "feminine_lashes" in fx:
            wing_x = cx - ew - 9 if side == -1 else cx + ew + 9
            d.line([(cx + side * ew, 248), (wing_x, 238)], fill=(18, 16, 20), width=5)
        d.line([(cx - ew + 8, 250 + eh), (cx + ew - 8, 250 + eh)], fill=(45, 40, 44), width=2)

        # Colored iris + pupil + anime catchlight
        ir = 14 if "feminine_lashes" in fx else 12
        d.ellipse([cx - ir, 250 - ir, cx + ir, 250 + ir], fill=eye_col, outline=(18, 16, 20), width=2)
        pr = 6
        d.ellipse([cx - pr, 250 - pr, cx + pr, 250 + pr], fill=(14, 12, 16))
        if "sharingan" in fx:
            # Crimson ring + 3 tomoe dots!
            d.ellipse([cx - 10, 240, cx + 10, 260], outline=(24, 10, 12), width=2)
            for ta in (0, 120, 240):
                tx = cx + int(math.cos(math.radians(ta)) * 9)
                ty = 250 + int(math.sin(math.radians(ta)) * 9)
                d.ellipse([tx - 2, ty - 2, tx + 2, ty + 2], fill=(16, 8, 10))
        # Dual crisp anime white catchlights
        d.ellipse([cx - 7, 242, cx - 1, 248], fill=(255, 255, 255))
        d.ellipse([cx + 4, 253, cx + 7, 256], fill=(255, 255, 255))

        # Character-specific eyebrows
        brow_c = (28, 22, 18) if char_name not in ("Nami", "Sakura", "Gaara", "Shanks", "Future_Trunks") else _shade(spec["hair"], 0.72)
        if "sanji_brow" in fx:
            d.line([(cx - 24, 218), (cx + 18, 218)], fill=brow_c, width=4)
            # Signature swirl curl on outer brow
            d.arc([cx + 12, 210, cx + 28, 226], 0, 300, fill=brow_c, width=3)
        elif "saiyan_scowl" in fx or "stern_brows" in fx:
            inner_y = 228
            outer_y = 212
            p_in = (cx + 22, inner_y) if side == -1 else (cx - 22, inner_y)
            p_out = (cx - 28, outer_y) if side == -1 else (cx + 28, outer_y)
            d.line([p_out, p_in], fill=brow_c, width=7)
        else:
            p_in = (cx + 22, 222) if side == -1 else (cx - 22, 222)
            p_out = (cx - 26, 218) if side == -1 else (cx + 26, 218)
            d.line([p_out, p_in], fill=brow_c, width=5)

    # Shanks 3 vertical claw scars over left eye (viewer right = x~314)
    if "shanks_scars" in fx:
        sc = (146, 54, 52)
        for dx in (-12, 0, 12):
            d.line([(312 + dx, 198), (308 + dx, 294)], fill=sc, width=4)

    # Itachi signature tear-trough stress lines under eyes
    if "itachi_lines" in fx:
        lc = _shade(spec["skin"], 0.56)
        d.line([(212, 268), (222, 314)], fill=lc, width=3)
        d.line([(300, 268), (290, 314)], fill=lc, width=3)

    # Law cool under-eye shadows
    if "law_eyes" in fx:
        lc = _shade(spec["skin"], 0.62)
        d.arc([168, 250, 226, 276], 15, 165, fill=lc, width=3)
        d.arc([286, 250, 344, 276], 15, 165, fill=lc, width=3)

    # Frieza signature purple cheek lines & lipstick accent
    if "frieza_marks" in fx:
        fc = (118, 44, 162)
        d.line([(186, 274), (192, 344)], fill=fc, width=5)
        d.line([(326, 274), (320, 344)], fill=fc, width=5)
        d.polygon([(234, 344), (278, 344), (272, 354), (240, 354)], fill=fc)
    else:
        # Expressive crisp anime mouth line + slight shadow below lower lip
        d.line([(234, 346), (256, 350), (278, 346)], fill=(64, 32, 30), width=4)
        d.line([(246, 360), (266, 360)], fill=skin_sh, width=3)

    # Goatee / stubble (Sanji, Law, Shanks)
    if "goatee" in fx:
        gc = (38, 32, 26) if char_name == "Trafalgar_Law" else _shade(spec["hair"], 0.65)
        d.polygon([(242, 372), (270, 372), (256, 404)], fill=gc)
    if "stubble" in fx:
        st = _shade(spec["skin"], 0.74)
        for sx in range(218, 296, 8):
            d.ellipse([sx, 364, sx + 3, 368], fill=st)

    tex_path = os.path.join(TEX_TMP, f"{char_name}_face.png")
    img.save(tex_path)
    return tex_path


def paint_outfit_texture(char_name, spec):
    """Paint a crisp 512x512 outfit detail texture (Akatsuki clouds, Heart Pirates trim, suit tie, etc.)."""
    W, H = 512, 512
    base = _rgb255(spec["torso_col"])
    base_sh = _shade(spec["torso_col"], 0.80)
    acc = _rgb255(spec["accent"])
    acc2 = _rgb255(spec["accent2"])
    outfit = spec["outfit"]

    img = Image.new("RGB", (W, H), base)
    d = ImageDraw.Draw(img)

    # Subtle fabric vertical shading / cel folds only on cloth outfits (never on bare skin, armor, or bio-skin)
    if outfit not in ("frieza_bio", "yonko_coat", "nami_jeans", "saiyan_armor", "uchiha_armor"):
        for x in range(0, W, 64):
            d.rectangle([x, 0, x + 12, H], fill=base_sh)

    if outfit == "akatsuki_cloak":
        # Crisp red-outlined Akatsuki clouds across black cloak!
        for cx, cy in [(90, 120), (256, 210), (410, 140), (140, 340), (340, 370), (256, 430)]:
            d.ellipse([cx - 38, cy - 18, cx + 10, cy + 20], fill=acc, outline=(245, 245, 248), width=3)
            d.ellipse([cx - 8, cy - 26, cx + 42, cy + 16], fill=acc, outline=(245, 245, 248), width=3)
            d.ellipse([cx - 20, cy - 12, cx + 22, cy + 16], fill=acc)
        # Center red inner lining strip
        d.rectangle([244, 0, 268, H], fill=acc)
    elif outfit == "suit_tie":
        # Double-breasted black suit with blue dress shirt V, black tie & gold buttons!
        d.polygon([(216, 40), (296, 40), (256, 245)], fill=acc)  # Blue shirt V
        d.polygon([(246, 52), (266, 52), (263, 232), (256, 248), (249, 232)], fill=(18, 18, 22))  # Black tie
        d.line([(216, 40), (256, 245), (296, 40)], fill=(34, 36, 46), width=8)  # Suit lapels
        for bx in (224, 288):
            for by in (250, 315, 380):
                d.ellipse([bx - 8, by - 8, bx + 8, by + 8], fill=acc2)
    elif outfit == "heart_coat":
        # Law's black & yellow Heart Pirates coat with yellow bottom bands & dark spots
        d.rectangle([0, 330, W, H], fill=acc)
        for sx in range(28, W, 64):
            d.ellipse([sx - 12, 360, sx + 12, 384], fill=(20, 20, 24))
            d.ellipse([sx + 16, 415, sx + 38, 437], fill=(20, 20, 24))
        # Center yellow Jolly Roger chest emblem
        d.ellipse([222, 130, 290, 198], fill=acc, outline=(20, 20, 24), width=4)
        d.ellipse([236, 150, 250, 164], fill=(20, 20, 24))
        d.ellipse([262, 150, 276, 164], fill=(20, 20, 24))
        d.arc([234, 156, 278, 188], 10, 170, fill=(20, 20, 24), width=4)
    elif outfit == "saiyan_armor":
        # Vegeta white Saiyan armor with horizontal gold chest ribs & dark trim
        d.rectangle([0, 0, W, H], fill=(242, 242, 248))
        for ry in range(110, 330, 46):
            d.rectangle([70, ry, W - 70, ry + 26], fill=acc, outline=(80, 62, 24), width=3)
        d.rectangle([0, 0, W, 65], fill=acc2)
        d.rectangle([0, 410, W, H], fill=acc2)
    elif outfit == "uchiha_armor":
        # Madara crimson layered samurai plates with dark lacing
        for ry in range(40, H, 64):
            d.rectangle([0, ry, W, ry + 54], fill=base, outline=(36, 12, 16), width=5)
            for lx in range(32, W, 64):
                d.line([(lx, ry + 10), (lx, ry + 48)], fill=(26, 26, 34), width=5)
    elif outfit == "capsule_jacket":
        # Trunks blue denim jacket with black tank V, pockets & Capsule Corp badge!
        d.rectangle([216, 0, 296, H], fill=(22, 22, 28))  # Black inner tank top
        d.rectangle([136, 160, 196, 225], fill=base_sh, outline=(28, 44, 96), width=4)
        d.rectangle([316, 160, 376, 225], fill=base_sh, outline=(28, 44, 96), width=4)
        # White Capsule Corp emblem circle on sleeve/chest
        d.ellipse([326, 90, 376, 140], fill=(248, 248, 252), outline=(22, 22, 28), width=3)
        d.text((340, 108), "CC", fill=(22, 22, 28))
    elif outfit == "denim_vest_skirt":
        # Android 18 denim vest over crisp black inner shirt + silver buttons
        d.rectangle([232, 0, 280, H], fill=(24, 24, 28))
        for by in (120, 200, 280, 360):
            d.ellipse([214, by - 7, 228, by + 7], fill=(216, 220, 230))
            d.ellipse([284, by - 7, 298, by + 7], fill=(216, 220, 230))
    elif outfit == "yonko_coat":
        # Whitebeard bare scarred muscular chest + crimson pec definition
        skin_sh = _shade(spec["skin"], 0.80)
        d.arc([140, 120, 250, 230], 0, 180, fill=skin_sh, width=6)
        d.arc([262, 120, 372, 230], 0, 180, fill=skin_sh, width=6)
        # Iconic diagonal chest scars
        d.line([(165, 115), (275, 275)], fill=(154, 62, 58), width=8)
        d.line([(290, 150), (355, 235)], fill=(154, 62, 58), width=6)
    elif outfit == "sasuke_shinobi":
        # Crisp white open V chest showing skin + high collar trim
        sk = _rgb255(spec["skin"])
        d.polygon([(224, 30), (288, 30), (256, 230)], fill=sk)
        d.line([(224, 30), (256, 230), (288, 30)], fill=(160, 165, 182), width=6)
    elif outfit == "sakura_kunoichi":
        # Red sleeveless cheongsam with crisp white collar trim & Haruno circle crest on back
        d.line([(190, 60), (256, 130), (322, 60)], fill=(248, 248, 252), width=10)
        d.rectangle([0, 440, W, 470], fill=(248, 248, 252))
        d.ellipse([40, 140, 108, 208], outline=(248, 248, 252), width=8)
    elif outfit == "nami_jeans":
        # Nami teal/gold striped bikini top over warm skin torso
        sk = _rgb255(spec["skin"])
        d.rectangle([0, 0, W, H], fill=sk)
        d.rectangle([0, 95, W, 240], fill=base)
        for sy in range(112, 230, 32):
            d.rectangle([0, sy, W, sy + 12], fill=(245, 245, 248))
        d.rectangle([0, 420, W, H], fill=_rgb255(spec["pants_col"]))
        d.rectangle([0, 405, W, 430], fill=acc)
    elif outfit == "pirate_cloak":
        # Shanks open white pirate shirt showing chest + crimson sash at bottom
        sk = _rgb255(spec["skin"])
        d.polygon([(228, 30), (284, 30), (256, 210)], fill=sk)
        d.rectangle([0, 385, W, H], fill=acc)
    elif outfit in ("piccolo_gi_cape", "piccolo_mantle"):
        # Deep purple martial arts gi with V-neck overlap & red waist sash
        sk = _rgb255(spec["skin"])
        d.polygon([(226, 24), (286, 24), (256, 175)], fill=sk)
        d.line([(214, 24), (256, 185), (298, 24)], fill=_shade(spec["torso_col"], 0.62), width=10)
        d.rectangle([0, 390, W, H], fill=(214, 38, 42))
    elif outfit == "gaara_kazekage":
        # Crimson Kazekage tunic with diagonal white gourd sash across chest!
        d.polygon([(120, 0), (175, 0), (380, H), (325, H)], fill=acc)
        d.line([(120, 0), (325, H)], fill=(160, 154, 142), width=4)
        d.line([(175, 0), (380, H)], fill=(160, 154, 142), width=4)
    elif outfit == "frieza_bio":
        # Porcelain white with glossy purple chest carapace oval
        d.ellipse([166, 95, 346, 265], fill=acc, outline=(80, 26, 128), width=6)
        d.ellipse([195, 118, 255, 165], fill=(168, 94, 214))

    tex_path = os.path.join(TEX_TMP, f"{char_name}_outfit.png")
    img.save(tex_path)
    return tex_path


# ==============================================================================
# MATERIAL BUILDERS
# ==============================================================================
def make_mat(name, color, roughness=0.72, metallic=0.0, tex_path=None):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    if tex_path and os.path.exists(tex_path):
        tex = nt.nodes.new("ShaderNodeTexImage")
        img = bpy.data.images.load(tex_path, check_existing=False)
        img.pack()
        tex.image = img
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    else:
        bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
    return mat


# ==============================================================================
# SCULPTED ANIME MESH PRIMITIVES (LOFTED ANATOMY, HEAD, HAIR, CLOTHING, WEAPONS)
# ==============================================================================
def _assign_cyl_uv(me, z_min, z_max, front_y_neg=True):
    """Assign clean cylindrical front-facing UV (u=0.5 faces -Y front, v=1 top, v=0 bottom)."""
    uv_layer = me.uv_layers.new(name="UVMap") if not me.uv_layers else me.uv_layers[0]
    span_z = max(1e-4, z_max - z_min)
    for poly in me.polygons:
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            ang = math.atan2(co.x, -co.y) if front_y_neg else math.atan2(co.x, co.y)
            u = 0.5 + ang / (2.0 * math.pi)
            v = max(0.02, min(0.98, (co.z - z_min) / span_z))
            uv_layer.data[li].uv = (u, v)

def _assign_box_uv(me):
    uv_layer = me.uv_layers.new(name="UVMap") if not me.uv_layers else me.uv_layers[0]
    for poly in me.polygons:
        n = poly.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            if az >= ax and az >= ay:
                uv = (co.x * 0.5 + 0.5, co.y * 0.5 + 0.5)
            elif ax >= ay:
                uv = (co.y * 0.5 + 0.5, co.z * 0.33)
            else:
                uv = (co.x * 0.5 + 0.5, co.z * 0.33)
            uv_layer.data[li].uv = uv

def _finalize_obj(name, bm, mat, role_list, role, uv_mode="box", uv_z=(0.0, 1.0)):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name + "_Mesh")
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = True
    if mat is not None:
        me.materials.append(mat)
    if uv_mode == "cyl":
        _assign_cyl_uv(me, uv_z[0], uv_z[1])
    else:
        _assign_box_uv(me)
    obj = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(obj)
    role_list.append((role, obj))
    return obj

def build_loft_tube(name, rings, segs, mat, role_list, role, cap_bot=True, cap_top=True, uv_mode="box"):
    """
    Create a smooth organic lofted 3D mesh from rings:
      each ring = (cx, cy, cz, rx, ry, back_flat_factor, front_pinch)
    """
    bm = bmesh.new()
    ring_verts = []
    zs = [r[2] for r in rings]
    for r in rings:
        cx, cy, cz, rx, ry = r[0], r[1], r[2], r[3], r[4]
        pinch = r[5] if len(r) > 5 else 0.0
        verts = []
        for s in range(segs):
            a = (2.0 * math.pi * s) / segs
            # a=0 -> +X, a=pi/2 -> +Y (back), a=3pi/2 -> -Y (front)
            px = math.cos(a) * rx
            py = math.sin(a) * ry
            if pinch != 0.0 and py < 0:
                # Taper front chin / chest slightly
                px *= (1.0 - pinch * (-py / max(1e-4, ry)))
            verts.append(bm.verts.new((cx + px, cy + py, cz)))
        ring_verts.append(verts)
    for ri in range(len(ring_verts) - 1):
        r0, r1 = ring_verts[ri], ring_verts[ri + 1]
        for s in range(segs):
            sn = (s + 1) % segs
            bm.faces.new((r0[s], r0[sn], r1[sn], r1[s]))
    if cap_bot:
        bm.faces.new(list(reversed(ring_verts[0])))
    if cap_top:
        bm.faces.new(ring_verts[-1])
    return _finalize_obj(name, bm, mat, role_list, role, uv_mode=uv_mode, uv_z=(min(zs), max(zs)))


def build_anime_head(name, z_neck_top, head_h, head_rx, head_ry, mat_face, role_list):
    """Sculpted anime head with tapered chin, jawline, cheeks, forehead, and cranium (front faces -Y)."""
    # Rings from chin (z0) to crown top (z0 + head_h)
    z0 = z_neck_top
    rings = [
        (0.0, -0.04, z0 + head_h * 0.00, head_rx * 0.24, head_ry * 0.24, 0.22),  # pointed anime chin
        (0.0, -0.02, z0 + head_h * 0.14, head_rx * 0.62, head_ry * 0.64, 0.20),  # jaw taper
        (0.0, -0.01, z0 + head_h * 0.30, head_rx * 0.88, head_ry * 0.88, 0.14),  # lower cheek
        (0.0,  0.00, z0 + head_h * 0.48, head_rx * 0.98, head_ry * 0.98, 0.08),  # eye / cheekbone plane
        (0.0,  0.01, z0 + head_h * 0.68, head_rx * 1.00, head_ry * 1.02, 0.02),  # brow / temple
        (0.0,  0.02, z0 + head_h * 0.86, head_rx * 0.86, head_ry * 0.90, 0.00),  # upper cranium
        (0.0,  0.02, z0 + head_h * 0.97, head_rx * 0.48, head_ry * 0.52, 0.00),  # crown cap
        (0.0,  0.02, z0 + head_h * 1.02, head_rx * 0.14, head_ry * 0.16, 0.00),  # top apex
    ]
    obj = build_loft_tube(name, rings, 24, mat_face, role_list, "head", cap_bot=True, cap_top=True, uv_mode="cyl")
    # Remap front face cylindrical UV cleanly so eye line sits at v=0.51 and front spans u=0.25..0.75
    me = obj.data
    uv_layer = me.uv_layers[0]
    for poly in me.polygons:
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            ang = math.atan2(co.x, -co.y)  # 0 at front (-Y), +/-pi at back
            u = 0.5 + (ang / math.pi) * 0.42
            t_z = (co.z - z0) / max(1e-4, head_h)
            v = max(0.04, min(0.96, 1.0 - (0.08 + (1.0 - t_z) * 0.84)))
            # Note: PIL image y=0 is top -> UV v=1 is top! So eye line (t_z=0.50) maps to v=0.50 (PIL y=256)!
            uv_layer.data[li].uv = (max(0.02, min(0.98, u)), max(0.02, min(0.98, t_z)))
    return obj


def build_hair_tuft(name, pts, mat, role_list, role):
    """
    Build a sculpted tapered 3D anime hair lock along 3D control points:
      pts = list of (Vector(x,y,z), radius_x, radius_y)
    """
    bm = bmesh.new()
    segs = 8
    rings = []
    for idx, (pt, rx, ry) in enumerate(pts):
        if idx < len(pts) - 1:
            tang = (pts[idx + 1][0] - pt).normalized()
        else:
            tang = (pt - pts[idx - 1][0]).normalized()
        up = Vector((0, 0, 1)) if abs(tang.z) < 0.92 else Vector((1, 0, 0))
        side = tang.cross(up).normalized()
        bi = side.cross(tang).normalized()
        verts = []
        for s in range(segs):
            a = (2.0 * math.pi * s) / segs
            off = side * (math.cos(a) * rx) + bi * (math.sin(a) * ry)
            verts.append(bm.verts.new(pt + off))
        rings.append(verts)
    for ri in range(len(rings) - 1):
        r0, r1 = rings[ri], rings[ri + 1]
        for s in range(segs):
            sn = (s + 1) % segs
            bm.faces.new((r0[s], r0[sn], r1[sn], r1[s]))
    bm.faces.new(list(reversed(rings[0])))
    bm.faces.new(rings[-1])
    return _finalize_obj(name, bm, mat, role_list, role)


def build_facial_controls(z_head, head_h, head_rx, head_ry, spec, mats, role_list):
    """
    Build sleek 3D eyelid/brow/pupil/mouth controls tucked flush against the sculpted anime face
    so the painted anime eyes stay razor-sharp at rest while all 9 morph targets visibly animate!
    """
    eye_z = z_head + head_h * 0.50
    brow_z = z_head + head_h * 0.62
    mouth_z = z_head + head_h * 0.25
    front_y = -head_ry * 0.90

    def small_ellipsoid(name, center, radii, mat, role):
        bm = bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=8, v_segments=5, radius=1.0)
        for v in bm.verts:
            v.co = Vector((center[0] + v.co.x * radii[0], center[1] + v.co.y * radii[1], center[2] + v.co.z * radii[2]))
        return _finalize_obj(name, bm, mat, role_list, role)

    for side, s in (("l", 1.0), ("r", -1.0)):
        ex = s * head_rx * 0.34
        small_ellipsoid(f"Eye_{side}", (ex, front_y + 0.015, eye_z), (head_rx * 0.11, 0.008, head_h * 0.042), mats["white"], f"eye_{side}")
        small_ellipsoid(f"Pupil_{side}", (ex, front_y + 0.010, eye_z), (head_rx * 0.06, 0.007, head_h * 0.036), mats["eye"], f"pupil_{side}")
        small_ellipsoid(f"Brow_{side}", (ex, front_y - 0.004, brow_z), (head_rx * 0.18, 0.010, head_h * 0.018), mats["brow"], f"brow_{side}")

    small_ellipsoid("Mouth", (0.0, front_y + 0.012, mouth_z), (head_rx * 0.14, 0.008, head_h * 0.015), mats["mouth"], "mouth")


def build_hairstyle(char_name, z_head, head_h, head_rx, head_ry, spec, mats, role_list):
    """Build unmistakable canonical 3D sculpted anime hairstyles, hats, headbands & Namekian antennae!"""
    style = spec["hair_style"]
    hmat = mats["hair"]
    acc_mat = mats["accent"]
    acc2_mat = mats["accent2"]
    cz_top = z_head + head_h * 0.96
    cz_mid = z_head + head_h * 0.56

    # Base fitted hair skullcap (for characters with hair)
    if style not in ("frieza_dome", "piccolo_turban", "whitebeard_bandana"):
        cap_rings = [
            (0.0, 0.04, z_head + head_h * 0.56, head_rx * 1.07, head_ry * 1.08),
            (0.0, 0.03, z_head + head_h * 0.78, head_rx * 1.09, head_ry * 1.10),
            (0.0, 0.02, z_head + head_h * 0.96, head_rx * 0.84, head_ry * 0.88),
            (0.0, 0.02, z_head + head_h * 1.08, head_rx * 0.30, head_ry * 0.32),
        ]
        build_loft_tube("HairCap", cap_rings, 18, hmat, role_list, "hair_crown")

    if style == "sanji_swept":
        # Swept golden blonde volume + iconic long bangs curving down over left eye (+X)
        for i, dx in enumerate((-0.14, -0.05, 0.04, 0.13, 0.19)):
            drop = 0.24 if dx > 0.02 else 0.11
            build_hair_tuft(f"SanjiBang_{i}", [
                (Vector((dx * 0.6, -0.04, cz_top + 0.03)), 0.065, 0.045),
                (Vector((dx + 0.04, -head_ry * 1.04, cz_mid + 0.10)), 0.058, 0.032),
                (Vector((dx + 0.06, -head_ry * 1.02, cz_mid + 0.12 - drop)), 0.012, 0.010),
            ], hmat, role_list, "hair_bang")
        # Layered back hair
        for i, ang in enumerate((-0.7, -0.35, 0.0, 0.35, 0.7)):
            build_hair_tuft(f"SanjiBack_{i}", [
                (Vector((math.sin(ang) * 0.14, 0.08, cz_top)), 0.075, 0.06),
                (Vector((math.sin(ang) * 0.22, head_ry * 1.10, cz_mid)), 0.070, 0.05),
                (Vector((math.sin(ang) * 0.19, head_ry * 0.96, z_head - 0.02)), 0.018, 0.015),
            ], hmat, role_list, "hair_back")

    elif style == "nami_wavy":
        # Lush wavy orange anime hair sweeping down to shoulders + side bangs
        for i, ang in enumerate((-1.15, -0.82, -0.45, 0.0, 0.45, 0.82, 1.15)):
            sx = math.sin(ang) * (head_rx * 1.12)
            sy = math.cos(ang) * (head_ry * 1.06)
            build_hair_tuft(f"NamiWave_{i}", [
                (Vector((sx * 0.55, sy * 0.45, cz_top + 0.02)), 0.082, 0.06),
                (Vector((sx * 1.08, sy * 1.05, cz_mid - 0.02)), 0.085, 0.06),
                (Vector((sx * 1.18, sy * 1.12, z_head - 0.14)), 0.074, 0.05),
                (Vector((sx * 1.02, sy * 1.00, z_head - 0.34)), 0.018, 0.014),
            ], hmat, role_list, "hair_back")
        for s in (-1.0, 1.0):
            build_hair_tuft(f"NamiSide_{s}", [
                (Vector((s * 0.11, -0.08, cz_top)), 0.065, 0.042),
                (Vector((s * head_rx * 1.08, -head_ry * 0.72, cz_mid)), 0.055, 0.038),
                (Vector((s * head_rx * 1.02, -head_ry * 0.55, z_head - 0.18)), 0.014, 0.012),
            ], hmat, role_list, "hair_side_l" if s > 0 else "hair_side_r")

    elif style == "shanks_parted":
        # Tousled crimson red parted hair with center-parted bangs & back locks
        for i, (dx, dz) in enumerate(((-0.15, 0.15), (-0.07, 0.16), (0.07, 0.16), (0.15, 0.15))):
            build_hair_tuft(f"ShanksBang_{i}", [
                (Vector((dx * 0.5, -0.02, cz_top + 0.04)), 0.068, 0.044),
                (Vector((dx * 1.1, -head_ry * 1.04, cz_mid + 0.08)), 0.054, 0.032),
                (Vector((dx * 1.25, -head_ry * 0.98, cz_mid - dz * 0.55)), 0.012, 0.010),
            ], hmat, role_list, "hair_bang")
        for i, ang in enumerate((-1.0, -0.5, 0.0, 0.5, 1.0)):
            build_hair_tuft(f"ShanksBack_{i}", [
                (Vector((math.sin(ang) * 0.15, 0.08, cz_top)), 0.08, 0.06),
                (Vector((math.sin(ang) * 0.25, head_ry * 1.15, cz_mid - 0.04)), 0.07, 0.05),
                (Vector((math.sin(ang) * 0.22, head_ry * 1.05, z_head - 0.12)), 0.016, 0.014),
            ], hmat, role_list, "hair_back")

    elif style == "whitebeard_bandana":
        # Black pirate bandana + iconic HUGE white crescent moon mustache!
        band_rings = [
            (0.0, 0.02, z_head + head_h * 0.64, head_rx * 1.07, head_ry * 1.08),
            (0.0, 0.02, z_head + head_h * 0.86, head_rx * 1.06, head_ry * 1.07),
            (0.0, 0.02, z_head + head_h * 1.04, head_rx * 0.65, head_ry * 0.68),
            (0.0, 0.02, z_head + head_h * 1.10, head_rx * 0.18, head_ry * 0.20),
        ]
        build_loft_tube("WB_Bandana", band_rings, 18, mats["pants"], role_list, "hat")
        # Bandana knot tails in back
        for s in (-1.0, 1.0):
            build_hair_tuft(f"WB_Tie_{s}", [
                (Vector((0.0, head_ry * 1.05, z_head + head_h * 0.72)), 0.04, 0.03),
                (Vector((s * 0.12, head_ry * 1.32, z_head + head_h * 0.56)), 0.05, 0.02),
                (Vector((s * 0.18, head_ry * 1.46, z_head + head_h * 0.36)), 0.015, 0.01),
            ], mats["pants"], role_list, "hair_back")
        # Iconic giant white crescent mustache sweeping outward & upward!
        mz = z_head + head_h * 0.33
        my = -head_ry * 0.96
        for s in (-1.0, 1.0):
            build_hair_tuft(f"WB_Mustache_{s}", [
                (Vector((s * 0.02, my, mz)), 0.042, 0.036),
                (Vector((s * 0.20, my - 0.02, mz - 0.02)), 0.056, 0.042),
                (Vector((s * 0.42, my + 0.02, mz + 0.05)), 0.044, 0.034),
                (Vector((s * 0.58, my + 0.08, mz + 0.19)), 0.012, 0.010),
            ], mats["hair"], role_list, "hair_bang")

    elif style == "law_fur_hat":
        # Iconic fuzzy white spotted fur cap!
        hat_rings = [
            (0.0, 0.00, z_head + head_h * 0.64, head_rx * 1.24, head_ry * 1.26),
            (0.0, 0.00, z_head + head_h * 0.88, head_rx * 1.32, head_ry * 1.34),
            (0.0, 0.00, z_head + head_h * 1.12, head_rx * 1.26, head_ry * 1.28),
            (0.0, 0.00, z_head + head_h * 1.28, head_rx * 0.88, head_ry * 0.90),
            (0.0, 0.00, z_head + head_h * 1.34, head_rx * 0.24, head_ry * 0.24),
        ]
        hpath = os.path.join(TEX_TMP, "law_hat.png")
        hat_mat = make_mat("LawHatMat", (0.94, 0.93, 0.90), roughness=0.88, tex_path=hpath if os.path.exists(hpath) else None)
        build_loft_tube("LawHat", hat_rings, 20, hat_mat, role_list, "hat", uv_mode="cyl")
        # Dark sideburns peeking under hat
        for s in (-1.0, 1.0):
            build_hair_tuft(f"LawSideburn_{s}", [
                (Vector((s * head_rx * 0.98, -0.02, z_head + head_h * 0.66)), 0.036, 0.032),
                (Vector((s * head_rx * 0.94, -0.04, z_head + head_h * 0.34)), 0.014, 0.012),
            ], hmat, role_list, "hair_side_l" if s > 0 else "hair_side_r")

    elif style == "sasuke_spiky":
        # Duckbutt back spikes + long face-framing Uchiha bangs!
        for i, (dx, dy, dz) in enumerate(((-0.22, 0.24, 0.16), (-0.11, 0.32, 0.24), (0.0, 0.36, 0.26), (0.11, 0.32, 0.24), (0.22, 0.24, 0.16), (-0.16, 0.30, -0.04), (0.16, 0.30, -0.04))):
            build_hair_tuft(f"SasukeSpike_{i}", [
                (Vector((dx * 0.4, 0.06, cz_mid + 0.08)), 0.072, 0.060),
                (Vector((dx * 0.9, dy * 0.75, cz_mid + dz * 0.65)), 0.054, 0.044),
                (Vector((dx * 1.45, dy * 1.30, cz_mid + dz * 1.25)), 0.012, 0.010),
            ], hmat, role_list, "hair_back")
        for s in (-1.0, 1.0):
            build_hair_tuft(f"SasukeBang_{s}", [
                (Vector((s * 0.12, -0.08, cz_top)), 0.056, 0.038),
                (Vector((s * head_rx * 0.88, -head_ry * 0.98, cz_mid)), 0.048, 0.028),
                (Vector((s * head_rx * 0.66, -head_ry * 0.94, z_head - 0.02)), 0.010, 0.009),
            ], hmat, role_list, "hair_side_l" if s > 0 else "hair_side_r")
        build_hair_tuft("SasukeFrontBang", [
            (Vector((0.0, -0.06, cz_top + 0.02)), 0.060, 0.038),
            (Vector((-0.02, -head_ry * 1.02, cz_mid + 0.08)), 0.044, 0.026),
            (Vector((-0.03, -head_ry * 1.00, cz_mid - 0.04)), 0.010, 0.009),
        ], hmat, role_list, "hair_bang")

    elif style == "sakura_bob":
        # Sleek pink bob + red forehead protector band!
        band_rings = [
            (0.0, 0.00, z_head + head_h * 0.68, head_rx * 1.09, head_ry * 1.10),
            (0.0, 0.00, z_head + head_h * 0.80, head_rx * 1.09, head_ry * 1.10),
        ]
        build_loft_tube("SakuraBand", band_rings, 20, acc2_mat, role_list, "headband")
        for i, ang in enumerate((-1.1, -0.75, -0.35, 0.0, 0.35, 0.75, 1.1)):
            sx = math.sin(ang) * (head_rx * 1.08)
            sy = math.cos(ang) * (head_ry * 1.06)
            build_hair_tuft(f"SakuraBob_{i}", [
                (Vector((sx * 0.55, sy * 0.45, cz_top + 0.02)), 0.075, 0.055),
                (Vector((sx * 1.06, sy * 1.04, cz_mid - 0.02)), 0.072, 0.048),
                (Vector((sx * 0.92, sy * 0.94, z_head - 0.04)), 0.016, 0.014),
            ], hmat, role_list, "hair_back")
        for s in (-1.0, 1.0):
            build_hair_tuft(f"SakuraSide_{s}", [
                (Vector((s * 0.12, -0.06, cz_top)), 0.052, 0.036),
                (Vector((s * head_rx * 1.02, -head_ry * 0.74, cz_mid)), 0.048, 0.030),
                (Vector((s * head_rx * 0.80, -head_ry * 0.65, z_head + 0.02)), 0.012, 0.010),
            ], hmat, role_list, "hair_side_l" if s > 0 else "hair_side_r")

    elif style == "itachi_ponytail":
        # Konoha slashed metal forehead protector + long front locks + low ponytail!
        band_rings = [
            (0.0, 0.00, z_head + head_h * 0.66, head_rx * 1.08, head_ry * 1.09),
            (0.0, 0.00, z_head + head_h * 0.79, head_rx * 1.08, head_ry * 1.09),
        ]
        build_loft_tube("ItachiBand", band_rings, 20, mats["pants"], role_list, "headband")
        # Silver metal plate on forehead
        bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts:
            v.co = Vector((v.co.x * 0.16, -head_ry * 1.10 + v.co.y * 0.03, z_head + head_h * 0.73 + v.co.z * 0.065))
        _finalize_obj("ItachiPlate", bm, acc2_mat, role_list, "headband")
        # Low ponytail in back
        build_hair_tuft("ItachiPonytail", [
            (Vector((0.0, head_ry * 1.05, cz_mid)), 0.075, 0.065),
            (Vector((0.0, head_ry * 1.24, z_head - 0.12)), 0.062, 0.052),
            (Vector((0.0, head_ry * 1.20, z_head - 0.44)), 0.018, 0.015),
        ], hmat, role_list, "hair_back")
        # Long cheek-framing strands
        for s in (-1.0, 1.0):
            build_hair_tuft(f"ItachiLock_{s}", [
                (Vector((s * 0.12, -0.06, cz_top)), 0.048, 0.032),
                (Vector((s * head_rx * 0.90, -head_ry * 0.94, cz_mid - 0.06)), 0.040, 0.024),
                (Vector((s * head_rx * 0.76, -head_ry * 0.90, z_head - 0.14)), 0.010, 0.008),
            ], hmat, role_list, "hair_side_l" if s > 0 else "hair_side_r")

    elif style == "gaara_spiky":
        # Natural tousled short spiky crimson Kazekage hair sweeping outward & sideways (NOT a vertical comb!)
        gaara_tufts = [
            (-0.18, -0.04, 0.06, -0.26, -0.08, -0.04),
            (-0.14,  0.06, 0.12, -0.28,  0.10,  0.04),
            (-0.08,  0.10, 0.16, -0.16,  0.20,  0.10),
            ( 0.02,  0.08, 0.18,  0.08,  0.18,  0.14),
            ( 0.12,  0.06, 0.15,  0.24,  0.14,  0.08),
            ( 0.18, -0.02, 0.10,  0.28, -0.04, -0.02),
            (-0.10, -0.10, 0.08, -0.16, -head_ry * 1.05, -0.06),
            ( 0.00, -0.10, 0.10, -0.02, -head_ry * 1.02,  0.00),
            ( 0.10, -0.10, 0.08,  0.18, -head_ry * 1.02, -0.04),
        ]
        for i, (x0, y0, z0, x1, y1, z1) in enumerate(gaara_tufts):
            build_hair_tuft(f"GaaraTuft_{i}", [
                (Vector((x0 * 0.65, y0 * 0.65, cz_top - 0.04)), 0.072, 0.054),
                (Vector(((x0 + x1) * 0.55, (y0 + y1) * 0.55, cz_top + z0 * 0.5)), 0.052, 0.038),
                (Vector((x1, y1, cz_top + z1)), 0.012, 0.010),
            ], hmat, role_list, "hair_spike")

    elif style == "madara_wild":
        # Massive wild cascading spiky jet-black Uchiha mane!
        for i in range(11):
            ang = -1.45 + i * 0.29
            sx = math.sin(ang)
            sy = math.cos(ang)
            build_hair_tuft(f"MadaraMane_{i}", [
                (Vector((sx * 0.14, sy * 0.10, cz_top + 0.04)), 0.095, 0.075),
                (Vector((sx * 0.36, sy * 0.28 + 0.08, cz_mid)), 0.092, 0.070),
                (Vector((sx * 0.44, sy * 0.36 + 0.14, z_head - 0.24)), 0.068, 0.052),
                (Vector((sx * 0.38, sy * 0.34 + 0.16, z_head - 0.56)), 0.016, 0.014),
            ], hmat, role_list, "hair_back")
        for s in (-1.0, 1.0):
            build_hair_tuft(f"MadaraBang_{s}", [
                (Vector((s * 0.09, -0.06, cz_top + 0.02)), 0.060, 0.038),
                (Vector((s * head_rx * 0.92, -head_ry * 1.02, cz_mid - 0.04)), 0.052, 0.030),
                (Vector((s * head_rx * 0.78, -head_ry * 0.96, z_head - 0.16)), 0.012, 0.010),
            ], hmat, role_list, "hair_bang")

    elif style == "vegeta_flame":
        # Iconic steep widow's-peak tall flame-spiky Saiyan hair!
        # Widow's peak center V down forehead
        build_hair_tuft("VegetaWidowPeak", [
            (Vector((0.0, -head_ry * 0.82, z_head + head_h * 0.92)), 0.075, 0.048),
            (Vector((0.0, -head_ry * 0.99, z_head + head_h * 0.70)), 0.020, 0.014),
        ], hmat, role_list, "hair_bang")
        # Tall sculpted flame hair spires curving inward at apex
        flame_specs = [
            (0.00, 0.02, 0.54, 0.14, 0.12),
            (-0.14, 0.00, 0.44, 0.11, 0.10), ( 0.14, 0.00, 0.44, 0.11, 0.10),
            (-0.22, 0.08, 0.32, 0.10, 0.09), ( 0.22, 0.08, 0.32, 0.10, 0.09),
            (-0.12, 0.14, 0.42, 0.11, 0.10), ( 0.12, 0.14, 0.42, 0.11, 0.10),
            (0.00, 0.18, 0.46, 0.12, 0.10),
        ]
        for i, (dx, dy, h_add, rx, ry) in enumerate(flame_specs):
            build_hair_tuft(f"VegetaFlame_{i}", [
                (Vector((dx * 0.75, dy * 0.65, cz_top - 0.08)), rx, ry),
                (Vector((dx * 1.15, dy * 1.05, cz_top + h_add * 0.55)), rx * 0.78, ry * 0.75),
                (Vector((dx * 0.65, dy * 0.95, cz_top + h_add)), 0.014, 0.012),
            ], hmat, role_list, "hair_spike")

    elif style == "gohan_spiky":
        # Spiky Saiyan hair + iconic single forehead bang!
        build_hair_tuft("GohanForeheadBang", [
            (Vector((0.02, -0.06, cz_top + 0.04)), 0.056, 0.036),
            (Vector((0.04, -head_ry * 1.06, cz_mid + 0.06)), 0.044, 0.024),
            (Vector((0.02, -head_ry * 1.04, cz_mid - 0.08)), 0.010, 0.008),
        ], hmat, role_list, "hair_bang")
        for i, (dx, dy, h_add) in enumerate((
            (0.0, 0.02, 0.36), (-0.18, 0.04, 0.28), (0.18, 0.04, 0.28),
            (-0.24, 0.14, 0.18), (0.24, 0.14, 0.18), (-0.12, 0.20, 0.30), (0.12, 0.20, 0.30), (0.0, 0.24, 0.24)
        )):
            build_hair_tuft(f"GohanSpike_{i}", [
                (Vector((dx * 0.6, dy * 0.6, cz_top - 0.06)), 0.095, 0.082),
                (Vector((dx * 1.25, dy * 1.15, cz_top + h_add * 0.55)), 0.065, 0.056),
                (Vector((dx * 1.45, dy * 1.35, cz_top + h_add)), 0.012, 0.010),
            ], hmat, role_list, "hair_spike")

    elif style == "piccolo_turban":
        # Crisp white wrapped Namekian turban + sculpted curved green Namekian antennae!
        turb_rings = [
            (0.0, 0.00, z_head + head_h * 0.66, head_rx * 1.26, head_ry * 1.28),
            (0.0, 0.00, z_head + head_h * 0.88, head_rx * 1.36, head_ry * 1.38),
            (0.0, 0.00, z_head + head_h * 1.10, head_rx * 1.24, head_ry * 1.26),
            (0.0, 0.00, z_head + head_h * 1.24, head_rx * 0.86, head_ry * 0.88),
            (0.0, 0.00, z_head + head_h * 1.30, head_rx * 0.28, head_ry * 0.30),
        ]
        build_loft_tube("PiccoloTurban", turb_rings, 20, mats["accent"], role_list, "hat")
        # Iconic curved Namekian green antennae emerging from brow below turban!
        for s in (-1.0, 1.0):
            build_hair_tuft(f"PiccoloAntenna_{s}", [
                (Vector((s * 0.06, -head_ry * 0.96, z_head + head_h * 0.66)), 0.018, 0.018),
                (Vector((s * 0.14, -head_ry * 1.28, z_head + head_h * 0.72)), 0.014, 0.014),
                (Vector((s * 0.19, -head_ry * 1.46, z_head + head_h * 0.64)), 0.009, 0.009),
            ], mats["skin"], role_list, "hair_bang")

    elif style == "frieza_dome":
        # Glossy purple cranial bio-dome sitting cleanly on Frieza's porcelain head!
        dome_rings = [
            (0.0, 0.01, z_head + head_h * 0.68, head_rx * 0.94, head_ry * 0.96),
            (0.0, 0.01, z_head + head_h * 0.90, head_rx * 0.88, head_ry * 0.90),
            (0.0, 0.01, z_head + head_h * 1.04, head_rx * 0.56, head_ry * 0.58),
            (0.0, 0.01, z_head + head_h * 1.10, head_rx * 0.14, head_ry * 0.16),
        ]
        build_loft_tube("FriezaDome", dome_rings, 20, mats["accent"], role_list, "head_crest")

    elif style == "trunks_parted":
        # Iconic center-parted lavender-lilac anime bangs & sleek layered undercut!
        for s in (-1.0, 1.0):
            for k, (ox, oz) in enumerate(((0.08, 0.10), (0.16, 0.16), (0.21, 0.12))):
                build_hair_tuft(f"TrunksPart_{s}_{k}", [
                    (Vector((s * 0.02, -0.04, cz_top + 0.03)), 0.062, 0.042),
                    (Vector((s * ox, -head_ry * 1.02 + k * 0.03, cz_mid + 0.04)), 0.056, 0.034),
                    (Vector((s * (ox + 0.04), -head_ry * 0.86 + k * 0.05, cz_mid - oz)), 0.012, 0.010),
                ], hmat, role_list, "hair_bang" if k == 0 else ("hair_side_l" if s > 0 else "hair_side_r"))
        for i, ang in enumerate((-0.8, -0.4, 0.0, 0.4, 0.8)):
            build_hair_tuft(f"TrunksBack_{i}", [
                (Vector((math.sin(ang) * 0.14, 0.06, cz_top)), 0.075, 0.058),
                (Vector((math.sin(ang) * 0.24, head_ry * 1.08, cz_mid)), 0.068, 0.046),
                (Vector((math.sin(ang) * 0.20, head_ry * 0.94, z_head + 0.04)), 0.016, 0.014),
            ], hmat, role_list, "hair_back")

    elif style == "a18_bob":
        # Sleek blonde angled bob tucked behind left ear with sweeping right-side bang!
        for i, ang in enumerate((-1.05, -0.7, -0.35, 0.0, 0.35, 0.7, 1.05)):
            sx = math.sin(ang) * (head_rx * 1.06)
            sy = math.cos(ang) * (head_ry * 1.04)
            build_hair_tuft(f"A18Bob_{i}", [
                (Vector((sx * 0.55, sy * 0.45, cz_top + 0.02)), 0.074, 0.052),
                (Vector((sx * 1.05, sy * 1.02, cz_mid - 0.02)), 0.070, 0.044),
                (Vector((sx * 0.90, sy * 0.92, z_head - 0.06)), 0.016, 0.014),
            ], hmat, role_list, "hair_back")
        # Iconic long angled right-side bang sweeping across brow
        build_hair_tuft("A18BangR", [
            (Vector((0.06, -0.06, cz_top + 0.02)), 0.064, 0.040),
            (Vector((-head_rx * 0.72, -head_ry * 1.02, cz_mid + 0.02)), 0.056, 0.030),
            (Vector((-head_rx * 0.96, -head_ry * 0.80, z_head - 0.04)), 0.012, 0.010),
        ], hmat, role_list, "hair_side_r")
        build_hair_tuft("A18BangL", [
            (Vector((0.10, -0.02, cz_top + 0.02)), 0.056, 0.036),
            (Vector((head_rx * 1.04, -0.02, cz_mid)), 0.046, 0.030),
            (Vector((head_rx * 0.92, 0.04, z_head - 0.04)), 0.012, 0.010),
        ], hmat, role_list, "hair_side_l")


def build_outfit_extras(char_name, dims, spec, mats, role_list):
    """Add layered 3D clothing elements: capes, coats, Saiyan shoulder pads, sashes, skirts, sand gourd, Frieza tail!"""
    outfit = spec["outfit"]
    z_pelvis = dims["z_pelvis"]
    z_waist = dims["z_waist"]
    z_chest = dims["z_chest"]
    z_sh = dims["z_sh"]
    sw = dims["sw"]
    ww = dims["ww"]
    hw = dims["hw"]

    # Flowing 3D cape / back coat panel for Shanks, Whitebeard, Gohan, Piccolo, Sanji (suit coattail), and Itachi (Akatsuki cloak back)
    if outfit in ("pirate_cloak", "yonko_coat", "piccolo_gi_cape", "piccolo_mantle", "suit_tie", "akatsuki_cloak"):
        c_mat = mats["accent"] if outfit in ("yonko_coat", "piccolo_mantle") else (mats["accent2"] if outfit in ("pirate_cloak", "piccolo_gi_cape") else (mats["outfit_tex"] if outfit == "akatsuki_cloak" else mats["torso"]))
        cape_z_top = z_waist + 0.12 if outfit == "suit_tie" else (z_sh + 0.06)
        cape_z_bot = 1.05 if outfit == "suit_tie" else (0.56 if outfit in ("yonko_coat", "piccolo_mantle", "akatsuki_cloak") else 0.76)
        # Curved flowing cape panel behind shoulders/back
        bm = bmesh.new()
        rows, cols = 8, 7
        grid = []
        for r in range(rows):
            t = r / float(rows - 1)
            z = cape_z_top * (1.0 - t) + cape_z_bot * t
            w0 = ww * 0.96 if outfit == "suit_tie" else (sw * 0.96)
            w1 = hw * 1.15 if outfit == "suit_tie" else (sw * 1.48)
            half_w = w0 * (1.0 - t) + w1 * t
            y_base = (0.18 + (0.10 if outfit == "suit_tie" else 0.22) * t)
            row_v = []
            for c in range(cols):
                u = (c / float(cols - 1)) * 2.0 - 1.0
                x = u * half_w
                y = y_base - (1.0 - u * u) * (0.04 * (1.0 - t)) + math.sin(u * math.pi * 2.0) * 0.03 * t
                row_v.append(bm.verts.new((x, y, z)))
            grid.append(row_v)
        for r in range(rows - 1):
            for c in range(cols - 1):
                bm.faces.new((grid[r][c], grid[r][c+1], grid[r+1][c+1], grid[r+1][c]))
        bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.035)
        _finalize_obj("Cape", bm, c_mat, role_list, "cape", uv_mode="cyl" if outfit == "akatsuki_cloak" else "box", uv_z=(cape_z_bot, cape_z_top))

    # Weighted white shoulder mantle (Piccolo & Gohan)
    if outfit in ("piccolo_mantle", "piccolo_gi_cape"):
        m_mat = mats["accent"] if outfit == "piccolo_mantle" else mats["accent2"]
        for s in (-1.0, 1.0):
            bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
            for v in bm.verts:
                px = s * (sw * 0.82 + v.co.x * 0.24)
                py = v.co.y * 0.30
                pz = z_sh + 0.04 + v.co.z * 0.14 + (0.06 if (v.co.x * s) > 0 else 0.0)
                v.co = Vector((px, py, pz))
            _finalize_obj(f"MantlePad_{s}", bm, m_mat, role_list, "armor_shoulder_l" if s > 0 else "armor_shoulder_r")
        # Mantle collar around neck
        build_loft_tube("MantleCollar", [
            (0.0, 0.02, z_sh - 0.04, sw * 0.84, 0.22),
            (0.0, 0.02, z_sh + 0.10, sw * 0.62, 0.18),
        ], 16, m_mat, role_list, "collar")

    # Vegeta Saiyan battle armor shoulder flaps + waist plates
    if outfit == "saiyan_armor":
        for s in (-1.0, 1.0):
            bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
            for v in bm.verts:
                px = s * (sw * 0.90 + v.co.x * 0.22)
                py = v.co.y * 0.26
                pz = z_sh + 0.06 + v.co.z * 0.06 + (0.07 if (v.co.x * s) > 0 else 0.0)
                v.co = Vector((px, py, pz))
            _finalize_obj(f"SaiyanPad_{s}", bm, mats["torso"], role_list, "armor_shoulder_l" if s > 0 else "armor_shoulder_r")
        # Gold waist armor flaps
        build_loft_tube("SaiyanBelt", [
            (0.0, 0.0, z_pelvis - 0.08, hw * 1.14, 0.22),
            (0.0, 0.0, z_pelvis + 0.10, ww * 1.12, 0.21),
        ], 16, mats["accent"], role_list, "pelvis")

    # Whitebeard gold epaulettes & crimson Yonko sash
    if outfit == "yonko_coat":
        for s in (-1.0, 1.0):
            bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
            for v in bm.verts:
                v.co = Vector((s * (sw * 0.94) + v.co.x * 0.18, v.co.y * 0.20, z_sh + 0.08 + v.co.z * 0.07))
            _finalize_obj(f"WB_Epaulette_{s}", bm, mats["accent2"], role_list, "armor_shoulder_l" if s > 0 else "armor_shoulder_r")
        build_loft_tube("WB_Sash", [
            (0.0, 0.0, z_pelvis - 0.04, hw * 1.08, 0.28),
            (0.0, 0.0, z_pelvis + 0.16, ww * 1.08, 0.27),
        ], 16, make_mat("WBSashMat", (0.76, 0.14, 0.16)), role_list, "pelvis")

    # Madara crimson samurai shoulder pauldrons & thigh tassets
    if outfit == "uchiha_armor":
        for s in (-1.0, 1.0):
            bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
            for v in bm.verts:
                v.co = Vector((s * (sw * 0.95) + v.co.x * 0.18, v.co.y * 0.26, z_sh + 0.02 + v.co.z * 0.16))
            _finalize_obj(f"MadaraPauldron_{s}", bm, mats["torso"], role_list, "armor_shoulder_l" if s > 0 else "armor_shoulder_r")
        build_loft_tube("MadaraTassets", [
            (0.0, 0.0, z_pelvis - 0.34, hw * 1.24, 0.24),
            (0.0, 0.0, z_pelvis + 0.08, ww * 1.12, 0.22),
        ], 16, mats["torso"], role_list, "pelvis")

    # High collar + flowing lower skirt/coat for Akatsuki Itachi, Law Heart Coat, Gaara, Sasuke
    if outfit in ("akatsuki_cloak", "heart_coat", "gaara_kazekage", "sasuke_shinobi", "denim_vest_skirt", "sakura_kunoichi"):
        if outfit in ("akatsuki_cloak", "heart_coat", "sasuke_shinobi"):
            c_mat = mats["torso"]
            build_loft_tube("HighCollar", [
                (0.0, 0.01, z_sh - 0.02, sw * 0.56, 0.18),
                (0.0, 0.02, z_sh + 0.18, sw * 0.62, 0.20),
            ], 16, c_mat, role_list, "collar")
        if outfit in ("akatsuki_cloak", "heart_coat", "gaara_kazekage"):
            skirt_bot = 0.48 if outfit == "akatsuki_cloak" else 0.62
            build_loft_tube("LongCoatSkirt", [
                (0.0, 0.01, skirt_bot, hw * 1.48, 0.34),
                (0.0, 0.01, (skirt_bot + z_pelvis) * 0.5, hw * 1.28, 0.28),
                (0.0, 0.00, z_pelvis + 0.14, ww * 1.12, 0.22),
            ], 18, mats["outfit_tex"], role_list, "pelvis", cap_bot=False, cap_top=False, uv_mode="cyl")
        elif outfit == "sasuke_shinobi":
            # Thick purple rope obi + dark navy hakama apron!
            build_loft_tube("SasukeRopeObi", [
                (0.0, 0.0, z_pelvis + 0.02, ww * 1.22, 0.24),
                (0.0, 0.0, z_pelvis + 0.16, ww * 1.22, 0.24),
            ], 18, mats["accent"], role_list, "pelvis")
            build_loft_tube("SasukeApron", [
                (0.0, 0.0, z_pelvis - 0.36, hw * 1.22, 0.24),
                (0.0, 0.0, z_pelvis + 0.04, hw * 1.08, 0.21),
            ], 16, mats["accent2"], role_list, "pelvis", cap_bot=False)
        elif outfit == "denim_vest_skirt":
            # Android 18 denim skirt + brown buckled belt
            build_loft_tube("A18Belt", [
                (0.0, 0.0, z_pelvis + 0.06, ww * 1.14, 0.19),
                (0.0, 0.0, z_pelvis + 0.14, ww * 1.14, 0.19),
            ], 16, mats["accent2"], role_list, "pelvis")
            build_loft_tube("A18Skirt", [
                (0.0, 0.0, z_pelvis - 0.24, hw * 1.18, 0.23),
                (0.0, 0.0, z_pelvis + 0.06, hw * 1.02, 0.20),
            ], 16, mats["torso"], role_list, "pelvis", cap_bot=False)
        elif outfit == "sakura_kunoichi":
            build_loft_tube("SakuraTunicHem", [
                (0.0, 0.0, z_pelvis - 0.18, hw * 1.18, 0.23),
                (0.0, 0.0, z_pelvis + 0.08, ww * 1.08, 0.20),
            ], 16, mats["torso"], role_list, "pelvis", cap_bot=False)

    # Gaara's iconic sculpted hourglass sand gourd on back!
    if outfit == "gaara_kazekage":
        gourd_rings = [
            (0.06, 0.36, z_pelvis + 0.04, 0.18, 0.18),
            (0.04, 0.38, z_pelvis + 0.26, 0.32, 0.32),
            (0.02, 0.38, z_waist + 0.18,  0.22, 0.22),
            (0.00, 0.38, z_chest + 0.12,  0.30, 0.30),
            (-0.02, 0.36, z_sh + 0.14,    0.22, 0.22),
            (-0.04, 0.34, z_sh + 0.26,    0.10, 0.10),
        ]
        build_loft_tube("GaaraSandGourd", gourd_rings, 18, mats["accent2"], role_list, "gourd")

    # Future Trunks back-mounted diagonal sword sheath!
    if outfit == "capsule_jacket":
        build_hair_tuft("TrunksSheath", [
            (Vector((-0.24, 0.24, z_pelvis + 0.04)), 0.045, 0.032),
            (Vector(( 0.02, 0.25, z_chest)),         0.048, 0.034),
            (Vector(( 0.26, 0.24, z_sh + 0.18)),     0.052, 0.036),
        ], mats["accent2"], role_list, "armor_back")

    # Frieza glossy purple shoulder/forearm/shin carapace gems + long curved articulated tail!
    if outfit == "frieza_bio":
        for s in (-1.0, 1.0):
            bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=12, v_segments=8, radius=1.0)
            for v in bm.verts:
                v.co = Vector((s * (sw * 0.94) + v.co.x * 0.12, v.co.y * 0.12, z_sh + v.co.z * 0.11))
            _finalize_obj(f"FriezaShDome_{s}", bm, mats["accent"], role_list, "armor_shoulder_l" if s > 0 else "armor_shoulder_r")
        # Long graceful curved articulated tail extending behind & sweeping right (+X)
        tail_pts = [
            (Vector((0.00, 0.14, z_pelvis + 0.02)), 0.092, 0.092),
            (Vector((0.14, 0.34, z_pelvis - 0.06)), 0.078, 0.078),
            (Vector((0.36, 0.46, z_pelvis + 0.02)), 0.066, 0.066),
            (Vector((0.58, 0.42, z_pelvis + 0.20)), 0.054, 0.054),
            (Vector((0.76, 0.34, z_pelvis + 0.42)), 0.042, 0.042),
            (Vector((0.90, 0.28, z_pelvis + 0.62)), 0.028, 0.028),
        ]
        build_hair_tuft("FriezaTail", tail_pts, mats["skin"], role_list, "tail_seg")
        # Glossy purple tail tip cap
        bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=6, radius=0.036)
        for v in bm.verts: v.co += Vector((0.92, 0.27, z_pelvis + 0.65))
        _finalize_obj("FriezaTailTip", bm, mats["accent"], role_list, "tail_tip")


def build_weapon(wtype, hand_pos, mats, role_list):
    """Build iconic canonical 3D anime weapon gripped cleanly in Hand_L."""
    if not wtype:
        return
    hx, hy, hz = hand_pos
    metal = make_mat("WeaponSteel", (0.82, 0.85, 0.90), roughness=0.28, metallic=0.65)
    gold = make_mat("WeaponGold", (0.92, 0.74, 0.20), roughness=0.32, metallic=0.55)
    grip = make_mat("WeaponGrip", (0.12, 0.12, 0.16), roughness=0.78)

    if wtype == "clima_tact":
        # Nami's 3-section sky-blue & gold Clima-Tact staff
        blue_m = make_mat("ClimaBlue", (0.16, 0.66, 0.96), roughness=0.38, metallic=0.2)
        build_loft_tube("ClimaStaff", [
            (hx, hy - 0.04, hz - 0.55, 0.030, 0.030),
            (hx, hy - 0.04, hz + 0.00, 0.032, 0.032),
            (hx, hy - 0.04, hz + 1.05, 0.030, 0.030),
        ], 12, blue_m, role_list, "weapon")
        for oz in (-0.52, 0.35, 1.05):
            bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=6, radius=0.055)
            for v in bm.verts: v.co += Vector((hx, hy - 0.04, hz + oz))
            _finalize_obj(f"ClimaOrb_{oz}", bm, gold, role_list, "weapon")

    elif wtype in ("gryphon_saber", "kikoku_nodachi", "kusanagi", "trunks_sword"):
        blade_len = 1.45 if wtype == "kikoku_nodachi" else (1.28 if wtype == "trunks_sword" else 1.12)
        blade_w = 0.052 if wtype == "trunks_sword" else 0.034
        # Handle
        build_loft_tube("SwordGrip", [
            (hx, hy - 0.04, hz - 0.26, 0.024, 0.024),
            (hx, hy - 0.04, hz + 0.10, 0.026, 0.026),
        ], 10, grip, role_list, "weapon")
        # Tsuba / crossguard
        guard_mat = mats["accent2"] if wtype == "kikoku_nodachi" else gold
        guard_r = 0.095 if wtype == "trunks_sword" else 0.072
        build_loft_tube("SwordGuard", [
            (hx, hy - 0.04, hz + 0.08, guard_r, 0.045),
            (hx, hy - 0.04, hz + 0.13, guard_r, 0.045),
        ], 12, guard_mat, role_list, "weapon")
        # Tapered gleaming anime sword blade
        build_loft_tube("SwordBlade", [
            (hx, hy - 0.04, hz + 0.13, 0.014, blade_w),
            (hx, hy - 0.06, hz + 0.13 + blade_len * 0.72, 0.012, blade_w * 0.88),
            (hx, hy - 0.09, hz + 0.13 + blade_len, 0.004, 0.008),
        ], 8, metal, role_list, "weapon")

    elif wtype == "bisento":
        # Whitebeard's giant Murakumogiri polearm bisento!
        build_loft_tube("BisentoShaft", [
            (hx, hy - 0.04, hz - 0.90, 0.036, 0.036),
            (hx, hy - 0.04, hz + 1.15, 0.036, 0.036),
        ], 10, gold, role_list, "weapon")
        build_loft_tube("BisentoBlade", [
            (hx, hy - 0.04, hz + 1.12, 0.024, 0.095),
            (hx, hy - 0.12, hz + 1.56, 0.022, 0.135),
            (hx, hy - 0.20, hz + 1.98, 0.008, 0.018),
        ], 8, metal, role_list, "weapon")

    elif wtype == "gunbai_fan":
        # Madara's iconic Uchiha Gunbai war fan!
        build_loft_tube("GunbaiHandle", [
            (hx, hy - 0.04, hz - 0.55, 0.028, 0.028),
            (hx, hy - 0.04, hz + 0.55, 0.030, 0.030),
        ], 10, grip, role_list, "weapon")
        # Broad figure-8 curved gourd war-fan paddle
        build_loft_tube("GunbaiPaddle", [
            (hx, hy - 0.04, hz + 0.52, 0.032, 0.16),
            (hx, hy - 0.04, hz + 0.76, 0.036, 0.34),
            (hx, hy - 0.04, hz + 1.00, 0.034, 0.24),
            (hx, hy - 0.04, hz + 1.26, 0.034, 0.36),
            (hx, hy - 0.04, hz + 1.48, 0.020, 0.14),
        ], 12, mats["accent2"], role_list, "weapon")


# ==============================================================================
# FULL HEROIC ANIME CHARACTER BUILDER (ANATOMY + RIG + SKIN + MORPHS + 17 CLIPS)
# ==============================================================================
def build_character(char_name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    spec = CHAR_SPECS[char_name]
    profile = base_rig.CHAR_PROFILES[char_name]

    # Load crisp pre-painted per-character UV textures (generated by --paint-only)
    face_tex = os.path.join(TEX_TMP, f"{char_name}_face.png")
    outfit_tex = os.path.join(TEX_TMP, f"{char_name}_outfit.png")
    if not os.path.exists(face_tex):
        face_tex = None
    if not os.path.exists(outfit_tex):
        outfit_tex = None

    mats = {
        "face":       make_mat(f"{char_name}_Face", spec["skin"], roughness=0.68, tex_path=face_tex),
        "skin":       make_mat(f"{char_name}_Skin", spec["skin"], roughness=0.72),
        "outfit_tex": make_mat(f"{char_name}_Outfit", spec["torso_col"], roughness=0.72, tex_path=outfit_tex),
        "torso":      make_mat(f"{char_name}_Torso", spec["torso_col"], roughness=0.74),
        "pants":      make_mat(f"{char_name}_Pants", spec["pants_col"], roughness=0.76),
        "boot":       make_mat(f"{char_name}_Boot", spec["boot_col"], roughness=0.62),
        "hair":       make_mat(f"{char_name}_Hair", spec["hair"], roughness=0.64),
        "accent":     make_mat(f"{char_name}_Accent", spec["accent"], roughness=0.60),
        "accent2":    make_mat(f"{char_name}_Accent2", spec["accent2"], roughness=0.64),
        "white":      make_mat(f"{char_name}_EyeWhite", (0.97, 0.97, 0.99), roughness=0.40),
        "eye":        make_mat(f"{char_name}_EyeIris", spec["eye"], roughness=0.30),
        "brow":       make_mat(f"{char_name}_Brow", tuple(c * 0.65 for c in spec["hair"]), roughness=0.70),
        "mouth":      make_mat(f"{char_name}_Mouth", (0.42, 0.16, 0.18), roughness=0.60),
    }

    # Heroic anime anatomical landmarks (total height ~2.86..3.50 -> scaled ~0.55..0.69 to 1.68..2.40m in Godot!)
    H = spec["height"]
    z_foot   = 0.14
    z_knee   = H * 0.255
    z_pelvis = H * 0.470
    z_waist  = H * 0.565
    z_chest  = H * 0.690
    z_sh     = H * 0.765
    z_neck   = H * 0.805
    z_head   = H * 0.835
    head_h   = H * 0.145
    head_rx  = head_h * 0.43
    head_ry  = head_h * 0.46
    sw = spec["shoulder_w"]
    ww = spec["waist_w"]
    hw = spec["hip_w"]
    dims = {"H": H, "z_pelvis": z_pelvis, "z_waist": z_waist, "z_chest": z_chest, "z_sh": z_sh, "sw": sw, "ww": ww, "hw": hw}

    role_list = []

    # 1. SCULPTED ANIME TORSO (V-taper athletic / slender female / massive muscular / sleek alien)
    torso_depth = 0.23 if spec["build"] == "heavy" else (0.155 if spec["build"] == "female" else 0.185)
    bust_bump = 0.045 if spec["build"] == "female" else (0.040 if spec["build"] == "heavy" else 0.015)
    torso_rings = [
        (0.0, 0.00, z_pelvis + 0.02, hw * 0.92, torso_depth * 0.94),
        (0.0, 0.00, z_waist,         ww * 0.96, torso_depth * 0.86),
        (0.0, -bust_bump * 0.4, z_chest - 0.06, (ww + sw) * 0.48, torso_depth * 1.00 + bust_bump * 0.6),
        (0.0, -bust_bump * 0.8, z_chest + 0.06, sw * 0.88, torso_depth * 1.06 + bust_bump),
        (0.0, 0.00, z_sh,            sw * 0.94, torso_depth * 0.96),
        (0.0, 0.00, z_neck,          sw * 0.34, torso_depth * 0.52),
    ]
    build_loft_tube("Torso", torso_rings, 20, mats["outfit_tex"], role_list, "torso", uv_mode="cyl")

    # 2. PELVIS / HIPS
    pelv_mat = mats["pants"] if spec["outfit"] not in ("frieza_bio",) else mats["skin"]
    pelv_rings = [
        (0.0, 0.0, z_pelvis - 0.16, hw * 0.92, torso_depth * 0.94),
        (0.0, 0.0, z_pelvis - 0.04, hw * 1.02, torso_depth * 1.00),
        (0.0, 0.0, z_pelvis + 0.10, hw * 0.96, torso_depth * 0.96),
    ]
    build_loft_tube("Pelvis", pelv_rings, 18, pelv_mat, role_list, "pelvis")

    # 3. NECK (slender sculpted anime neck)
    neck_r = 0.088 if spec["build"] == "heavy" else (0.062 if spec["build"] == "female" else 0.072)
    build_loft_tube("Neck", [
        (0.0, 0.00, z_sh - 0.04, neck_r * 1.35, neck_r * 1.25),
        (0.0, 0.00, z_neck + 0.02, neck_r, neck_r),
        (0.0, -0.01, z_head + 0.06, neck_r * 1.05, neck_r * 1.02),
    ], 14, mats["skin"], role_list, "neck")

    # 4. SCULPTED ANIME HEAD + EARS + 3D FACIAL CONTROLS + HAIRSTYLE
    build_anime_head("Head", z_head, head_h, head_rx, head_ry, mats["face"], role_list)
    # Ears (pointed Namekian ears for Piccolo, crisp anime ears for others, subtle for Frieza)
    if char_name != "Frieza":
        ear_len = 0.10 if char_name == "Piccolo" else 0.042
        for side, s in (("l", 1.0), ("r", -1.0)):
            build_hair_tuft(f"Ear_{side}", [
                (Vector((s * head_rx * 0.94, 0.02, z_head + head_h * 0.44)), 0.024, 0.036),
                (Vector((s * (head_rx * 0.98 + ear_len), 0.05, z_head + head_h * (0.52 if char_name == "Piccolo" else 0.46))), 0.010, 0.016),
            ], mats["skin"], role_list, f"ear_{side}")
    build_facial_controls(z_head, head_h, head_rx, head_ry, spec, mats, role_list)
    build_hairstyle(char_name, z_head, head_h, head_rx, head_ry, spec, mats, role_list)

    # 5. SCULPTED ANATOMICAL ARMS (Shoulders -> Biceps -> Forearms -> Wrists -> Hands)
    arm_base_r = 0.115 if spec["build"] == "heavy" else (0.064 if spec["build"] == "female" else 0.082)
    z_elbow = z_sh - H * 0.145
    z_wrist = z_elbow - H * 0.135
    z_hand_tip = z_wrist - H * 0.062

    # Sleeve vs bare skin per outfit
    upper_arm_mat = mats["skin"] if spec["outfit"] in ("nami_jeans", "sakura_kunoichi", "yonko_coat", "frieza_bio") else (mats["pants"] if spec["outfit"] in ("saiyan_armor", "uchiha_armor", "denim_vest_skirt") else mats["torso"])
    forearm_mat = mats["accent2"] if char_name == "Piccolo" else (mats["boot"] if spec["outfit"] == "saiyan_armor" else (mats["skin"] if spec["outfit"] in ("nami_jeans", "yonko_coat", "frieza_bio", "piccolo_gi_cape") else upper_arm_mat))
    hand_mat = mats["boot"] if spec["outfit"] in ("saiyan_armor", "sakura_kunoichi") else mats["skin"]

    hand_l_pos = None
    for side, s in (("l", 1.0), ("r", -1.0)):
        ax_sh = s * (sw * 0.98)
        ax_el = s * (sw * 1.24)
        ax_wr = s * (sw * 1.38)
        if side == "l":
            hand_l_pos = (ax_wr, -0.02, z_wrist - 0.05)
        # Deltoid + Upper Arm + Forearm continuous sculpted tube (splits cleanly across UpperArm & LowerArm bones!)
        arm_rings = [
            (ax_sh * 0.88, 0.00, z_sh + 0.02, arm_base_r * 1.18, arm_base_r * 1.12),
            (ax_sh * 1.02, 0.00, z_sh - 0.06, arm_base_r * 1.10, arm_base_r * 1.06),
            ((ax_sh + ax_el) * 0.5, 0.00, (z_sh + z_elbow) * 0.5, arm_base_r * 0.94, arm_base_r * 0.94),
            (ax_el,        0.01, z_elbow,     arm_base_r * 0.80, arm_base_r * 0.82),
            ((ax_el + ax_wr) * 0.5, -0.01, (z_elbow + z_wrist) * 0.5, arm_base_r * 0.78, arm_base_r * 0.76),
            (ax_wr,       -0.02, z_wrist,     arm_base_r * 0.56, arm_base_r * 0.52),
        ]
        # Split upper arm & forearm for clean sleeve/skin material contrast
        build_loft_tube(f"UpperArm_{side}", arm_rings[:4], 14, upper_arm_mat, role_list, f"arm_{side}")
        build_loft_tube(f"Forearm_{side}",  arm_rings[3:], 14, forearm_mat, role_list, f"arm_{side}")
        # Sculpted anime hand (palm + tapered fingers silhouette)
        build_loft_tube(f"Hand_{side}", [
            (ax_wr, -0.02, z_wrist + 0.01, arm_base_r * 0.54, arm_base_r * 0.46),
            (ax_wr, -0.03, z_wrist - 0.06, arm_base_r * 0.66, arm_base_r * 0.42),
            (ax_wr, -0.04, z_hand_tip,     arm_base_r * 0.36, arm_base_r * 0.24),
        ], 12, hand_mat, role_list, f"hand_{side}")

    # 6. SCULPTED ANATOMICAL LEGS & ANIME BOOTS
    leg_r = 0.135 if spec["build"] == "heavy" else (0.095 if spec["build"] == "female" else 0.112)
    leg_x = hw * 0.56
    shin_mat = mats["boot"] if spec["outfit"] in ("saiyan_armor", "capsule_jacket", "denim_vest_skirt", "sakura_kunoichi") else (mats["skin"] if spec["outfit"] == "frieza_bio" else mats["pants"])
    thigh_mat = mats["skin"] if spec["outfit"] in ("sakura_kunoichi", "frieza_bio") else mats["pants"]
    for side, s in (("l", 1.0), ("r", -1.0)):
        lx = s * leg_x
        thigh_rings = [
            (lx, 0.00, z_pelvis + 0.02, leg_r * 1.18, leg_r * 1.16),
            (lx, -0.01, (z_pelvis + z_knee) * 0.55, leg_r * 1.06, leg_r * 1.08),
            (lx, -0.01, z_knee, leg_r * 0.82, leg_r * 0.84),
        ]
        shin_rings = [
            (lx, -0.01, z_knee + 0.01, leg_r * 0.82, leg_r * 0.84),
            (lx, 0.02, (z_knee + z_foot) * 0.56, leg_r * 0.86, leg_r * 0.90),
            (lx, 0.00, z_foot + 0.04, leg_r * 0.60, leg_r * 0.64),
        ]
        build_loft_tube(f"Thigh_{side}", thigh_rings, 14, thigh_mat, role_list, f"leg_{side}")
        build_loft_tube(f"Shin_{side}",  shin_rings,  14, shin_mat,  role_list, f"leg_{side}")
        # Sculpted anime boot/foot with angled toe box
        build_loft_tube(f"Foot_{side}", [
            (lx, -0.06, 0.00,         leg_r * 0.72, 0.165),
            (lx, -0.08, z_foot * 0.5, leg_r * 0.70, 0.175),
            (lx, -0.03, z_foot + 0.03, leg_r * 0.62, 0.105),
        ], 12, mats["boot"], role_list, f"foot_{side}")

    # 7. CHARACTER-SPECIFIC OUTFIT EXTRAS & WEAPONS
    build_outfit_extras(char_name, dims, spec, mats, role_list)
    build_weapon(spec.get("weapon"), hand_l_pos, mats, role_list)

    parts_by_role = {}
    for role, obj in role_list:
        parts_by_role.setdefault(role, []).append(obj)

    # 8. CREATE HEROIC PROPORTION SKELETON (EXACT SAME BONE NAMES AS v10!)
    arm_data = bpy.data.armatures.new(f"{char_name}_Armature")
    arm_obj = bpy.data.objects.new(f"{char_name}_Rig", arm_data)
    bpy.context.scene.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm_data.edit_bones

    def add_bone(bname, head, tail, parent=None, connected=False):
        b = eb.new(bname)
        b.head = Vector(head)
        b.tail = Vector(tail)
        if parent is not None:
            b.parent = eb[parent]
            b.use_connect = connected
        return b

    add_bone("Root",   (0.0, 0.0, 0.00),     (0.0, 0.0, 0.30))
    add_bone("Pelvis", (0.0, 0.0, z_pelvis), (0.0, 0.0, z_waist), "Root")
    add_bone("Spine",  (0.0, 0.0, z_waist),  (0.0, 0.0, z_chest), "Pelvis", True)
    add_bone("Chest",  (0.0, 0.0, z_chest),  (0.0, 0.0, z_neck),  "Spine", True)
    add_bone("Neck",   (0.0, 0.0, z_neck),   (0.0, 0.0, z_head),  "Chest", True)
    add_bone("Head",   (0.0, 0.0, z_head),   (0.0, 0.0, z_head + head_h), "Neck", True)

    eye_z = z_head + head_h * 0.50
    brow_z = z_head + head_h * 0.62
    add_bone("Eye_L",  ( head_rx * 0.36, -head_ry * 0.80, eye_z),  ( head_rx * 0.36, -head_ry * 1.15, eye_z),  "Head")
    add_bone("Eye_R",  (-head_rx * 0.36, -head_ry * 0.80, eye_z),  (-head_rx * 0.36, -head_ry * 1.15, eye_z),  "Head")
    add_bone("Brow_L", ( head_rx * 0.36, -head_ry * 0.80, brow_z), ( head_rx * 0.36, -head_ry * 1.15, brow_z), "Head")
    add_bone("Brow_R", (-head_rx * 0.36, -head_ry * 0.80, brow_z), (-head_rx * 0.36, -head_ry * 1.15, brow_z), "Head")
    add_bone("Jaw",    (0.0, -head_ry * 0.65, z_head + head_h * 0.25), (0.0, -head_ry * 1.05, z_head + head_h * 0.18), "Head")

    for side, s in (("L", 1.0), ("R", -1.0)):
        ax_sh = s * (sw * 0.98)
        ax_el = s * (sw * 1.24)
        ax_wr = s * (sw * 1.38)
        add_bone(f"Shoulder_{side}", (s * sw * 0.35, 0.0, z_sh), (ax_sh * 0.85, 0.0, z_sh), "Chest")
        add_bone(f"UpperArm_{side}", (ax_sh, 0.0, z_sh), (ax_el, 0.01, z_elbow), f"Shoulder_{side}")
        add_bone(f"LowerArm_{side}", (ax_el, 0.01, z_elbow), (ax_wr, -0.02, z_wrist), f"UpperArm_{side}", True)
        add_bone(f"Hand_{side}",     (ax_wr, -0.02, z_wrist), (ax_wr, -0.03, z_wrist - 0.10), f"LowerArm_{side}", True)
        add_bone(f"Finger_{side}",   (ax_wr, -0.03, z_wrist - 0.10), (ax_wr, -0.04, z_hand_tip), f"Hand_{side}", True)

    for side, s in (("L", 1.0), ("R", -1.0)):
        lx = s * leg_x
        add_bone(f"Thigh_{side}", (lx, 0.0, z_pelvis), (lx, -0.01, z_knee), "Pelvis")
        add_bone(f"Shin_{side}",  (lx, -0.01, z_knee), (lx, 0.00, z_foot),  f"Thigh_{side}", True)
        add_bone(f"Foot_{side}",  (lx, 0.00, z_foot),  (lx, -0.10, 0.04),   f"Shin_{side}", True)
        add_bone(f"Toe_{side}",   (lx, -0.10, 0.04),   (lx, -0.22, 0.03),   f"Foot_{side}", True)

    if "cape" in parts_by_role:
        add_bone("Cape_01", (0.0, 0.20, z_sh), (0.0, 0.28, z_chest - 0.15), "Chest")
        add_bone("Cape_02", (0.0, 0.28, z_chest - 0.15), (0.0, 0.34, z_pelvis - 0.15), "Cape_01", True)
        add_bone("Cape_03", (0.0, 0.34, z_pelvis - 0.15), (0.0, 0.40, 0.65), "Cape_02", True)
    if "tail_seg" in parts_by_role:
        add_bone("Tail_01", (0.00, 0.16, z_pelvis), (0.30, 0.42, z_pelvis), "Pelvis")
        add_bone("Tail_02", (0.30, 0.42, z_pelvis), (0.60, 0.40, z_pelvis + 0.24), "Tail_01", True)
        add_bone("Tail_03", (0.60, 0.40, z_pelvis + 0.24), (0.90, 0.28, z_pelvis + 0.62), "Tail_02", True)
    if "hair_back" in parts_by_role:
        add_bone("Hair_Back_01", (0.0, head_ry * 0.9, z_head + head_h * 0.65), (0.0, head_ry * 1.1, z_head), "Head")
        add_bone("Hair_Back_02", (0.0, head_ry * 1.1, z_head), (0.0, head_ry * 1.15, z_head - 0.35), "Hair_Back_01", True)
    if "hair_side_l" in parts_by_role:
        add_bone("Hair_L", ( head_rx * 0.95, -0.02, z_head + head_h * 0.55), ( head_rx * 1.0, -0.02, z_head - 0.15), "Head")
    if "hair_side_r" in parts_by_role:
        add_bone("Hair_R", (-head_rx * 0.95, -0.02, z_head + head_h * 0.55), (-head_rx * 1.0, -0.02, z_head - 0.15), "Head")
    if "hair_bang" in parts_by_role or "hair_spike" in parts_by_role:
        add_bone("Hair_Front", (0.0, -head_ry * 0.5, z_head + head_h * 0.95), (0.0, -head_ry * 0.9, z_head + head_h * 0.65), "Head")
    if "armor_shoulder_l" in parts_by_role:
        add_bone("Armor_L", ( sw * 0.72, 0.0, z_sh + 0.04), ( sw * 1.15, 0.0, z_sh + 0.08), "Shoulder_L")
    if "armor_shoulder_r" in parts_by_role:
        add_bone("Armor_R", (-sw * 0.72, 0.0, z_sh + 0.04), (-sw * 1.15, 0.0, z_sh + 0.08), "Shoulder_R")
    if "gourd" in parts_by_role:
        add_bone("Gourd", (0.04, 0.34, z_waist), (0.00, 0.36, z_sh + 0.12), "Chest")
    if "weapon" in parts_by_role:
        add_bone("Weapon", hand_l_pos, (hand_l_pos[0], hand_l_pos[1], hand_l_pos[2] + 1.15), "Hand_L")

    bpy.ops.object.mode_set(mode='OBJECT')
    bone_names = [b.name for b in arm_obj.data.bones]

    # 9. ASSIGN SMOOTH ANATOMICAL SKIN WEIGHTS MATCHING HEROIC LANDMARKS
    def smoothstep(e0, e1, val):
        t = max(0.0, min(1.0, (val - e0) / max(1e-6, e1 - e0)))
        return t * t * (3.0 - 2.0 * t)

    for role, obj in role_list:
        vgs = {b: obj.vertex_groups.new(name=b) for b in bone_names}
        def add_w(bn, vi, w):
            if w > 1e-4 and bn in vgs:
                vgs[bn].add([vi], float(w), 'REPLACE')

        verts = obj.data.vertices
        zs = [v.co.z for v in verts] if verts else [0.0]
        xs = [v.co.x for v in verts] if verts else [0.0]
        zmin, zmax = min(zs), max(zs)
        xmin, xmax = min(xs), max(xs)

        for v in verts:
            vi = v.index
            x, y, z = v.co.x, v.co.y, v.co.z
            if role == "pelvis":
                ws = smoothstep(z_pelvis + 0.02, z_waist + 0.05, z) * 0.35
                add_w("Pelvis", vi, 1.0 - ws); add_w("Spine", vi, ws)
            elif role == "torso":
                if z < z_waist + 0.06:
                    t = smoothstep(z_pelvis, z_waist + 0.06, z)
                    add_w("Pelvis", vi, 1.0 - t); add_w("Spine", vi, t)
                elif z < z_chest + 0.06:
                    t = smoothstep(z_waist + 0.06, z_chest + 0.06, z)
                    add_w("Spine", vi, 1.0 - t); add_w("Chest", vi, t)
                else:
                    add_w("Chest", vi, 1.0)
            elif role in ("collar", "armor_back"):
                add_w("Chest", vi, 1.0)
            elif role == "neck":
                t = smoothstep(z_sh, z_head + 0.04, z)
                add_w("Chest", vi, (1.0 - t) * 0.45)
                add_w("Neck", vi, 0.55 + 0.45 * (1.0 - abs(2.0 * t - 1.0)))
                add_w("Head", vi, t * 0.45)
            elif role in ("head", "ear_l", "ear_r", "hair_crown", "hat", "headband", "head_crest"):
                add_w("Head", vi, 1.0)
            elif role in ("eye_l", "pupil_l"): add_w("Eye_L", vi, 1.0)
            elif role in ("eye_r", "pupil_r"): add_w("Eye_R", vi, 1.0)
            elif role == "brow_l": add_w("Brow_L", vi, 1.0)
            elif role == "brow_r": add_w("Brow_R", vi, 1.0)
            elif role == "mouth":  add_w("Jaw", vi, 0.65); add_w("Head", vi, 0.35)
            elif role in ("arm_l", "arm_r"):
                S = "L" if role.endswith("_l") else "R"
                if z > z_sh - 0.05:
                    t = smoothstep(z_sh - 0.05, z_sh + 0.05, z)
                    add_w(f"UpperArm_{S}", vi, 1.0 - t * 0.55)
                    add_w(f"Shoulder_{S}", vi, t * 0.55)
                elif z > z_elbow - 0.08:
                    t = smoothstep(z_elbow - 0.08, z_elbow + 0.08, z)
                    add_w(f"LowerArm_{S}", vi, 1.0 - t)
                    add_w(f"UpperArm_{S}", vi, t)
                else:
                    t = smoothstep(z_wrist - 0.03, z_wrist + 0.06, z)
                    add_w(f"Hand_{S}", vi, 1.0 - t)
                    add_w(f"LowerArm_{S}", vi, t)
            elif role in ("hand_l", "hand_r"):
                S = "L" if role.endswith("_l") else "R"
                t = smoothstep(z_hand_tip + 0.02, z_wrist - 0.02, z)
                add_w(f"Finger_{S}", vi, 1.0 - t); add_w(f"Hand_{S}", vi, t)
            elif role in ("leg_l", "leg_r"):
                S = "L" if role.endswith("_l") else "R"
                if z > z_pelvis - 0.08:
                    t = smoothstep(z_pelvis - 0.08, z_pelvis + 0.04, z)
                    add_w(f"Thigh_{S}", vi, 1.0 - t * 0.45); add_w("Pelvis", vi, t * 0.45)
                elif z > z_knee - 0.08:
                    t = smoothstep(z_knee - 0.08, z_knee + 0.08, z)
                    add_w(f"Shin_{S}", vi, 1.0 - t); add_w(f"Thigh_{S}", vi, t)
                else:
                    t = smoothstep(z_foot - 0.02, z_foot + 0.08, z)
                    add_w(f"Foot_{S}", vi, 1.0 - t); add_w(f"Shin_{S}", vi, t)
            elif role in ("foot_l", "foot_r"):
                S = "L" if role.endswith("_l") else "R"
                t = smoothstep(-0.14, -0.04, y)
                add_w(f"Toe_{S}", vi, 1.0 - t); add_w(f"Foot_{S}", vi, t)
            elif role == "cape":
                t = (zmax - z) / max(1e-5, zmax - zmin)
                if t < 0.18:
                    u = smoothstep(0.0, 0.18, t)
                    add_w("Chest", vi, 1.0 - u); add_w("Cape_01", vi, u)
                elif t < 0.55:
                    u = smoothstep(0.18, 0.55, t)
                    add_w("Cape_01", vi, 1.0 - u); add_w("Cape_02", vi, u)
                else:
                    u = smoothstep(0.55, 1.0, t)
                    add_w("Cape_02", vi, 1.0 - u); add_w("Cape_03", vi, u)
            elif role == "tail_seg":
                t = (x - xmin) / max(1e-5, xmax - xmin)
                if t < 0.35:
                    u = smoothstep(0.0, 0.35, t)
                    add_w("Pelvis", vi, (1.0 - u) * 0.4); add_w("Tail_01", vi, 0.6 + u * 0.4)
                elif t < 0.70:
                    u = smoothstep(0.35, 0.70, t)
                    add_w("Tail_01", vi, 1.0 - u); add_w("Tail_02", vi, u)
                else:
                    u = smoothstep(0.70, 1.0, t)
                    add_w("Tail_02", vi, 1.0 - u); add_w("Tail_03", vi, u)
            elif role == "tail_tip":
                add_w("Tail_03", vi, 1.0)
            elif role == "hair_back":
                t = (zmax - z) / max(1e-5, zmax - zmin)
                if t < 0.30:
                    add_w("Head", vi, 1.0 - t * 2.0); add_w("Hair_Back_01", vi, t * 2.0)
                elif t < 0.65:
                    u = smoothstep(0.30, 0.65, t)
                    add_w("Hair_Back_01", vi, 1.0 - u); add_w("Hair_Back_02", vi, u)
                else:
                    add_w("Hair_Back_02", vi, 1.0)
            elif role == "hair_side_l":
                t = smoothstep(zmin, zmax, z)
                add_w("Head", vi, t); add_w("Hair_L", vi, 1.0 - t)
            elif role == "hair_side_r":
                t = smoothstep(zmin, zmax, z)
                add_w("Head", vi, t); add_w("Hair_R", vi, 1.0 - t)
            elif role in ("hair_bang", "hair_spike"):
                if "Hair_Front" in vgs:
                    add_w("Head", vi, 0.55); add_w("Hair_Front", vi, 0.45)
                else:
                    add_w("Head", vi, 1.0)
            elif role == "armor_shoulder_l": add_w("Armor_L", vi, 0.80); add_w("Shoulder_L", vi, 0.20)
            elif role == "armor_shoulder_r": add_w("Armor_R", vi, 0.80); add_w("Shoulder_R", vi, 0.20)
            elif role == "gourd":  add_w("Gourd", vi, 0.85); add_w("Chest", vi, 0.15)
            elif role == "weapon": add_w("Weapon", vi, 1.0)
            else: add_w("Head", vi, 1.0)

    # Tag facial vertices before join
    facial_roles = {"eye_l", "pupil_l", "eye_r", "pupil_r", "brow_l", "brow_r", "mouth"}
    for role, obj in role_list:
        if role in facial_roles:
            tvg = obj.vertex_groups.new(name=f"__facial_{role}")
            tvg.add(list(range(len(obj.data.vertices))), 1.0, 'REPLACE')

    # Join all sculpted parts into 1 unified mobile-friendly skinned mesh!
    bpy.ops.object.select_all(action='DESELECT')
    active_mesh = role_list[0][1]
    for _, obj in role_list:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = active_mesh
    bpy.ops.object.join()
    merged_obj = bpy.context.active_object
    merged_obj.name = f"{char_name}_Mesh"
    merged_obj.data.name = f"{char_name}_MeshData"

    facial_v_ranges = {}
    for role in facial_roles:
        gname = f"__facial_{role}"
        vg = merged_obj.vertex_groups.get(gname)
        if vg is not None:
            idxs = [v.index for v in merged_obj.data.vertices if any(g.group == vg.index for g in v.groups)]
            facial_v_ranges[role] = [(k, k + 1) for k in idxs]
            merged_obj.vertex_groups.remove(vg)

    # Limit to 4 bone influences & normalize
    bpy.ops.object.select_all(action='DESELECT')
    merged_obj.select_set(True)
    bpy.context.view_layer.objects.active = merged_obj
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)

    merged_obj.parent = arm_obj
    arm_mod = merged_obj.modifiers.new(name="Armature", type='ARMATURE')
    arm_mod.object = arm_obj
    arm_mod.use_vertex_groups = True

    unweighted, max_inf, max_err = base_rig.verify_skin_weights(merged_obj)
    if unweighted != 0 or max_inf > 4 or max_err > 1e-3:
        raise RuntimeError(f"{char_name} skinning failed: unweighted={unweighted}, max_inf={max_inf}, max_err={max_err}")

    # 10. CREATE 9 FACIAL BLEND SHAPES + ALL 17 ANIMATIONS (REUSING PROVEN v10 ENGINE!)
    base_rig.create_facial_blend_shapes(merged_obj, facial_v_ranges)
    base_rig.build_all_animations(arm_obj, merged_obj, char_name, profile)

    # 11. EXPORT GLB WITH PACKED TEXTURES, SKELETON, MORPHS & ALL 17 NLA CLIPS
    out_path = os.path.join(OUT_DIR, f"{char_name}.glb")
    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True)
    merged_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.export_scene.gltf(
        filepath=out_path,
        export_format='GLB',
        use_selection=True,
        export_yup=True,
        export_apply=False,
        export_materials='EXPORT',
        export_normals=True,
        export_skins=True,
        export_all_influences=False,
        export_morph=True,
        export_morph_normal=False,
        export_animations=True,
        export_animation_mode='NLA_TRACKS',
        export_nla_strips=True,
        export_nla_strips_merged_animation_name='Animation',
        export_optimize_animation_size=True,
        export_force_sampling=True,
        export_def_bones=False,
    )

    # Update character wrapper .tscn scale cleanly so canonical heights read naturally in-game
    tscn_path = os.path.join(OUT_DIR, "scenes", f"{char_name}.tscn")
    sc = spec["scene_scale"]
    tscn_body = f'''[gd_scene load_steps=2 format=3]

[ext_resource type="PackedScene" path="res://assets/characters/anu_v10_rigged/{char_name}.glb" id="1_model"]

[node name="{char_name}" type="Node3D"]
metadata/anu_character_pack = "v11.0_anime_rigged"
metadata/rigged = true
metadata/animation_mode = "skeleton_animation_player"
metadata/signature_animation = "{profile["sig"]}"

[node name="BodyPivot" type="Node3D" parent="."]

[node name="Model" parent="BodyPivot" instance=ExtResource("1_model")]
transform = Transform3D({sc}, 0, 0, 0, {sc}, 0, 0, 0, {sc}, 0, 0, 0)
'''
    os.makedirs(os.path.dirname(tscn_path), exist_ok=True)
    with open(tscn_path, "w") as f:
        f.write(tscn_body)

    out_tris = sum(max(1, len(p.vertices) - 2) for p in merged_obj.data.polygons)
    out_verts = len(merged_obj.data.vertices)
    out_mats = len(merged_obj.data.materials)
    out_shapes = len(merged_obj.data.shape_keys.key_blocks) - 1 if merged_obj.data.shape_keys else 0
    out_anims = sorted([t.name for t in arm_obj.animation_data.nla_tracks])
    sec_bones = [b for b in bone_names if b.startswith(("Cape_", "Tail_", "Hair_", "Armor_", "Gourd", "Weapon"))]
    mn, mx = base_rig.bbox_world(merged_obj)

    return {
        "name": char_name,
        "output_glb": f"res://assets/characters/anu_v10_rigged/{char_name}.glb",
        "source_glb": f"res://assets/characters/anu_v9/{char_name}.glb",
        "output_meshes": 1,
        "output_verts": out_verts,
        "output_tris": out_tris,
        "materials": out_mats,
        "bone_count": len(bone_names),
        "secondary_bones": sec_bones,
        "unweighted_verts": unweighted,
        "max_influences": max_inf,
        "max_weight_error": round(max_err, 6),
        "blend_shapes": out_shapes,
        "animation_count": len(out_anims),
        "animations": out_anims,
        "signature_animation": profile["sig"],
        "fighting_style": profile["style"],
        "bbox_min": [round(mn.x, 3), round(mn.y, 3), round(mn.z, 3)],
        "bbox_max": [round(mx.x, 3), round(mx.y, 3), round(mx.z, 3)],
        "glb_size_kb": round(os.path.getsize(out_path) / 1024.0, 1),
        "visual_tier": "v11_heroic_anime_sculpted_textured",
    }


def main():
    if PAINT_ONLY:
        for ch, spec in CHAR_SPECS.items():
            paint_face_texture(ch, spec)
            paint_outfit_texture(ch, spec)
        # Paint Trafalgar Law spotted fur hat texture
        himg = Image.new("RGB", (256, 256), (242, 240, 236))
        hd = ImageDraw.Draw(himg)
        for sx in range(20, 256, 48):
            hd.ellipse([sx - 12, 165, sx + 12, 195], fill=(24, 24, 28))
            hd.ellipse([sx + 10, 95, sx + 32, 120], fill=(24, 24, 28))
        himg.save(os.path.join(TEX_TMP, "law_hat.png"))
        print(f"[PAINT OK] Generated {len(CHAR_SPECS) * 2 + 1} anime character textures in {TEX_TMP}")
        return

    argv = sys.argv
    argv = argv[argv.index("--") + 1:] if "--" in argv else []
    selected = None
    for idx, a in enumerate(argv):
        if a == "--chars" and idx + 1 < len(argv):
            selected = set(argv[idx + 1].split(","))

    targets = [c for c in base_rig.ALL_CHARACTERS if selected is None or c in selected]
    metrics_path = os.path.join(OUT_DIR, "production_metrics.json")
    all_metrics = {}
    if os.path.exists(metrics_path):
        try:
            with open(metrics_path) as f:
                all_metrics = json.load(f)
        except Exception:
            all_metrics = {}

    for ch in targets:
        m = build_character(ch)
        all_metrics[ch] = m
        print(
            f"[V11 OK] {ch:14s} | tris: {m['output_tris']:5d} | verts: {m['output_verts']:5d} | "
            f"bones: {m['bone_count']:2d} | shapes: {m['blend_shapes']} | anims: {m['animation_count']:2d} | "
            f"unweighted: {m['unweighted_verts']} | size: {m['glb_size_kb']} KB"
        )

    with open(metrics_path, "w") as f:
        json.dump(all_metrics, f, indent=2)
    print(f"Wrote metrics: {metrics_path}")


if __name__ == "__main__":
    main()
