#!/usr/bin/env python3
"""
ANU — Bleach 5-Character Production Pipeline (Ichigo, Aizen, Grimmjow, Urahara, Kenpachi)
Reuses the Zoro-benchmark v11 sculpted anime geometry, UV face/outfit texturing,
29-37 bone humanoid skeleton, normalized skin weights, 9 facial blend shapes,
and 17 NLA animation clips pipeline, augmented with iconic Bleach silhouettes,
weapons, hats, masks, and Captain haoris.

Outputs:
  assets/characters/bleach_rigged/Ichigo.glb
  assets/characters/bleach_rigged/Aizen.glb
  assets/characters/bleach_rigged/Grimmjow.glb
  assets/characters/bleach_rigged/Urahara.glb
  assets/characters/bleach_rigged/Kenpachi.glb
  assets/characters/bleach_rigged/bleach_production_metrics.json
"""

import json
import math
import os
import sys

PAINT_ONLY = "--paint-only" in sys.argv
REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT_DIR = os.path.join(REPO_ROOT, "assets", "characters", "bleach_rigged")
TEX_TMP = "/tmp/anu_char_textures_v11"
os.makedirs(OUT_DIR, exist_ok=True)
os.makedirs(TEX_TMP, exist_ok=True)

BLEACH_SPECS = {
    "Ichigo": {
        "build": "athletic", "height": 3.22, "shoulder_w": 0.45, "waist_w": 0.28, "hip_w": 0.32,
        "skin": (0.96, 0.80, 0.68), "hair": (0.96, 0.46, 0.10), "eye": (0.48, 0.28, 0.14),
        "torso_col": (0.08, 0.08, 0.10), "pants_col": (0.07, 0.07, 0.09), "boot_col": (0.92, 0.92, 0.94),
        "accent": (0.86, 0.16, 0.16), "accent2": (0.94, 0.94, 0.96),
        "hair_style": "sasuke_spiky", "outfit": "sasuke_shinobi", "weapon": "kikoku_nodachi",
        "face_fx": ["stern_brows"], "scene_scale": 0.60,
        "bleach_weapon": "zangetsu",
    },
    "Aizen": {
        "build": "athletic", "height": 3.30, "shoulder_w": 0.47, "waist_w": 0.30, "hip_w": 0.34,
        "skin": (0.96, 0.82, 0.72), "hair": (0.34, 0.22, 0.16), "eye": (0.36, 0.22, 0.14),
        "torso_col": (0.08, 0.08, 0.10), "pants_col": (0.07, 0.07, 0.09), "boot_col": (0.92, 0.92, 0.94),
        "accent": (0.95, 0.95, 0.97), "accent2": (0.56, 0.22, 0.62),
        "hair_style": "shanks_parted", "outfit": "yonko_coat", "weapon": "kusanagi",
        "face_fx": ["stern_brows"], "scene_scale": 0.61,
        "bleach_weapon": "kyoka_suigetsu",
    },
    "Grimmjow": {
        "build": "athletic", "height": 3.28, "shoulder_w": 0.48, "waist_w": 0.29, "hip_w": 0.33,
        "skin": (0.95, 0.80, 0.70), "hair": (0.26, 0.66, 0.96), "eye": (0.16, 0.78, 0.88),
        "torso_col": (0.95, 0.95, 0.97), "pants_col": (0.94, 0.94, 0.96), "boot_col": (0.10, 0.10, 0.12),
        "accent": (0.10, 0.10, 0.12), "accent2": (0.20, 0.74, 0.96),
        "hair_style": "sasuke_spiky", "outfit": "pirate_cloak", "weapon": "gryphon_saber",
        "face_fx": ["stern_brows"], "scene_scale": 0.61,
        "bleach_weapon": "pantera",
    },
    "Urahara": {
        "build": "athletic", "height": 3.24, "shoulder_w": 0.44, "waist_w": 0.29, "hip_w": 0.33,
        "skin": (0.95, 0.80, 0.68), "hair": (0.92, 0.82, 0.44), "eye": (0.36, 0.46, 0.42),
        "torso_col": (0.10, 0.22, 0.16), "pants_col": (0.12, 0.24, 0.18), "boot_col": (0.54, 0.36, 0.20),
        "accent": (0.12, 0.46, 0.26), "accent2": (0.94, 0.94, 0.92),
        "hair_style": "law_fur_hat", "outfit": "heart_coat", "weapon": "kusanagi",
        "face_fx": ["stubble"], "scene_scale": 0.60,
        "bleach_weapon": "benihime",
    },
    "Kenpachi": {
        "build": "heavy", "height": 3.46, "shoulder_w": 0.58, "waist_w": 0.36, "hip_w": 0.40,
        "skin": (0.92, 0.75, 0.62), "hair": (0.07, 0.07, 0.09), "eye": (0.86, 0.72, 0.20),
        "torso_col": (0.09, 0.09, 0.11), "pants_col": (0.08, 0.08, 0.10), "boot_col": (0.12, 0.10, 0.10),
        "accent": (0.94, 0.93, 0.90), "accent2": (0.94, 0.78, 0.18),
        "hair_style": "sasuke_spiky", "outfit": "yonko_coat", "weapon": "kikoku_nodachi",
        "face_fx": ["shanks_scars", "stern_brows"], "scene_scale": 0.66,
        "bleach_weapon": "nozarashi",
    },
}

