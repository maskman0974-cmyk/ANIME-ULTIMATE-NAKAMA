#!/usr/bin/env python3
"""
ANU V2.0 — Anime Cinematic Dialogue CG Illustration Generator (640x360 PNG)
Produces 6 dramatic full-bleed anime event illustrations in assets/cg/ for major
arc openings, confrontations, permanent character evolutions, and conclusions.
"""
import math
import os
import random
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "assets", "cg")
os.makedirs(OUT_DIR, exist_ok=True)


def make_cg(name, sky_top, sky_bot, accent1, accent2, motif):
    W, H = 640, 360
    img = Image.new("RGB", (W, H), sky_top)
    dr = ImageDraw.Draw(img)
    rng = random.Random(hash(name) & 0xFFFF)

    # Gradient sky
    for y in range(H):
        t = y / float(H)
        c = tuple(int(sky_top[i] + (sky_bot[i] - sky_top[i]) * t) for i in range(3))
        dr.line([(0, y), (W, y)], fill=c)

    # Dramatic anime horizon burst & diagonal speedlines
    cx, cy = W // 2, int(H * 0.44)
    for r in range(240, 20, -24):
        f = 1.0 - (r / 260.0)
        c = tuple(min(255, int(sky_bot[i] * (1 - f) + accent1[i] * f)) for i in range(3))
        dr.ellipse([cx - r, cy - r, cx + r, cy + r], fill=c)
    for deg in range(0, 360, 12):
        rad = math.radians(deg)
        dr.line([(cx + math.cos(rad) * 70, cy + math.sin(rad) * 70),
                 (cx + math.cos(rad) * 420, cy + math.sin(rad) * 420)], fill=accent2, width=2)

    # Motif silhouettes
    if motif == "marineford":
        # Ice bay + Execution Scaffold + Marine Pagoda silhouette
        dr.rectangle([0, 250, W, H], fill=(120, 168, 208))
        dr.polygon([(220, 250), (260, 120), (380, 120), (420, 250)], fill=(32, 26, 42))
        dr.rectangle([280, 80, 360, 125], fill=(24, 22, 36))
        # Magma & Ice clash beams
        dr.line([(40, 310), (310, 170)], fill=(255, 96, 36), width=14)
        dr.line([(600, 310), (330, 170)], fill=(120, 224, 255), width=14)
    elif motif == "valley":
        # Twin cliff statues + giant glowing waterfall
        dr.polygon([(0, 80), (190, 95), (220, 360), (0, 360)], fill=(28, 34, 46))
        dr.polygon([(640, 80), (450, 95), (420, 360), (640, 360)], fill=(28, 34, 46))
        dr.rectangle([235, 110, 405, 360], fill=(96, 186, 242))
        for x in range(245, 400, 18):
            dr.line([(x, 110), (x, 360)], fill=(214, 242, 255), width=5)
        dr.ellipse([270, 175, 370, 275], outline=(255, 214, 72), width=6)
    elif motif == "wano":
        # Torii gate + Sakura moon + Onigashima horns
        dr.ellipse([235, 40, 405, 210], fill=(252, 222, 234))
        dr.polygon([(80, 360), (140, 150), (185, 360)], fill=(36, 26, 52))
        dr.polygon([(560, 360), (500, 150), (455, 360)], fill=(36, 26, 52))
        dr.rectangle([210, 180, 430, 200], fill=(208, 36, 44))
        dr.rectangle([235, 200, 255, 360], fill=(184, 28, 36))
        dr.rectangle([385, 200, 405, 360], fill=(184, 28, 36))
        for _ in range(45):
            px, py = rng.randint(20, W - 20), rng.randint(20, H - 40)
            dr.ellipse([px, py, px + 9, py + 6], fill=(252, 168, 204))
    elif motif == "evolution":
        # Golden-violet awakening vortex & ascending silhouette
        for r in range(180, 20, -18):
            dr.ellipse([cx - r, cy - r, cx + r, cy + r], outline=accent1 if (r // 18) % 2 == 0 else accent2, width=4)
        dr.polygon([(cx - 42, 340), (cx - 18, 170), (cx, 130), (cx + 18, 170), (cx + 42, 340)], fill=(248, 246, 255))
    elif motif == "convergence":
        # Three intersecting dimensional portals (Red OP / Orange Naruto / Blue DBZ)
        dr.ellipse([90, 95, 270, 275], outline=(242, 58, 52), width=10)
        dr.ellipse([230, 65, 410, 245], outline=(252, 162, 38), width=10)
        dr.ellipse([370, 95, 550, 275], outline=(56, 174, 252), width=10)
    else:
        # Victory dawn rays
        dr.rectangle([0, 270, W, H], fill=(28, 38, 62))
        for x in range(120, 540, 80):
            dr.ellipse([x - 16, 220, x + 16, 252], fill=(24, 28, 42))
            dr.polygon([(x - 24, 320), (x - 14, 252), (x + 14, 252), (x + 24, 320)], fill=(24, 28, 42))

    # Crisp manga letterbox framing
    dr.rectangle([0, 0, W, 14], fill=(14, 16, 24))
    dr.rectangle([0, H - 14, W, H], fill=(14, 16, 24))
    out_p = os.path.join(OUT_DIR, f"{name}.png")
    img.save(out_p, "PNG", optimize=True)
    print("  [CG]", out_p)


def main():
    make_cg("cg_marineford_clash", (64, 24, 42), (218, 102, 52), (255, 196, 86), (118, 214, 255), "marineford")
    make_cg("cg_valley_destiny", (22, 46, 98), (118, 178, 224), (242, 232, 196), (224, 66, 74), "valley")
    make_cg("cg_wano_dawn", (44, 22, 78), (228, 128, 158), (255, 212, 126), (252, 158, 198), "wano")
    make_cg("cg_evolution_awakening", (24, 18, 56), (92, 42, 148), (255, 214, 62), (96, 224, 255), "evolution")
    make_cg("cg_nexus_convergence", (20, 16, 52), (124, 52, 156), (255, 196, 74), (168, 96, 255), "convergence")
    make_cg("cg_party_victory", (24, 86, 168), (246, 176, 86), (255, 238, 148), (255, 196, 92), "victory")
    print("Generated 6 cinematic CG illustrations in assets/cg/.")


if __name__ == "__main__":
    main()