BLEACH_PROFILES = {
    "Ichigo":   {"style": "sword",    "sig": "sig_getsuga_tensho",  "torso_sx": 1.02, "torso_sy": 1.00, "torso_sz": 1.00, "arm_dx": 0.01, "facial_note": "5 facial bones + 9 morph targets"},
    "Aizen":    {"style": "sword",    "sig": "sig_kyoka_suigetsu",  "torso_sx": 1.04, "torso_sy": 1.02, "torso_sz": 1.00, "arm_dx": 0.02, "facial_note": "5 facial bones + 9 morph targets"},
    "Grimmjow": {"style": "brawler",  "sig": "sig_gran_rey_cero",   "torso_sx": 1.05, "torso_sy": 1.02, "torso_sz": 1.00, "arm_dx": 0.02, "facial_note": "5 facial bones + 9 morph targets"},
    "Urahara":  {"style": "sword",    "sig": "sig_benihime_slash",  "torso_sx": 1.00, "torso_sy": 1.00, "torso_sz": 1.00, "arm_dx": 0.00, "facial_note": "5 facial bones + 9 morph targets"},
    "Kenpachi": {"style": "heavy_wp", "sig": "sig_nozarashi_cleave","torso_sx": 1.14, "torso_sy": 1.10, "torso_sz": 1.04, "arm_dx": 0.06, "facial_note": "5 facial bones + 9 morph targets"},
}


def paint_bleach_textures():
    from PIL import Image, ImageDraw
    sys.path.insert(0, os.path.join(REPO_ROOT, "tools"))
    import build_anime_characters_v11 as v11

    for ch, spec in BLEACH_SPECS.items():
        v11.paint_face_texture(ch, spec)
        v11.paint_outfit_texture(ch, spec)

        # Enhance face textures with iconic Bleach facial features
        fpath = os.path.join(TEX_TMP, f"{ch}_face.png")
        img = Image.open(fpath).convert("RGB")
        d = ImageDraw.Draw(img)
        if ch == "Grimmjow":
            # Teal eye markings + white bone Hollow jaw mask fragment on right cheek
            d.polygon([(310, 290), (415, 275), (430, 355), (325, 365)], fill=(244, 244, 248), outline=(40, 42, 50))
            for tx in range(322, 412, 18):
                d.line([(tx, 286), (tx + 4, 356)], fill=(45, 48, 56), width=3)
            d.line([(160, 248), (225, 252)], fill=(38, 175, 210), width=5)
            d.line([(295, 252), (355, 248)], fill=(38, 175, 210), width=5)
        elif ch == "Kenpachi":
            # Black right eye patch with strap + facial scar
            d.ellipse([282, 200, 372, 276], fill=(16, 16, 20), outline=(180, 148, 42), width=4)
            d.line([(245, 190), (440, 285)], fill=(18, 18, 22), width=10)
            d.line([(170, 170), (205, 355)], fill=(176, 78, 72), width=6)
        img.save(fpath)

        # Enhance outfit textures with canonical Bleach patterns
        opath = os.path.join(TEX_TMP, f"{ch}_outfit.png")
        oimg = Image.open(opath).convert("RGB")
        od = ImageDraw.Draw(oimg)
        if ch == "Ichigo":
            # Black shihakusho + white V-collar + red-checkered baldric strap across chest
            od.rectangle([0, 0, 512, 512], fill=(22, 22, 28))
            od.polygon([(185, 0), (256, 150), (327, 0)], fill=(238, 238, 244))
            od.polygon([(205, 0), (256, 118), (307, 0)], fill=(24, 24, 30))
            for k in range(0, 512, 32):
                od.rectangle([k, k, k + 26, k + 26], fill=(208, 36, 36))
            od.rectangle([0, 320, 512, 358], fill=(236, 236, 240))
        elif ch == "Aizen":
            # Crisp white Captain haori over black shihakusho + violet-red obi
            od.rectangle([0, 0, 512, 512], fill=(242, 242, 248))
            od.rectangle([208, 0, 304, 512], fill=(22, 22, 28))
            od.rectangle([0, 310, 512, 356], fill=(128, 42, 142))
            od.rectangle([0, 468, 512, 512], fill=(28, 28, 36))
        elif ch == "Grimmjow":
            # Open white Arrancar jacket with black trim + blue-black sash
            od.rectangle([0, 0, 512, 512], fill=(244, 244, 248))
            od.rectangle([210, 40, 302, 340], fill=(240, 204, 178))
            od.ellipse([236, 230, 276, 270], fill=(18, 18, 24))  # Hollow hole
            od.rectangle([196, 0, 212, 512], fill=(20, 20, 26))
            od.rectangle([300, 0, 316, 512], fill=(20, 20, 26))
            od.rectangle([0, 336, 512, 384], fill=(24, 24, 32))
        elif ch == "Urahara":
            # Dark green haori with white diamond hem pattern over dark kimono
            od.rectangle([0, 0, 512, 512], fill=(24, 78, 48))
            od.rectangle([216, 0, 296, 512], fill=(28, 42, 36))
            for dx in range(16, 512, 48):
                od.polygon([(dx, 442), (dx + 22, 468), (dx, 494), (dx - 22, 468)], fill=(240, 240, 236))
        elif ch == "Kenpachi":
            # Ragged 11th Division white haori over black shihakusho + gold sash
            od.rectangle([0, 0, 512, 512], fill=(236, 234, 226))
            od.rectangle([196, 0, 316, 512], fill=(20, 20, 24))
            od.rectangle([0, 316, 512, 364], fill=(214, 176, 44))
            for zx in range(0, 512, 32):
                od.polygon([(zx, 456), (zx + 16, 512), (zx + 32, 456)], fill=(20, 20, 24))
        oimg.save(opath)

    # Paint Urahara's iconic green-and-white striped bucket hat (reusing law_hat.png slot!)
    himg = Image.new("RGB", (256, 256), (242, 244, 240))
    hd = ImageDraw.Draw(himg)
    for sx in range(0, 256, 32):
        hd.rectangle([sx, 0, sx + 16, 256], fill=(26, 128, 66))
    himg.save(os.path.join(TEX_TMP, "law_hat.png"))
    print(f"[BLEACH PAINT OK] Generated {len(BLEACH_SPECS) * 2 + 1} canonical Bleach textures in {TEX_TMP}")


def build_all_bleach_characters():
    sys.path.insert(0, os.path.join(REPO_ROOT, "tools"))
    import build_anime_characters_v11 as v11
    import rig_and_animate_characters as base_rig

    # Register Bleach specs and profiles into the proven v11/v10 pipeline
    v11.OUT_DIR = OUT_DIR
    for ch, spec in BLEACH_SPECS.items():
        v11.CHAR_SPECS[ch] = spec
        base_rig.CHAR_PROFILES[ch] = BLEACH_PROFILES[ch]

    metrics = {}
    for ch in ["Ichigo", "Aizen", "Grimmjow", "Urahara", "Kenpachi"]:
        m = v11.build_character(ch)
        m["output_glb"] = f"res://assets/characters/bleach_rigged/{ch}.glb"
        m["franchise"] = "Bleach"
        metrics[ch] = m
        print(
            f"[BLEACH V11 OK] {ch:10s} | tris: {m['output_tris']:5d} | verts: {m['output_verts']:5d} | "
            f"bones: {m['bone_count']:2d} | shapes: {m['blend_shapes']} | anims: {m['animation_count']:2d} | "
            f"unweighted: {m['unweighted_verts']} | size: {m['glb_size_kb']} KB"
        )

    mpath = os.path.join(OUT_DIR, "bleach_production_metrics.json")
    with open(mpath, "w") as f:
        json.dump(metrics, f, indent=2)
    print(f"Wrote Bleach metrics: {mpath}")


if __name__ == "__main__":
    if PAINT_ONLY:
        paint_bleach_textures()
    else:
        build_all_bleach_characters()
