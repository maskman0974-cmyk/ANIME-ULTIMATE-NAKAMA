#!/usr/bin/env python3
"""
ANU Character Production Pipeline (Phases 1 & 2)
Upgrades the 16 unrigged stylized v9.0 GLBs into fully rigged, skinned,
morph-target facial-rigged, animated GLB assets for Godot 4.3 (Android).

Immutable inputs:  assets/characters/anu_v9/<Name>.glb
Production output: assets/characters/anu_v10_rigged/<Name>.glb

Usage:
  blender --background --python tools/rig_and_animate_characters.py -- [--chars Sanji,Frieza] [--render-qa /tmp/qa_renders]
"""

import bpy
import bmesh
import json
import math
import os
import sys
from mathutils import Vector, Euler, Matrix

# Parse CLI args after "--"
argv = sys.argv
if "--" in argv:
    argv = argv[argv.index("--") + 1:]
else:
    argv = []

selected_chars = None
render_qa_dir = None
i = 0
while i < len(argv):
    if argv[i] == "--chars" and i + 1 < len(argv):
        selected_chars = set(argv[i + 1].split(","))
        i += 2
    elif argv[i] == "--render-qa" and i + 1 < len(argv):
        render_qa_dir = argv[i + 1]
        i += 2
    else:
        i += 1

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SRC_DIR = os.path.join(REPO_ROOT, "assets", "characters", "anu_v9")
OUT_DIR = os.path.join(REPO_ROOT, "assets", "characters", "anu_v10_rigged")
os.makedirs(OUT_DIR, exist_ok=True)

ALL_CHARACTERS = [
    "Sanji", "Nami", "Shanks", "Whitebeard", "Trafalgar_Law",
    "Sasuke", "Sakura", "Itachi", "Gaara", "Madara",
    "Vegeta", "Gohan", "Piccolo", "Frieza", "Future_Trunks", "Android_18",
]

# Character-specific production profiles: fighting style, signature clip name, proportion tweaks
CHAR_PROFILES = {
    "Sanji":         {"style": "kick",     "sig": "sig_kick_combo",     "torso_sx": 1.00, "torso_sy": 1.00, "torso_sz": 1.00, "arm_dx": 0.00, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Nami":          {"style": "caster",   "sig": "sig_lightning_cast", "torso_sx": 0.90, "torso_sy": 0.92, "torso_sz": 1.00, "arm_dx": -0.03, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Shanks":        {"style": "sword",    "sig": "sig_sword_slash",    "torso_sx": 1.04, "torso_sy": 1.02, "torso_sz": 1.00, "arm_dx": 0.02, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Whitebeard":    {"style": "heavy_wp", "sig": "sig_quake_slam",     "torso_sx": 1.14, "torso_sy": 1.10, "torso_sz": 1.04, "arm_dx": 0.06, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Trafalgar_Law": {"style": "sword",    "sig": "sig_room_slash",     "torso_sx": 0.98, "torso_sy": 0.98, "torso_sz": 1.02, "arm_dx": 0.00, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Sasuke":        {"style": "sword",    "sig": "sig_chidori_blade",  "torso_sx": 0.98, "torso_sy": 0.98, "torso_sz": 1.00, "arm_dx": 0.00, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Sakura":        {"style": "brawler",  "sig": "sig_cherry_smash",   "torso_sx": 0.90, "torso_sy": 0.92, "torso_sz": 1.00, "arm_dx": -0.03, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Itachi":        {"style": "ninja",    "sig": "sig_genjutsu_cast",  "torso_sx": 0.98, "torso_sy": 0.98, "torso_sz": 1.01, "arm_dx": 0.00, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Gaara":         {"style": "caster",   "sig": "sig_sand_control",   "torso_sx": 0.96, "torso_sy": 0.96, "torso_sz": 1.00, "arm_dx": -0.01, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Madara":        {"style": "sword",    "sig": "sig_warlord_cleave", "torso_sx": 1.06, "torso_sy": 1.04, "torso_sz": 1.02, "arm_dx": 0.02, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Vegeta":        {"style": "beam",     "sig": "sig_energy_beam",    "torso_sx": 1.04, "torso_sy": 1.02, "torso_sz": 0.98, "arm_dx": 0.02, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Gohan":         {"style": "beam",     "sig": "sig_energy_beam",    "torso_sx": 0.98, "torso_sy": 0.98, "torso_sz": 1.00, "arm_dx": 0.00, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Piccolo":       {"style": "beam_ext", "sig": "sig_special_beam",   "torso_sx": 1.02, "torso_sy": 1.00, "torso_sz": 1.04, "arm_dx": 0.02, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets; source GLB uses turban/head cap without separate antennae meshes"},
    "Frieza":        {"style": "agile_ki", "sig": "sig_death_beam",     "torso_sx": 0.92, "torso_sy": 0.92, "torso_sz": 0.98, "arm_dx": -0.02, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Future_Trunks": {"style": "sword",    "sig": "sig_sword_barrage",  "torso_sx": 1.00, "torso_sy": 0.98, "torso_sz": 1.00, "arm_dx": 0.00, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
    "Android_18":    {"style": "martial",  "sig": "sig_martial_blitz",  "torso_sx": 0.90, "torso_sy": 0.92, "torso_sz": 1.00, "arm_dx": -0.03, "facial_note": "Eyes/pupils/brows/mouth rigged via 5 facial bones + 9 morph targets"},
}

# Roles that are over-tessellated small spheres (642 verts = 1,280 tris each) safe to optimize for Android
OPTIMIZE_RATIOS = {
    "pupil_l": 0.16, "pupil_r": 0.16,
    "eye_l": 0.22, "eye_r": 0.22,
    "ear_l": 0.22, "ear_r": 0.22,
    "nose": 0.20,
    "knee_l": 0.25, "knee_r": 0.25,
    "hand_l": 0.32, "hand_r": 0.32,
    "shoulder_l": 0.32, "shoulder_r": 0.32,
    "foot_l": 0.35, "foot_r": 0.35,
    "tail_tip": 0.28, "head_crest": 0.30,
    "armor_shoulder_l": 0.35, "armor_shoulder_r": 0.35,
    "hair_crown": 0.45, "hair_back": 0.45,
    "pelvis": 0.45, "torso": 0.55, "head": 0.50, "gourd": 0.45,
}


def classify_part(char_name, idx, ctr, sz):
    cx, cy, cz = ctr
    sx, sy, sz_z = sz
    fixed = {
        0: "foot_r", 1: "leg_r", 2: "knee_r",
        3: "foot_l", 4: "leg_l", 5: "knee_l",
        6: "torso", 7: "pelvis", 8: "neck", 9: "head",
        10: "ear_r", 11: "eye_r", 12: "pupil_r", 13: "brow_r",
        14: "ear_l", 15: "eye_l", 16: "pupil_l", 17: "brow_l",
        18: "nose", 19: "mouth", 20: "hair_crown",
    }
    if idx in fixed:
        return fixed[idx]
    if abs(cx - (-0.47)) < 0.03 and abs(cz - 1.84) < 0.05: return "shoulder_r"
    if abs(cx - (0.47)) < 0.03 and abs(cz - 1.84) < 0.05: return "shoulder_l"
    if abs(cx - (-0.56)) < 0.03 and abs(cz - 1.47) < 0.05: return "arm_r"
    if abs(cx - (0.56)) < 0.03 and abs(cz - 1.47) < 0.05: return "arm_l"
    if abs(cx - (-0.60)) < 0.03 and abs(cz - 1.16) < 0.05: return "hand_r"
    if abs(cx - (0.60)) < 0.03 and abs(cz - 1.16) < 0.05: return "hand_l"
    if cx < -0.35 and cz > 1.92 and sz_z < 0.4: return "armor_shoulder_r"
    if cx > 0.35 and cz > 1.92 and sz_z < 0.4: return "armor_shoulder_l"
    if cx >= 0.68 and abs(cy - 0.12) < 0.10: return "weapon"
    if char_name == "Frieza" and cy > 0.28 and cz < 1.65:
        return "tail_tip" if cx > 0.6 else "tail_seg"
    if char_name == "Frieza" and cz > 2.92: return "head_crest"
    if char_name == "Gaara" and cy > 0.25 and cz > 1.3: return "gourd"
    if char_name == "Trafalgar_Law" and cz > 2.92: return "hat"
    if abs(cz - 2.78) < 0.03 and abs(cx) < 0.05 and sy < 0.15: return "headband"
    if cz > 3.15: return "hair_spike"
    if abs(cy - 0.17) < 0.05 and abs(cz - 2.48) < 0.05: return "hair_back"
    if abs(cz - 2.224) < 0.05 and cx < -0.2: return "hair_side_r"
    if abs(cz - 2.224) < 0.05 and cx > 0.2: return "hair_side_l"
    if cz > 2.55 and cy < -0.05: return "hair_bang"
    if cy >= 0.35 and cz > 1.6 and sz_z >= 0.9: return "cape"
    if cy >= 0.30 and cz > 2.2 and sz_z < 0.25: return "collar"
    if cy >= 0.22 and abs(cz - 1.91) < 0.05: return "armor_back"
    if abs(cz - 1.78) < 0.05 and sx > 0.7: return "torso_strap"
    if cy < -0.25 and cz > 1.55 and cz < 1.95: return "chest_detail"
    raise ValueError(f"Unclassified part for {char_name}[{idx}]: ctr={ctr} sz={sz}")


def bbox_world(obj):
    mw = obj.matrix_world
    mn = Vector((1e9, 1e9, 1e9))
    mx = Vector((-1e9, -1e9, -1e9))
    for v in obj.data.vertices:
        w = mw @ v.co
        for k in range(3):
            mn[k] = min(mn[k], w[k])
            mx[k] = max(mx[k], w[k])
    return mn, mx


def bake_world_transform(obj):
    """Apply world transform directly into mesh vertices and reset object transform."""
    mw = obj.matrix_world.copy()
    obj.parent = None
    obj.matrix_world = Matrix.Identity(4)
    obj.data.transform(mw)
    obj.data.update()


def subdivide_cylinder_along_axis(obj, cuts=6, axis='Z'):
    """Add evenly spaced horizontal loop cuts along a limb/tail cylinder or box for clean joint bending."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bm.verts.ensure_lookup_table()
    ax = {'X': 0, 'Y': 1, 'Z': 2}[axis]
    vals = [v.co[ax] for v in bm.verts]
    lo, hi = min(vals), max(vals)
    span = hi - lo
    if span < 1e-4:
        bm.free()
        return
    # Cut with bisection planes at evenly spaced intervals along axis
    normal = Vector((1, 0, 0)) if ax == 0 else (Vector((0, 1, 0)) if ax == 1 else Vector((0, 0, 1)))
    for k in range(1, cuts):
        pos = lo + span * (k / float(cuts))
        plane_co = normal * pos
        geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
        bmesh.ops.bisect_plane(bm, geom=geom, plane_co=plane_co, plane_no=normal, clear_inner=False, clear_outer=False)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()


def clean_and_optimize_part(obj, role):
    """Clean degenerate geometry, fix outward normals, smooth shade, and optimize over-tessellated spheres."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    # Remove zero-area faces
    bad = [f for f in bm.faces if f.calc_area() < 1e-8]
    if bad:
        bmesh.ops.delete(bm, geom=bad, context='FACES')
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()

    # Optimize over-tessellated spheres cleanly without altering silhouette
    ratio = OPTIMIZE_RATIOS.get(role)
    if ratio is not None and len(obj.data.polygons) > 120:
        mod = obj.modifiers.new(name="OptDecimate", type='DECIMATE')
        mod.decimate_type = 'COLLAPSE'
        mod.ratio = ratio
        mod.use_collapse_triangulate = False
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=mod.name)

    # Smooth shading on organic/curved parts, flat on crisp boxy accents/weapons
    flat_roles = {"brow_l", "brow_r", "mouth", "chest_detail", "torso_strap", "headband", "collar", "armor_back", "weapon"}
    use_smooth = role not in flat_roles
    for p in obj.data.polygons:
        p.use_smooth = use_smooth
    obj.data.update()


def repair_geometry(parts_by_role, profile):
    """
    Phase 1.1: Close floating gaps, ground feet at Z=0, add joint loops,
    apply character-specific proportions, and align weapons/accessories.
    """
    Z_SHIFT = -0.08  # Source feet bottom is at Z=0.08 -> shift to exact Z=0.0
    tsx, tsy, tsz = profile["torso_sx"], profile["torso_sy"], profile["torso_sz"]
    arm_dx = profile["arm_dx"]

    for role, objs in parts_by_role.items():
        for obj in objs:
            # 1. Ground shift Z -= 0.08
            for v in obj.data.vertices:
                v.co.z += Z_SHIFT

            # 2. Close floating gaps & reshape per anatomical role
            if role in ("leg_l", "leg_r"):
                # Extend top from ~0.785 up to 1.00 (cleanly inside Pelvis), bottom touches boot at 0.16
                zs = [v.co.z for v in obj.data.vertices]
                zmin, zmax = min(zs), max(zs)
                for v in obj.data.vertices:
                    t = (v.co.z - zmin) / max(1e-5, zmax - zmin)
                    v.co.z = 0.16 + t * (1.00 - 0.16)
                obj.data.update()
                subdivide_cylinder_along_axis(obj, cuts=7, axis='Z')

            elif role in ("knee_l", "knee_r"):
                # Original sits floating at Z=0.74 (old 0.82) -> position as proper knee pad at Z=0.56
                for v in obj.data.vertices:
                    v.co.z -= 0.18

            elif role in ("arm_l", "arm_r"):
                sign = 1.0 if role == "arm_l" else -1.0
                zs = [v.co.z for v in obj.data.vertices]
                zmin, zmax = min(zs), max(zs)
                for v in obj.data.vertices:
                    t = (v.co.z - zmin) / max(1e-5, zmax - zmin)
                    v.co.z = 1.08 + t * (1.76 - 1.08)
                    v.co.x += sign * arm_dx
                obj.data.update()
                subdivide_cylinder_along_axis(obj, cuts=7, axis='Z')

            elif role in ("shoulder_l", "shoulder_r", "hand_l", "hand_r", "armor_shoulder_l", "armor_shoulder_r"):
                sign = 1.0 if role.endswith("_l") else -1.0
                for v in obj.data.vertices:
                    v.co.x += sign * arm_dx

            elif role == "neck":
                # Extend bottom into chest (1.90) and top into head (2.34) to eliminate floating neck gap
                zs = [v.co.z for v in obj.data.vertices]
                zmin, zmax = min(zs), max(zs)
                for v in obj.data.vertices:
                    t = (v.co.z - zmin) / max(1e-5, zmax - zmin)
                    v.co.z = 1.90 + t * (2.34 - 1.90)
                obj.data.update()
                subdivide_cylinder_along_axis(obj, cuts=3, axis='Z')

            elif role == "torso":
                # Apply character proportion scaling around torso center (0, 0, 1.54)
                for v in obj.data.vertices:
                    v.co.x *= tsx
                    v.co.y *= tsy
                    v.co.z = 1.54 + (v.co.z - 1.54) * tsz
                obj.data.update()
                subdivide_cylinder_along_axis(obj, cuts=4, axis='Z')

            elif role == "pelvis":
                for v in obj.data.vertices:
                    v.co.x *= (0.5 + 0.5 * tsx)
                    v.co.y *= (0.5 + 0.5 * tsy)
                    # Slight upward reach so waist overlaps cleanly with torso
                    if v.co.z > 1.04:
                        v.co.z += 0.04

            elif role in ("chest_detail", "torso_strap", "armor_back", "collar"):
                for v in obj.data.vertices:
                    v.co.x *= tsx
                    v.co.y *= tsy
                if role == "cape":
                    pass

            elif role == "cape":
                for v in obj.data.vertices:
                    v.co.x *= tsx
                    v.co.y = v.co.y * tsy - 0.04  # Tuck slightly closer to back
                obj.data.update()
                subdivide_cylinder_along_axis(obj, cuts=6, axis='Z')
                subdivide_cylinder_along_axis(obj, cuts=3, axis='X')

            elif role == "tail_seg":
                # Tuck Frieza tail root cleanly into pelvis back (0.05, 0.22, 1.04) and subdivide along X
                xs = [v.co.x for v in obj.data.vertices]
                xmin, xmax = min(xs), max(xs)
                for v in obj.data.vertices:
                    t = (v.co.x - xmin) / max(1e-5, xmax - xmin)
                    # Shift base into pelvis slightly
                    v.co.x = (0.04 if t < 0.05 else v.co.x)
                    v.co.y -= 0.05 * (1.0 - t)
                    v.co.z -= 0.08 * (1.0 - t)
                obj.data.update()
                subdivide_cylinder_along_axis(obj, cuts=8, axis='X')

            elif role == "gourd":
                # Tuck Gaara's sand gourd flush against upper back
                for v in obj.data.vertices:
                    v.co.y -= 0.08
                    v.co.x -= 0.06

            elif role == "weapon":
                # Tuck held weapon grip cleanly into Hand_L palm (~ +0.60 + arm_dx, -0.02, 1.08)
                for v in obj.data.vertices:
                    v.co.x += (-0.14 + arm_dx)
                    v.co.y -= 0.12

            elif role == "hair_back":
                subdivide_cylinder_along_axis(obj, cuts=4, axis='Z')

            obj.data.update()
            clean_and_optimize_part(obj, role)


def create_skeleton(char_name, parts_by_role, profile):
    """Phase 1.2: Create standardized IK-compatible humanoid + character-specific skeleton."""
    arm_dx = profile["arm_dx"]
    arm_data = bpy.data.armatures.new(f"{char_name}_Armature")
    arm_obj = bpy.data.objects.new(f"{char_name}_Rig", arm_data)
    bpy.context.scene.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm_data.edit_bones

    def add_bone(name, head, tail, parent=None, connected=False):
        b = eb.new(name)
        b.head = Vector(head)
        b.tail = Vector(tail)
        if parent is not None:
            b.parent = eb[parent]
            b.use_connect = connected
        return b

    # Core spine chain
    add_bone("Root",   (0.0, 0.0, 0.00), (0.0, 0.0, 0.30))
    add_bone("Pelvis", (0.0, 0.0, 0.96), (0.0, 0.0, 1.18), "Root")
    add_bone("Spine",  (0.0, 0.0, 1.18), (0.0, 0.0, 1.54), "Pelvis", True)
    add_bone("Chest",  (0.0, 0.0, 1.54), (0.0, 0.0, 1.98), "Spine", True)
    add_bone("Neck",   (0.0, 0.0, 1.98), (0.0, 0.0, 2.24), "Chest", True)
    add_bone("Head",   (0.0, 0.0, 2.24), (0.0, 0.0, 2.84), "Neck", True)

    # Facial rig bones (children of Head)
    add_bone("Eye_L",  ( 0.115, -0.26, 2.58), ( 0.115, -0.34, 2.58), "Head")
    add_bone("Eye_R",  (-0.115, -0.26, 2.58), (-0.115, -0.34, 2.58), "Head")
    add_bone("Brow_L", ( 0.115, -0.26, 2.68), ( 0.115, -0.34, 2.68), "Head")
    add_bone("Brow_R", (-0.115, -0.26, 2.68), (-0.115, -0.34, 2.68), "Head")
    add_bone("Jaw",    ( 0.000, -0.22, 2.42), ( 0.000, -0.34, 2.38), "Head")

    # Arms (+X = Left, -X = Right when facing -Y in Blender / +Z in Godot)
    for side, s in (("L", 1.0), ("R", -1.0)):
        sx_sh = s * (0.34 + arm_dx)
        sx_ua = s * (0.49 + arm_dx)
        sx_el = s * (0.56 + arm_dx)
        sx_wr = s * (0.60 + arm_dx)
        add_bone(f"Shoulder_{side}", (s * 0.14, 0.0, 1.80), (sx_sh, 0.0, 1.78), "Chest")
        add_bone(f"UpperArm_{side}", (sx_ua,    0.0, 1.76), (sx_el, 0.0, 1.42), f"Shoulder_{side}")
        add_bone(f"LowerArm_{side}", (sx_el,    0.0, 1.42), (sx_wr, -0.02, 1.12), f"UpperArm_{side}", True)
        add_bone(f"Hand_{side}",     (sx_wr,   -0.02, 1.12), (sx_wr, -0.03, 0.99), f"LowerArm_{side}", True)
        add_bone(f"Finger_{side}",   (sx_wr,   -0.03, 0.99), (sx_wr, -0.05, 0.90), f"Hand_{side}", True)

    # Legs
    for side, s in (("L", 1.0), ("R", -1.0)):
        lx = s * 0.22
        add_bone(f"Thigh_{side}", (lx, 0.0, 0.96), (lx, -0.01, 0.56), "Pelvis")
        add_bone(f"Shin_{side}",  (lx, -0.01, 0.56), (lx, 0.00, 0.16), f"Thigh_{side}", True)
        add_bone(f"Foot_{side}",  (lx, 0.00, 0.16), (lx, -0.14, 0.05), f"Shin_{side}", True)
        add_bone(f"Toe_{side}",   (lx, -0.14, 0.05), (lx, -0.32, 0.04), f"Foot_{side}", True)

    # Character-specific secondary controls
    if "cape" in parts_by_role:
        add_bone("Cape_01", (0.0, 0.32, 2.02), (0.0, 0.35, 1.66), "Chest")
        add_bone("Cape_02", (0.0, 0.35, 1.66), (0.0, 0.37, 1.32), "Cape_01", True)
        add_bone("Cape_03", (0.0, 0.37, 1.32), (0.0, 0.39, 1.02), "Cape_02", True)

    if "tail_seg" in parts_by_role:
        add_bone("Tail_01", (0.04, 0.22, 1.06), (0.30, 0.29, 1.18), "Pelvis")
        add_bone("Tail_02", (0.30, 0.29, 1.18), (0.56, 0.35, 1.30), "Tail_01", True)
        add_bone("Tail_03", (0.56, 0.35, 1.30), (0.82, 0.43, 1.44), "Tail_02", True)

    if "hair_back" in parts_by_role:
        add_bone("Hair_Back_01", (0.0, 0.18, 2.66), (0.0, 0.22, 2.30), "Head")
        add_bone("Hair_Back_02", (0.0, 0.22, 2.30), (0.0, 0.24, 1.92), "Hair_Back_01", True)
    if "hair_side_l" in parts_by_role:
        add_bone("Hair_L", ( 0.28, -0.02, 2.48), ( 0.30, -0.02, 1.90), "Head")
    if "hair_side_r" in parts_by_role:
        add_bone("Hair_R", (-0.28, -0.02, 2.48), (-0.30, -0.02, 1.90), "Head")
    if "hair_bang" in parts_by_role or "hair_spike" in parts_by_role:
        add_bone("Hair_Front", (0.0, -0.10, 2.78), (0.0, -0.16, 2.50), "Head")

    if "armor_shoulder_l" in parts_by_role:
        add_bone("Armor_L", ( 0.40 + arm_dx, 0.04, 1.92), ( 0.65 + arm_dx, 0.04, 1.96), "Shoulder_L")
    if "armor_shoulder_r" in parts_by_role:
        add_bone("Armor_R", (-0.40 - arm_dx, 0.04, 1.92), (-0.65 - arm_dx, 0.04, 1.96), "Shoulder_R")

    if "gourd" in parts_by_role:
        add_bone("Gourd", (0.34, 0.26, 1.56), (0.46, 0.30, 1.88), "Chest")

    if "weapon" in parts_by_role:
        wx = 0.60 + arm_dx
        add_bone("Weapon", (wx, -0.02, 1.08), (wx, -0.02, 2.20), "Hand_L")

    bpy.ops.object.mode_set(mode='OBJECT')
    return arm_obj


def smoothstep(edge0, edge1, x):
    t = max(0.0, min(1.0, (x - edge0) / max(1e-6, edge1 - edge0)))
    return t * t * (3.0 - 2.0 * t)


def assign_part_weights(obj, role, bone_names):
    """Phase 1.3: Deterministic anatomical smooth skin weights per mesh part (zero bleed, zero unweighted)."""
    vgs = {}
    for b in bone_names:
        vgs[b] = obj.vertex_groups.new(name=b)

    def add_w(vg_name, vi, w):
        if w > 1e-4 and vg_name in vgs:
            vgs[vg_name].add([vi], float(w), 'REPLACE')

    verts = obj.data.vertices
    zs = [v.co.z for v in verts] if verts else [0.0]
    xs = [v.co.x for v in verts] if verts else [0.0]
    zmin, zmax = min(zs), max(zs)
    xmin, xmax = min(xs), max(xs)

    for v in verts:
        vi = v.index
        x, y, z = v.co.x, v.co.y, v.co.z

        if role == "pelvis":
            w_spine = smoothstep(1.08, 1.24, z) * 0.35
            add_w("Pelvis", vi, 1.0 - w_spine)
            add_w("Spine", vi, w_spine)

        elif role == "torso":
            # Smooth 3-band blend: Pelvis (bottom) -> Spine (mid) -> Chest (upper)
            if z < 1.32:
                t = smoothstep(1.04, 1.32, z)
                add_w("Pelvis", vi, 1.0 - t)
                add_w("Spine", vi, t)
            elif z < 1.72:
                t = smoothstep(1.36, 1.72, z)
                add_w("Spine", vi, 1.0 - t)
                add_w("Chest", vi, t)
            else:
                add_w("Chest", vi, 1.0)

        elif role in ("chest_detail", "torso_strap", "armor_back", "collar"):
            if z < 1.48:
                t = smoothstep(1.22, 1.48, z)
                add_w("Spine", vi, 1.0 - t)
                add_w("Chest", vi, t)
            else:
                add_w("Chest", vi, 1.0)

        elif role == "neck":
            t = smoothstep(1.94, 2.26, z)
            add_w("Chest", vi, (1.0 - t) * 0.5)
            add_w("Neck", vi, 0.5 + 0.5 * (1.0 - abs(2.0 * t - 1.0)))
            add_w("Head", vi, t * 0.5)

        elif role in ("head", "ear_l", "ear_r", "nose", "hair_crown", "hat", "headband", "head_crest"):
            add_w("Head", vi, 1.0)

        elif role in ("eye_l", "pupil_l"):
            add_w("Eye_L", vi, 1.0)
        elif role in ("eye_r", "pupil_r"):
            add_w("Eye_R", vi, 1.0)
        elif role == "brow_l":
            add_w("Brow_L", vi, 1.0)
        elif role == "brow_r":
            add_w("Brow_R", vi, 1.0)
        elif role == "mouth":
            add_w("Jaw", vi, 1.0)

        elif role == "hair_back":
            if "Hair_Back_01" in vgs:
                t = (zmax - z) / max(1e-5, zmax - zmin)  # 0 at top -> 1 at bottom
                if t < 0.35:
                    u = smoothstep(0.05, 0.35, t)
                    add_w("Head", vi, 1.0 - u)
                    add_w("Hair_Back_01", vi, u)
                else:
                    u = smoothstep(0.45, 0.85, t)
                    add_w("Hair_Back_01", vi, 1.0 - u)
                    add_w("Hair_Back_02", vi, u)
            else:
                add_w("Head", vi, 1.0)

        elif role == "hair_side_l":
            if "Hair_L" in vgs:
                t = smoothstep(zmax - 0.10, zmin + 0.08, z)
                add_w("Head", vi, 1.0 - t * 0.85)
                add_w("Hair_L", vi, t * 0.85)
            else:
                add_w("Head", vi, 1.0)

        elif role == "hair_side_r":
            if "Hair_R" in vgs:
                t = smoothstep(zmax - 0.10, zmin + 0.08, z)
                add_w("Head", vi, 1.0 - t * 0.85)
                add_w("Hair_R", vi, t * 0.85)
            else:
                add_w("Head", vi, 1.0)

        elif role in ("hair_bang", "hair_spike"):
            if "Hair_Front" in vgs:
                add_w("Head", vi, 0.55)
                add_w("Hair_Front", vi, 0.45)
            else:
                add_w("Head", vi, 1.0)

        elif role in ("shoulder_l", "shoulder_r"):
            side = "L" if role == "shoulder_l" else "R"
            t = smoothstep(1.88, 1.66, z)
            add_w(f"Shoulder_{side}", vi, 1.0 - t * 0.65)
            add_w(f"UpperArm_{side}", vi, t * 0.65)

        elif role in ("armor_shoulder_l", "armor_shoulder_r"):
            side = "L" if role == "armor_shoulder_l" else "R"
            if f"Armor_{side}" in vgs:
                add_w(f"Armor_{side}", vi, 0.85)
                add_w("Chest", vi, 0.15)
            else:
                add_w(f"Shoulder_{side}", vi, 1.0)

        elif role in ("arm_l", "arm_r"):
            side = "L" if role == "arm_l" else "R"
            # Smooth UpperArm (1.76..1.42) <-> LowerArm (1.42..1.12) <-> Hand (bottom)
            if z > 1.50:
                t = smoothstep(1.76, 1.58, z)
                add_w(f"Shoulder_{side}", vi, (1.0 - t) * 0.30)
                add_w(f"UpperArm_{side}", vi, 0.70 + t * 0.30)
            elif z > 1.32:
                # Elbow smooth blend zone [1.50 .. 1.32]
                t = smoothstep(1.50, 1.32, z)
                add_w(f"UpperArm_{side}", vi, 1.0 - t)
                add_w(f"LowerArm_{side}", vi, t)
            else:
                t = smoothstep(1.18, 1.08, z) * 0.35
                add_w(f"LowerArm_{side}", vi, 1.0 - t)
                add_w(f"Hand_{side}", vi, t)

        elif role in ("hand_l", "hand_r"):
            side = "L" if role == "hand_l" else "R"
            t = smoothstep(1.04, 0.96, z) * 0.75
            add_w(f"Hand_{side}", vi, 1.0 - t)
            add_w(f"Finger_{side}", vi, t)

        elif role in ("leg_l", "leg_r"):
            side = "L" if role == "leg_l" else "R"
            # Smooth Pelvis tuck -> Thigh (0.96..0.56) -> Knee blend -> Shin (0.56..0.16)
            if z > 0.88:
                t = smoothstep(1.00, 0.88, z)
                add_w("Pelvis", vi, (1.0 - t) * 0.35)
                add_w(f"Thigh_{side}", vi, 0.65 + t * 0.35)
            elif z > 0.64:
                add_w(f"Thigh_{side}", vi, 1.0)
            elif z > 0.48:
                t = smoothstep(0.64, 0.48, z)
                add_w(f"Thigh_{side}", vi, 1.0 - t)
                add_w(f"Shin_{side}", vi, t)
            elif z > 0.22:
                add_w(f"Shin_{side}", vi, 1.0)
            else:
                t = smoothstep(0.22, 0.16, z) * 0.40
                add_w(f"Shin_{side}", vi, 1.0 - t)
                add_w(f"Foot_{side}", vi, t)

        elif role in ("knee_l", "knee_r"):
            side = "L" if role == "knee_l" else "R"
            add_w(f"Thigh_{side}", vi, 0.50)
            add_w(f"Shin_{side}", vi, 0.50)

        elif role in ("foot_l", "foot_r"):
            side = "L" if role == "foot_l" else "R"
            # Heel/arch -> Foot, front toe cap (y < -0.12) -> Toe
            t = smoothstep(-0.08, -0.22, y)
            add_w(f"Foot_{side}", vi, 1.0 - t)
            add_w(f"Toe_{side}", vi, t)

        elif role == "cape":
            # Smooth 3-bone cloth chain from Chest -> Cape_01 -> Cape_02 -> Cape_03
            t = (zmax - z) / max(1e-5, zmax - zmin)  # 0 top -> 1 bottom
            if t < 0.25:
                u = smoothstep(0.0, 0.25, t)
                add_w("Chest", vi, (1.0 - u) * 0.6)
                add_w("Cape_01", vi, 0.4 + 0.6 * u)
            elif t < 0.60:
                u = smoothstep(0.25, 0.60, t)
                add_w("Cape_01", vi, 1.0 - u)
                add_w("Cape_02", vi, u)
            else:
                u = smoothstep(0.60, 0.95, t)
                add_w("Cape_02", vi, 1.0 - u)
                add_w("Cape_03", vi, u)

        elif role == "tail_seg":
            t = (x - xmin) / max(1e-5, xmax - xmin)  # 0 root -> 1 tip
            if t < 0.35:
                u = smoothstep(0.0, 0.35, t)
                add_w("Pelvis", vi, (1.0 - u) * 0.35)
                add_w("Tail_01", vi, 0.65 + 0.35 * u)
            elif t < 0.70:
                u = smoothstep(0.35, 0.70, t)
                add_w("Tail_01", vi, 1.0 - u)
                add_w("Tail_02", vi, u)
            else:
                u = smoothstep(0.70, 1.0, t)
                add_w("Tail_02", vi, 1.0 - u)
                add_w("Tail_03", vi, u)

        elif role == "tail_tip":
            add_w("Tail_03", vi, 1.0)

        elif role == "gourd":
            add_w("Gourd", vi, 1.0)

        elif role == "weapon":
            add_w("Weapon", vi, 1.0)

        else:
            add_w("Chest", vi, 1.0)


def create_facial_blend_shapes(merged_obj, facial_v_ranges):
    """
    Phase 1.4: Create 9 clean facial morph targets (Shape Keys) operating strictly on
    existing dedicated eye/pupil/brow/mouth vertices (zero fabricated geometry).
    """
    me = merged_obj.data
    merged_obj.shape_key_add(name="Basis", from_mix=False)

    def get_indices(roles):
        idxs = []
        for r in roles:
            for a, b in facial_v_ranges.get(r, []):
                idxs.extend(range(a, b))
        return idxs

    def centroid(idxs):
        if not idxs:
            return Vector((0, 0, 0))
        acc = Vector((0, 0, 0))
        for idx in idxs:
            acc += me.vertices[idx].co
        return acc / float(len(idxs))

    eye_l = get_indices(["eye_l", "pupil_l"])
    eye_r = get_indices(["eye_r", "pupil_r"])
    pupils = get_indices(["pupil_l", "pupil_r"])
    brow_l = get_indices(["brow_l"])
    brow_r = get_indices(["brow_r"])
    mouth = get_indices(["mouth"])

    c_el = centroid(eye_l)
    c_er = centroid(eye_r)
    c_bl = centroid(brow_l)
    c_br = centroid(brow_r)
    c_mo = centroid(mouth)

    def make_key(name):
        sk = merged_obj.shape_key_add(name=name, from_mix=False)
        sk.value = 0.0
        return sk

    # 1. blink
    sk = make_key("blink")
    for idx in eye_l:
        sk.data[idx].co.z = c_el.z + (me.vertices[idx].co.z - c_el.z) * 0.10
    for idx in eye_r:
        sk.data[idx].co.z = c_er.z + (me.vertices[idx].co.z - c_er.z) * 0.10
    for idx in brow_l + brow_r:
        sk.data[idx].co.z -= 0.015

    # 2–5. eye_look_left / right / up / down
    for name, dx, dz in [
        ("eye_look_left",  +0.020,  0.000),
        ("eye_look_right", -0.020,  0.000),
        ("eye_look_up",     0.000, +0.016),
        ("eye_look_down",   0.000, -0.016),
    ]:
        sk = make_key(name)
        for idx in pupils:
            sk.data[idx].co.x += dx
            sk.data[idx].co.z += dz

    # 6. mouth_open
    sk = make_key("mouth_open")
    for idx in mouth:
        p = me.vertices[idx].co
        sk.data[idx].co.z = c_mo.z - 0.012 + (p.z - c_mo.z) * 3.4
        sk.data[idx].co.x = c_mo.x + (p.x - c_mo.x) * 1.15

    # 7. expr_angry (furrowed inward brows + intense open battle shout mouth)
    sk = make_key("expr_angry")
    for idx in brow_l:
        p = me.vertices[idx].co - c_bl
        # Tilt inner side (closer to X=0) downward
        ang = math.radians(22.0)
        sk.data[idx].co.x = c_bl.x + p.x * math.cos(ang) - p.z * math.sin(ang)
        sk.data[idx].co.z = c_bl.z + p.x * math.sin(ang) + p.z * math.cos(ang) - 0.022
    for idx in brow_r:
        p = me.vertices[idx].co - c_br
        ang = math.radians(-22.0)
        sk.data[idx].co.x = c_br.x + p.x * math.cos(ang) - p.z * math.sin(ang)
        sk.data[idx].co.z = c_br.z + p.x * math.sin(ang) + p.z * math.cos(ang) - 0.022
    for idx in mouth:
        p = me.vertices[idx].co
        sk.data[idx].co.z = c_mo.z - 0.006 + (p.z - c_mo.z) * 2.1
        sk.data[idx].co.x = c_mo.x + (p.x - c_mo.x) * 1.25

    # 8. expr_surprised (raised brows + widened eyes + open O mouth)
    sk = make_key("expr_surprised")
    for idx in brow_l + brow_r:
        sk.data[idx].co.z += 0.032
    for idx in eye_l:
        sk.data[idx].co.z = c_el.z + (me.vertices[idx].co.z - c_el.z) * 1.18
    for idx in eye_r:
        sk.data[idx].co.z = c_er.z + (me.vertices[idx].co.z - c_er.z) * 1.18
    for idx in mouth:
        p = me.vertices[idx].co
        sk.data[idx].co.z = c_mo.z - 0.015 + (p.z - c_mo.z) * 3.8
        sk.data[idx].co.x = c_mo.x + (p.x - c_mo.x) * 0.78

    # 9. expr_determined (focused lowered brows + slight brow slant + firm mouth)
    sk = make_key("expr_determined")
    for idx in brow_l:
        p = me.vertices[idx].co - c_bl
        ang = math.radians(12.0)
        sk.data[idx].co.x = c_bl.x + p.x * math.cos(ang) - p.z * math.sin(ang)
        sk.data[idx].co.z = c_bl.z + p.x * math.sin(ang) + p.z * math.cos(ang) - 0.014
    for idx in brow_r:
        p = me.vertices[idx].co - c_br
        ang = math.radians(-12.0)
        sk.data[idx].co.x = c_br.x + p.x * math.cos(ang) - p.z * math.sin(ang)
        sk.data[idx].co.z = c_br.z + p.x * math.sin(ang) + p.z * math.cos(ang) - 0.014


# ==============================================================================
# PHASE 2: PROCEDURAL ORIGINAL KEYFRAME ANIMATION ENGINE
# ==============================================================================
FPS = 30


TRUNK_YAW_BONES = {"Root", "Pelvis", "Spine", "Chest", "Neck", "Head", "Cape_01", "Cape_02", "Cape_03", "Hair_Back_01", "Hair_Back_02"}

def set_pose_bone(arm_obj, bname, rot_deg=(0, 0, 0), loc=(0, 0, 0), frame=0):
    pb = arm_obj.pose.bones.get(bname)
    if pb is None:
        return
    pb.rotation_mode = 'XYZ'
    rx, ry, rz = rot_deg
    if bname in TRUNK_YAW_BONES:
        # Authoring tuple is (pitch_X, lateral_roll, twist_yaw); Blender bone local Y is along bone axis (yaw), local Z is roll
        pb.rotation_euler = Euler((math.radians(rx), math.radians(rz), math.radians(ry)), 'XYZ')
    else:
        pb.rotation_euler = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), 'XYZ')
    pb.keyframe_insert(data_path="rotation_euler", frame=frame)
    if loc != (0, 0, 0) or bname in ("Pelvis", "Root"):
        pb.location = Vector(loc)
        pb.keyframe_insert(data_path="location", frame=frame)


def set_shape_key(mesh_obj, sk_name, val, frame):
    if mesh_obj.data.shape_keys and sk_name in mesh_obj.data.shape_keys.key_blocks:
        kb = mesh_obj.data.shape_keys.key_blocks[sk_name]
        kb.value = float(val)
        kb.keyframe_insert(data_path="value", frame=frame)


def reset_pose(arm_obj, mesh_obj):
    for pb in arm_obj.pose.bones:
        pb.rotation_mode = 'XYZ'
        pb.rotation_euler = Euler((0.0, 0.0, 0.0), 'XYZ')
        pb.location = Vector((0.0, 0.0, 0.0))
        pb.scale = Vector((1.0, 1.0, 1.0))
    if mesh_obj.data.shape_keys:
        for kb in mesh_obj.data.shape_keys.key_blocks:
            if kb.name != "Basis":
                kb.value = 0.0


def push_action_to_nla(arm_obj, mesh_obj, action_name, end_frame):
    """Push current pose action (and optional shape-key action) onto named NLA strips for glTF export."""
    if arm_obj.animation_data and arm_obj.animation_data.action:
        act = arm_obj.animation_data.action
        act.name = action_name
        act.use_fake_user = True
        for fc in act.fcurves:
            for kp in fc.keyframe_points:
                kp.interpolation = 'BEZIER'
                kp.handle_left_type = 'AUTO_CLAMPED'
                kp.handle_right_type = 'AUTO_CLAMPED'
        track = arm_obj.animation_data.nla_tracks.new()
        track.name = action_name
        strip = track.strips.new(action_name, 0, act)
        strip.action_frame_start = 0
        strip.action_frame_end = end_frame
        arm_obj.animation_data.action = None

    if mesh_obj.data.shape_keys and mesh_obj.data.shape_keys.animation_data and mesh_obj.data.shape_keys.animation_data.action:
        sk_ad = mesh_obj.data.shape_keys.animation_data
        sk_act = sk_ad.action
        sk_act.name = f"{action_name}_sk"
        sk_act.use_fake_user = True
        track = sk_ad.nla_tracks.new()
        track.name = action_name  # Matching NLA track name merges shape-key animation into same glTF clip!
        strip = track.strips.new(action_name, 0, sk_act)
        strip.action_frame_start = 0
        strip.action_frame_end = end_frame
        sk_ad.action = None


def apply_frame_pose(arm_obj, mesh_obj, pose_dict, frame, shape_dict=None):
    """Key all bones in the pose dictionary (resetting unmentioned bones cleanly for keyframe consistency)."""
    for pb in arm_obj.pose.bones:
        bname = pb.name
        val = pose_dict.get(bname)
        if val is None:
            set_pose_bone(arm_obj, bname, (0, 0, 0), (0, 0, 0), frame)
        elif isinstance(val, dict):
            set_pose_bone(arm_obj, bname, val.get("rot", (0, 0, 0)), val.get("loc", (0, 0, 0)), frame)
        else:
            set_pose_bone(arm_obj, bname, val, (0, 0, 0), frame)
    if mesh_obj.data.shape_keys:
        sd = shape_dict or {}
        for kb in mesh_obj.data.shape_keys.key_blocks:
            if kb.name != "Basis":
                set_shape_key(mesh_obj, kb.name, sd.get(kb.name, 0.0), frame)


def build_all_animations(arm_obj, mesh_obj, char_name, profile):
    """
    Phase 2: Generate all 16 required core animations + 1 character-specific signature animation
    (17 total per character), with secondary cape/tail/hair/weapon motion and facial expressions.
    """
    style = profile["style"]
    sig_name = profile["sig"]
    has_weapon = "Weapon" in arm_obj.pose.bones
    arm_obj.animation_data_create()
    if mesh_obj.data.shape_keys:
        mesh_obj.data.shape_keys.animation_data_create()

    def build_clip(name, frame_specs):
        reset_pose(arm_obj, mesh_obj)
        arm_obj.animation_data.action = bpy.data.actions.new(name=name)
        if mesh_obj.data.shape_keys:
            mesh_obj.data.shape_keys.animation_data.action = bpy.data.actions.new(name=f"{name}_sk")
        end_f = 0
        for f, pdict, sdict in frame_specs:
            apply_frame_pose(arm_obj, mesh_obj, pdict, f, sdict)
            end_f = max(end_f, f)
        push_action_to_nla(arm_obj, mesh_obj, name, end_f)

    def base_stance(br=0.0):
        """Ready anime stance (subtle knee flexion, relaxed arms, weapon ready)."""
        d = {
            "Pelvis": {"loc": (0.0, 0.0, -0.02 + br * 0.015), "rot": (2.0, 0.0, 0.0)},
            "Spine":  (2.0 + br * 2.0, 0.0, 0.0),
            "Chest":  (2.0 + br * 2.5, 0.0, 0.0),
            "Head":   (-3.0 - br * 1.5, 0.0, 0.0),
            "UpperArm_L": (6.0, 0.0, 8.0 + br * 2.0),
            "LowerArm_L": (-18.0 - br * 3.0, 0.0, 0.0),
            "UpperArm_R": (6.0, 0.0, -8.0 - br * 2.0),
            "LowerArm_R": (-18.0 - br * 3.0, 0.0, 0.0),
            "Thigh_L": (-6.0, 0.0, 2.0),
            "Shin_L":  (10.0, 0.0, 0.0),
            "Foot_L":  (-4.0, 0.0, 0.0),
            "Thigh_R": (-6.0, 0.0, -2.0),
            "Shin_R":  (10.0, 0.0, 0.0),
            "Foot_R":  (-4.0, 0.0, 0.0),
            "Cape_01": (6.0 + br * 4.0, 0.0, 0.0),
            "Cape_02": (8.0 + br * 6.0, 0.0, 0.0),
            "Cape_03": (10.0 + br * 8.0, 0.0, 0.0),
            "Tail_01": (4.0, 0.0, br * 14.0),
            "Tail_02": (6.0, 0.0, br * 18.0),
            "Tail_03": (8.0, 0.0, br * 22.0),
            "Hair_Back_01": (3.0 + br * 2.0, 0.0, 0.0),
            "Hair_Back_02": (4.0 + br * 3.0, 0.0, 0.0),
            "Hair_L": (0.0, 0.0, 3.0 + br * 2.0),
            "Hair_R": (0.0, 0.0, -3.0 - br * 2.0),
            "Gourd":  (0.0, br * 2.0, 0.0),
        }
        if has_weapon:
            d["LowerArm_L"] = (-24.0 - br * 3.0, 0.0, 0.0)
            d["Weapon"] = (-12.0, 0.0, 0.0)
        return d

    # 1. idle (60 frames = 2.0s looping, breathing + subtle sway + natural blink)
    idle_frames = []
    for f in (0, 15, 28, 31, 34, 45, 60):
        ph = math.sin(2.0 * math.pi * f / 60.0)
        p = base_stance(ph)
        p["Chest"] = (2.0 + ph * 2.5, math.sin(2.0 * math.pi * f / 60.0) * 3.0, 0.0)
        sk = {"blink": 1.0 if f == 31 else 0.0}
        idle_frames.append((f, p, sk))
    build_clip("idle", idle_frames)

    # 2. walk (30 frames = 1.0s looping, grounded stride with counter-swing & toe push-off)
    walk_frames = []
    for f in (0, 7, 15, 22, 30):
        ang = 2.0 * math.pi * f / 30.0
        s = math.sin(ang)
        c = math.cos(ang)
        # Contact pelvis drop when legs are spread (abs(s) large)
        bob = -0.05 * abs(s) + 0.02 * (1.0 - abs(s))
        tl = -28.0 * s
        tr =  28.0 * s
        sl = max(0.0, 34.0 * (-c) + 12.0) if s < 0 else max(4.0, 16.0 * abs(s))
        sr = max(0.0, 34.0 * (c)  + 12.0) if s > 0 else max(4.0, 16.0 * abs(s))
        p = {
            "Pelvis": {"loc": (0.0, 0.0, bob), "rot": (4.0, 0.0, s * 6.0)},
            "Spine":  (4.0, 0.0, -s * 4.0),
            "Chest":  (4.0, 0.0, -s * 6.0),
            "Head":   (-5.0, 0.0, s * 4.0),
            "Thigh_L": (tl, 0.0, 0.0),
            "Shin_L":  (sl, 0.0, 0.0),
            "Foot_L":  (-tl * 0.45 - sl * 0.35, 0.0, 0.0),
            "Toe_L":   (max(0.0, 22.0 * s), 0.0, 0.0),
            "Thigh_R": (tr, 0.0, 0.0),
            "Shin_R":  (sr, 0.0, 0.0),
            "Foot_R":  (-tr * 0.45 - sr * 0.35, 0.0, 0.0),
            "Toe_R":   (max(0.0, -22.0 * s), 0.0, 0.0),
            "UpperArm_L": (24.0 * s, 0.0, 6.0),
            "LowerArm_L": (-20.0 - max(0.0, -s) * 16.0, 0.0, 0.0),
            "UpperArm_R": (-24.0 * s, 0.0, -6.0),
            "LowerArm_R": (-20.0 - max(0.0, s) * 16.0, 0.0, 0.0),
            "Cape_01": (12.0 + abs(s) * 6.0, 0.0, -s * 5.0),
            "Cape_02": (16.0 + abs(s) * 8.0, 0.0, -s * 8.0),
            "Cape_03": (18.0 + abs(s) * 10.0, 0.0, -s * 10.0),
            "Tail_01": (6.0, 0.0, s * 16.0),
            "Tail_02": (8.0, 0.0, -c * 18.0),
            "Tail_03": (10.0, 0.0, -s * 20.0),
            "Hair_Back_01": (8.0, 0.0, -s * 4.0),
            "Hair_Back_02": (10.0, 0.0, -s * 6.0),
            "Weapon": (-16.0, 0.0, 0.0) if has_weapon else (0.0, 0.0, 0.0),
        }
        walk_frames.append((f, p, {}))
    build_clip("walk", walk_frames)

    # 3. run (20 frames = 0.67s looping, dynamic anime sprint with forward lean & trailing cape/hair)
    run_frames = []
    for f in (0, 5, 10, 15, 20):
        ang = 2.0 * math.pi * f / 20.0
        s = math.sin(ang)
        c = math.cos(ang)
        bob = -0.08 * abs(s) + 0.04 * (1.0 - abs(s))
        tl = -48.0 * s
        tr =  48.0 * s
        sl = 58.0 * max(0.15, 0.5 - 0.5 * c)
        sr = 58.0 * max(0.15, 0.5 + 0.5 * c)
        p = {
            "Pelvis": {"loc": (0.0, 0.0, bob), "rot": (14.0, 0.0, s * 10.0)},
            "Spine":  (10.0, 0.0, -s * 8.0),
            "Chest":  (8.0, 0.0, -s * 10.0),
            "Head":   (-18.0, 0.0, s * 6.0),
            "Thigh_L": (tl, 0.0, 0.0),
            "Shin_L":  (sl, 0.0, 0.0),
            "Foot_L":  (-tl * 0.35 - sl * 0.30, 0.0, 0.0),
            "Toe_L":   (max(0.0, 32.0 * s), 0.0, 0.0),
            "Thigh_R": (tr, 0.0, 0.0),
            "Shin_R":  (sr, 0.0, 0.0),
            "Foot_R":  (-tr * 0.35 - sr * 0.30, 0.0, 0.0),
            "Toe_R":   (max(0.0, -32.0 * s), 0.0, 0.0),
            "UpperArm_L": (46.0 * s + 10.0, 0.0, 10.0),
            "LowerArm_L": (-64.0, 0.0, 0.0),
            "UpperArm_R": (-46.0 * s + 10.0, 0.0, -10.0),
            "LowerArm_R": (-64.0, 0.0, 0.0),
            "Cape_01": (30.0 + abs(s) * 10.0, 0.0, -s * 8.0),
            "Cape_02": (26.0 + abs(s) * 12.0, 0.0, -s * 12.0),
            "Cape_03": (22.0 + abs(s) * 14.0, 0.0, -s * 14.0),
            "Tail_01": (16.0, 0.0, s * 22.0),
            "Tail_02": (14.0, 0.0, -c * 24.0),
            "Tail_03": (12.0, 0.0, -s * 26.0),
            "Hair_Back_01": (20.0, 0.0, -s * 6.0),
            "Hair_Back_02": (22.0, 0.0, -s * 10.0),
            "Weapon": (-30.0, 0.0, 0.0) if has_weapon else (0.0, 0.0, 0.0),
        }
        run_frames.append((f, p, {"expr_determined": 0.6}))
    build_clip("run", run_frames)

    # 4 & 5. turn_left / turn_right (16 frames each)
    for tname, sgn in (("turn_left", 1.0), ("turn_right", -1.0)):
        frames = [
            (0, base_stance(0.0), {}),
            (5, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, 0.0, -0.06), "rot": (4.0, 0.0, sgn * 18.0)},
                "Chest":  (4.0, 0.0, sgn * 22.0),
                "Head":   (-2.0, 0.0, sgn * 18.0),
                "Thigh_L": (-18.0 if sgn > 0 else -4.0, 0.0, sgn * 8.0),
                "Shin_L":  (28.0 if sgn > 0 else 10.0, 0.0, 0.0),
                "Thigh_R": (-4.0 if sgn > 0 else -18.0, 0.0, sgn * 8.0),
                "Shin_R":  (10.0 if sgn > 0 else 28.0, 0.0, 0.0),
                "Cape_01": (10.0, 0.0, -sgn * 18.0),
                "Cape_02": (12.0, 0.0, -sgn * 24.0),
                "Tail_01": (6.0, 0.0, -sgn * 20.0),
            }, {"eye_look_left" if sgn > 0 else "eye_look_right": 0.8}),
            (11, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, 0.0, -0.02), "rot": (2.0, 0.0, sgn * 10.0)},
                "Chest":  (2.0, 0.0, sgn * 8.0),
                "Cape_01": (8.0, 0.0, -sgn * 8.0),
            }, {}),
            (16, base_stance(0.0), {}),
        ]
        build_clip(tname, frames)

    # 6. jump (20 frames: crouch anticipation -> explosive launch -> tucked mid-air)
    jump_frames = [
        (0, base_stance(0.0), {}),
        (5, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.0, -0.22), "rot": (18.0, 0.0, 0.0)},
            "Spine": (12.0, 0.0, 0.0), "Chest": (10.0, 0.0, 0.0), "Head": (-18.0, 0.0, 0.0),
            "Thigh_L": (-46.0, 0.0, 4.0), "Shin_L": (68.0, 0.0, 0.0), "Foot_L": (-22.0, 0.0, 0.0),
            "Thigh_R": (-46.0, 0.0, -4.0), "Shin_R": (68.0, 0.0, 0.0), "Foot_R": (-22.0, 0.0, 0.0),
            "UpperArm_L": (34.0, 0.0, 14.0), "LowerArm_L": (-48.0, 0.0, 0.0),
            "UpperArm_R": (34.0, 0.0, -14.0), "LowerArm_R": (-48.0, 0.0, 0.0),
            "Cape_01": (16.0, 0.0, 0.0),
        }, {"expr_determined": 0.8}),
        (11, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.0, 0.24), "rot": (-8.0, 0.0, 0.0)},
            "Spine": (-4.0, 0.0, 0.0), "Chest": (-4.0, 0.0, 0.0),
            "Thigh_L": (-36.0, 0.0, 4.0), "Shin_L": (56.0, 0.0, 0.0), "Foot_L": (24.0, 0.0, 0.0),
            "Thigh_R": (10.0, 0.0, -4.0), "Shin_R": (16.0, 0.0, 0.0), "Foot_R": (26.0, 0.0, 0.0),
            "UpperArm_L": (-54.0, 0.0, 26.0), "LowerArm_L": (-32.0, 0.0, 0.0),
            "UpperArm_R": (-54.0, 0.0, -26.0), "LowerArm_R": (-32.0, 0.0, 0.0),
            "Cape_01": (-10.0, 0.0, 0.0), "Cape_02": (-14.0, 0.0, 0.0),
            "Tail_01": (-12.0, 0.0, 0.0),
        }, {"expr_determined": 0.6}),
        (20, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.0, 0.16), "rot": (4.0, 0.0, 0.0)},
            "Thigh_L": (-28.0, 0.0, 4.0), "Shin_L": (46.0, 0.0, 0.0), "Foot_L": (18.0, 0.0, 0.0),
            "Thigh_R": (-14.0, 0.0, -4.0), "Shin_R": (32.0, 0.0, 0.0), "Foot_R": (18.0, 0.0, 0.0),
            "UpperArm_L": (-26.0, 0.0, 32.0), "LowerArm_L": (-28.0, 0.0, 0.0),
            "UpperArm_R": (-26.0, 0.0, -32.0), "LowerArm_R": (-28.0, 0.0, 0.0),
            "Cape_01": (26.0, 0.0, 0.0), "Cape_02": (30.0, 0.0, 0.0),
        }, {}),
    ]
    build_clip("jump", jump_frames)

    # 7. land (16 frames: impact crouch -> rebound -> stance)
    land_frames = [
        (0, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.0, 0.08), "rot": (8.0, 0.0, 0.0)},
            "Thigh_L": (-18.0, 0.0, 4.0), "Shin_L": (26.0, 0.0, 0.0),
            "Thigh_R": (-18.0, 0.0, -4.0), "Shin_R": (26.0, 0.0, 0.0),
        }, {}),
        (5, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.0, -0.24), "rot": (20.0, 0.0, 0.0)},
            "Spine": (14.0, 0.0, 0.0), "Chest": (10.0, 0.0, 0.0), "Head": (-18.0, 0.0, 0.0),
            "Thigh_L": (-50.0, 0.0, 6.0), "Shin_L": (72.0, 0.0, 0.0), "Foot_L": (-22.0, 0.0, 0.0),
            "Thigh_R": (-50.0, 0.0, -6.0), "Shin_R": (72.0, 0.0, 0.0), "Foot_R": (-22.0, 0.0, 0.0),
            "UpperArm_L": (18.0, 0.0, 34.0), "LowerArm_L": (-44.0, 0.0, 0.0),
            "UpperArm_R": (18.0, 0.0, -34.0), "LowerArm_R": (-44.0, 0.0, 0.0),
            "Cape_01": (32.0, 0.0, 0.0), "Cape_02": (24.0, 0.0, 0.0),
        }, {"expr_determined": 0.5}),
        (16, base_stance(0.0), {}),
    ]
    build_clip("land", land_frames)

    # 8. attack_basic (24 frames: archetype-tailored crisp strike)
    if style == "kick":
        atk_basic = [
            (0, base_stance(0.0), {}),
            (6, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, 0.0, -0.06), "rot": (-10.0, 0.0, -32.0)},
                "Chest": (-8.0, 0.0, -24.0),
                "Thigh_R": (-48.0, 0.0, -14.0), "Shin_R": (72.0, 0.0, 0.0),
                "UpperArm_L": (24.0, 0.0, 20.0), "LowerArm_L": (-60.0, 0.0, 0.0),
                "UpperArm_R": (24.0, 0.0, -20.0), "LowerArm_R": (-60.0, 0.0, 0.0),
            }, {"expr_determined": 1.0}),
            (12, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, -0.10, 0.02), "rot": (-22.0, -18.0, 46.0)},
                "Spine": (-12.0, -10.0, 14.0), "Chest": (-8.0, 0.0, -18.0),
                "Head": (12.0, 0.0, -24.0),
                "Thigh_R": (-98.0, 0.0, -22.0), "Shin_R": (8.0, 0.0, 0.0), "Foot_R": (26.0, 0.0, 0.0),
                "Thigh_L": (14.0, 0.0, 6.0), "Shin_L": (10.0, 0.0, 0.0),
                "UpperArm_L": (26.0, 0.0, 26.0), "LowerArm_L": (-56.0, 0.0, 0.0),
                "UpperArm_R": (26.0, 0.0, -26.0), "LowerArm_R": (-56.0, 0.0, 0.0),
                "Cape_01": (36.0, 0.0, -28.0), "Cape_02": (34.0, 0.0, -34.0),
            }, {"expr_angry": 0.9, "mouth_open": 0.7}),
            (18, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, -0.04, -0.04), "rot": (4.0, 0.0, 18.0)},
                "Thigh_R": (-28.0, 0.0, -8.0), "Shin_R": (36.0, 0.0, 0.0),
            }, {"expr_determined": 0.6}),
            (24, base_stance(0.0), {}),
        ]
    elif style in ("sword", "heavy_wp"):
        atk_basic = [
            (0, base_stance(0.0), {}),
            (7, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, 0.05, -0.08), "rot": (6.0, 0.0, 36.0)},
                "Spine": (6.0, 0.0, 18.0), "Chest": (8.0, 0.0, 22.0), "Head": (-8.0, 0.0, -38.0),
                "UpperArm_L": (-118.0, 0.0, 34.0), "LowerArm_L": (-36.0, 0.0, 0.0), "Weapon": (-35.0, 0.0, 0.0),
                "UpperArm_R": (20.0, 0.0, -26.0), "LowerArm_R": (-42.0, 0.0, 0.0),
                "Thigh_L": (-26.0, 0.0, 6.0), "Shin_L": (34.0, 0.0, 0.0),
                "Cape_01": (18.0, 0.0, -18.0),
            }, {"expr_determined": 1.0}),
            (13, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, -0.14, -0.06), "rot": (16.0, 0.0, -44.0)},
                "Spine": (12.0, 0.0, -20.0), "Chest": (10.0, 0.0, -24.0), "Head": (-14.0, 0.0, 42.0),
                "UpperArm_L": (-32.0, 0.0, -52.0), "LowerArm_L": (-14.0, 0.0, 0.0), "Weapon": (48.0, 0.0, -24.0),
                "UpperArm_R": (38.0, 0.0, -28.0), "LowerArm_R": (-38.0, 0.0, 0.0),
                "Thigh_L": (-34.0, 0.0, 6.0), "Shin_L": (42.0, 0.0, 0.0),
                "Thigh_R": (20.0, 0.0, -6.0), "Shin_R": (16.0, 0.0, 0.0),
                "Cape_01": (32.0, 0.0, 28.0), "Cape_02": (30.0, 0.0, 34.0),
            }, {"expr_angry": 0.9, "mouth_open": 0.7}),
            (24, base_stance(0.0), {}),
        ]
    else:
        atk_basic = [
            (0, base_stance(0.0), {}),
            (6, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, 0.04, -0.06), "rot": (8.0, 0.0, -34.0)},
                "Spine": (6.0, 0.0, -14.0), "Chest": (6.0, 0.0, -18.0), "Head": (-8.0, 0.0, 34.0),
                "UpperArm_R": (26.0, 0.0, -26.0), "LowerArm_R": (-82.0, 0.0, 0.0),
                "UpperArm_L": (-38.0, 0.0, 18.0), "LowerArm_L": (-54.0, 0.0, 0.0),
            }, {"expr_determined": 1.0}),
            (12, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, -0.14, -0.05), "rot": (14.0, 0.0, 38.0)},
                "Spine": (10.0, 0.0, 18.0), "Chest": (10.0, 0.0, 22.0), "Head": (-14.0, 0.0, -36.0),
                "UpperArm_R": (-88.0, 0.0, -6.0), "LowerArm_R": (-8.0, 0.0, 0.0), "Finger_R": (-68.0, 0.0, 0.0),
                "UpperArm_L": (32.0, 0.0, 22.0), "LowerArm_L": (-64.0, 0.0, 0.0),
                "Thigh_L": (-34.0, 0.0, 4.0), "Shin_L": (42.0, 0.0, 0.0),
                "Thigh_R": (22.0, 0.0, -4.0), "Shin_R": (16.0, 0.0, 0.0),
                "Cape_01": (30.0, 0.0, -24.0), "Tail_01": (12.0, 0.0, 34.0),
            }, {"expr_angry": 0.9, "mouth_open": 0.6}),
            (24, base_stance(0.0), {}),
        ]
    build_clip("attack_basic", atk_basic)

    # 9. attack_heavy (32 frames: dramatic wind-up -> full body heavy strike -> follow-through)
    atk_heavy = [
        (0, base_stance(0.0), {}),
        (10, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.12, -0.18), "rot": (-10.0, 0.0, 42.0 if has_weapon else -44.0)},
            "Spine": (-12.0, 0.0, 16.0 if has_weapon else -18.0),
            "Chest": (-12.0, 0.0, 20.0 if has_weapon else -22.0),
            "Head": (12.0, 0.0, -36.0 if has_weapon else 38.0),
            "UpperArm_L": (-135.0, 0.0, 26.0), "LowerArm_L": (-34.0, 0.0, 0.0),
            "UpperArm_R": (-130.0 if not has_weapon else -105.0, 0.0, -26.0), "LowerArm_R": (-38.0, 0.0, 0.0),
            "Thigh_L": (-38.0, 0.0, 8.0), "Shin_L": (56.0, 0.0, 0.0),
            "Thigh_R": (-38.0, 0.0, -8.0), "Shin_R": (56.0, 0.0, 0.0),
            "Cape_01": (20.0, 0.0, 0.0), "Tail_01": (14.0, 0.0, -38.0),
            "Weapon": (-40.0, 0.0, 0.0) if has_weapon else (0.0, 0.0, 0.0),
        }, {"expr_angry": 0.8, "mouth_open": 0.4}),
        (17, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, -0.18, -0.10), "rot": (12.0, 0.0, -28.0 if has_weapon else 28.0)},
            "Spine": (8.0, 0.0, -12.0 if has_weapon else 12.0),
            "Chest": (8.0, 0.0, -14.0 if has_weapon else 14.0),
            "Head": (-22.0, 0.0, 40.0 if has_weapon else -40.0),
            "UpperArm_L": (-48.0, 0.0, -42.0 if has_weapon else 24.0), "LowerArm_L": (-14.0, 0.0, 0.0),
            "UpperArm_R": (-94.0 if not has_weapon else 34.0, 0.0, -12.0), "LowerArm_R": (-10.0, 0.0, 0.0),
            "Finger_L": (-75.0, 0.0, 0.0), "Finger_R": (-75.0, 0.0, 0.0),
            "Thigh_L": (-48.0, 0.0, 8.0), "Shin_L": (58.0, 0.0, 0.0),
            "Thigh_R": (26.0, 0.0, -8.0), "Shin_R": (24.0, 0.0, 0.0),
            "Cape_01": (44.0, 0.0, 30.0), "Cape_02": (38.0, 0.0, 36.0), "Cape_03": (34.0, 0.0, 38.0),
            "Tail_01": (18.0, 0.0, 44.0), "Tail_02": (16.0, 0.0, 48.0),
            "Weapon": (54.0, 0.0, -20.0) if has_weapon else (0.0, 0.0, 0.0),
        }, {"expr_angry": 1.0, "mouth_open": 1.0}),
        (24, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, -0.10, -0.08), "rot": (12.0, 0.0, -18.0 if has_weapon else 18.0)},
            "Cape_01": (22.0, 0.0, 12.0),
        }, {"expr_angry": 0.5}),
        (32, base_stance(0.0), {}),
    ]
    build_clip("attack_heavy", atk_heavy)

    # 10. hit_react (18 frames: crisp flinch recoil -> recovery)
    hit_frames = [
        (0, base_stance(0.0), {}),
        (5, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.16, -0.06), "rot": (-18.0, 0.0, -16.0)},
            "Spine": (-16.0, 0.0, -10.0), "Chest": (-18.0, 0.0, -10.0),
            "Head": (-26.0, 10.0, 18.0),
            "UpperArm_L": (-30.0, 0.0, 48.0), "LowerArm_L": (-36.0, 0.0, 0.0),
            "UpperArm_R": (-30.0, 0.0, -48.0), "LowerArm_R": (-36.0, 0.0, 0.0),
            "Thigh_L": (-16.0, 0.0, 6.0), "Shin_L": (24.0, 0.0, 0.0),
            "Cape_01": (-16.0, 0.0, 0.0), "Tail_01": (-16.0, 0.0, -24.0),
        }, {"expr_surprised": 1.0, "mouth_open": 0.8}),
        (11, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.08, -0.04), "rot": (-6.0, 0.0, -6.0)},
            "Head": (-10.0, 0.0, 6.0),
        }, {"expr_surprised": 0.4}),
        (18, base_stance(0.0), {}),
    ]
    build_clip("hit_react", hit_frames)

    # 11. guard (30 frames looping: locked defensive cross-arm/weapon stance)
    guard_frames = []
    for f in (0, 15, 30):
        b = 1.0 if f == 15 else 0.0
        p = {
            **base_stance(b * 0.4),
            "Pelvis": {"loc": (0.0, 0.06, -0.14 + b * 0.015), "rot": (12.0, 0.0, -16.0)},
            "Spine": (8.0, 0.0, 8.0), "Chest": (8.0, 0.0, 10.0), "Head": (-14.0, 0.0, 6.0),
            "UpperArm_L": (-76.0, 0.0, 14.0), "LowerArm_L": (-64.0, 0.0, -18.0),
            "UpperArm_R": (-76.0, 0.0, -14.0), "LowerArm_R": (-64.0, 0.0, 18.0),
            "Finger_L": (-70.0, 0.0, 0.0), "Finger_R": (-70.0, 0.0, 0.0),
            "Thigh_L": (-32.0, 0.0, 8.0), "Shin_L": (46.0, 0.0, 0.0), "Foot_L": (-14.0, 0.0, 0.0),
            "Thigh_R": (-24.0, 0.0, -10.0), "Shin_R": (38.0, 0.0, 0.0), "Foot_R": (-14.0, 0.0, 0.0),
            "Weapon": (28.0, 42.0, 20.0) if has_weapon else (0.0, 0.0, 0.0),
        }
        guard_frames.append((f, p, {"expr_determined": 1.0}))
    build_clip("guard", guard_frames)

    # 12. dodge (20 frames: rapid sidestep evade crouch + twist -> snap recovery)
    dodge_frames = [
        (0, base_stance(0.0), {}),
        (6, {
            **base_stance(0.0),
            "Pelvis": {"loc": (-0.28, 0.14, -0.20), "rot": (18.0, -18.0, -34.0)},
            "Spine": (12.0, -10.0, -12.0), "Chest": (10.0, -8.0, 14.0), "Head": (-16.0, 14.0, 28.0),
            "Thigh_L": (-46.0, 0.0, 18.0), "Shin_L": (64.0, 0.0, 0.0),
            "Thigh_R": (-34.0, 0.0, -18.0), "Shin_R": (50.0, 0.0, 0.0),
            "UpperArm_L": (-28.0, 0.0, 42.0), "LowerArm_L": (-56.0, 0.0, 0.0),
            "UpperArm_R": (26.0, 0.0, -42.0), "LowerArm_R": (-56.0, 0.0, 0.0),
            "Cape_01": (26.0, 0.0, 38.0), "Cape_02": (24.0, 0.0, 44.0),
            "Tail_01": (10.0, 0.0, 38.0),
        }, {"expr_determined": 1.0}),
        (13, {
            **base_stance(0.0),
            "Pelvis": {"loc": (-0.12, 0.06, -0.08), "rot": (8.0, -6.0, -14.0)},
        }, {"expr_determined": 0.6}),
        (20, base_stance(0.0), {}),
    ]
    build_clip("dodge", dodge_frames)

    # 13. knockdown (28 frames: airborne hit launch -> fall flat on back)
    kd_frames = [
        (0, base_stance(0.0), {}),
        (7, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.24, 0.12), "rot": (-38.0, 0.0, 0.0)},
            "Spine": (-16.0, 0.0, 0.0), "Chest": (-16.0, 0.0, 0.0), "Head": (-22.0, 0.0, 0.0),
            "Thigh_L": (-22.0, 0.0, 12.0), "Shin_L": (34.0, 0.0, 0.0),
            "Thigh_R": (-10.0, 0.0, -12.0), "Shin_R": (20.0, 0.0, 0.0),
            "UpperArm_L": (-64.0, 0.0, 56.0), "LowerArm_L": (-26.0, 0.0, 0.0),
            "UpperArm_R": (-64.0, 0.0, -56.0), "LowerArm_R": (-26.0, 0.0, 0.0),
        }, {"expr_surprised": 1.0, "mouth_open": 1.0}),
        (20, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.52, -0.78), "rot": (-88.0, 0.0, 0.0)},
            "Spine": (6.0, 0.0, 0.0), "Chest": (4.0, 0.0, 0.0), "Head": (12.0, 0.0, 14.0),
            "Thigh_L": (10.0, 0.0, 14.0), "Shin_L": (12.0, 0.0, 0.0),
            "Thigh_R": (6.0, 0.0, -14.0), "Shin_R": (10.0, 0.0, 0.0),
            "UpperArm_L": (-14.0, 0.0, 62.0), "LowerArm_L": (-20.0, 0.0, 0.0),
            "UpperArm_R": (-14.0, 0.0, -62.0), "LowerArm_R": (-20.0, 0.0, 0.0),
            "Cape_01": (-10.0, 0.0, 0.0),
        }, {"blink": 0.9, "mouth_open": 0.4}),
        (28, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.56, -0.82), "rot": (-90.0, 0.0, 0.0)},
            "Spine": (2.0, 0.0, 0.0), "Chest": (2.0, 0.0, 0.0), "Head": (8.0, 0.0, 18.0),
            "Thigh_L": (4.0, 0.0, 12.0), "Shin_L": (6.0, 0.0, 0.0),
            "Thigh_R": (4.0, 0.0, -12.0), "Shin_R": (6.0, 0.0, 0.0),
            "UpperArm_L": (-8.0, 0.0, 56.0), "UpperArm_R": (-8.0, 0.0, -56.0),
        }, {"blink": 1.0}),
    ]
    build_clip("knockdown", kd_frames)

    # 14. get_up (28 frames: push off ground -> crouch knee rise -> combat stance)
    getup_frames = [
        (0, kd_frames[-1][1], {"blink": 0.8}),
        (10, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.24, -0.52), "rot": (-28.0, 0.0, 0.0)},
            "Spine": (24.0, 0.0, 0.0), "Chest": (22.0, 0.0, 0.0), "Head": (-14.0, 0.0, 0.0),
            "Thigh_L": (-64.0, 0.0, 8.0), "Shin_L": (92.0, 0.0, 0.0),
            "Thigh_R": (-42.0, 0.0, -8.0), "Shin_R": (72.0, 0.0, 0.0),
            "UpperArm_L": (-24.0, 0.0, 32.0), "LowerArm_L": (-32.0, 0.0, 0.0),
            "UpperArm_R": (-24.0, 0.0, -32.0), "LowerArm_R": (-32.0, 0.0, 0.0),
        }, {"expr_determined": 0.6}),
        (20, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.06, -0.22), "rot": (16.0, 0.0, 0.0)},
            "Thigh_L": (-42.0, 0.0, 4.0), "Shin_L": (62.0, 0.0, 0.0),
            "Thigh_R": (-36.0, 0.0, -4.0), "Shin_R": (54.0, 0.0, 0.0),
        }, {"expr_determined": 0.9}),
        (28, base_stance(0.0), {}),
    ]
    build_clip("get_up", getup_frames)

    # 15. victory (40 frames: triumphant hero flourish + held victory pose)
    vic_frames = [
        (0, base_stance(0.0), {}),
        (12, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.0, -0.06), "rot": (-4.0, 0.0, -14.0)},
            "Spine": (-6.0, 0.0, 6.0), "Chest": (-10.0, 0.0, 12.0), "Head": (-10.0, 0.0, -8.0),
            "UpperArm_L": (-146.0, 0.0, 22.0), "LowerArm_L": (-16.0, 0.0, 0.0), "Finger_L": (-70.0, 0.0, 0.0),
            "UpperArm_R": (16.0, 0.0, -36.0), "LowerArm_R": (-62.0, 0.0, 0.0),
            "Cape_01": (24.0, 0.0, -16.0), "Cape_02": (26.0, 0.0, -22.0),
            "Tail_01": (12.0, 0.0, 26.0), "Tail_02": (16.0, 0.0, 32.0),
            "Weapon": (-24.0, 0.0, 0.0) if has_weapon else (0.0, 0.0, 0.0),
        }, {"expr_determined": 0.9, "mouth_open": 0.4}),
        (26, {
            **base_stance(0.5),
            "Pelvis": {"loc": (0.0, 0.0, 0.02), "rot": (-6.0, 0.0, -12.0)},
            "Spine": (-8.0, 0.0, 6.0), "Chest": (-10.0, 0.0, 10.0), "Head": (-8.0, 0.0, -6.0),
            "UpperArm_L": (-152.0, 0.0, 18.0), "LowerArm_L": (-12.0, 0.0, 0.0), "Finger_L": (-70.0, 0.0, 0.0),
            "UpperArm_R": (14.0, 0.0, -34.0), "LowerArm_R": (-58.0, 0.0, 0.0),
            "Cape_01": (18.0, 0.0, -10.0), "Cape_02": (20.0, 0.0, -14.0),
            "Tail_01": (10.0, 0.0, 20.0),
            "Weapon": (-18.0, 0.0, 0.0) if has_weapon else (0.0, 0.0, 0.0),
        }, {"expr_determined": 0.8}),
        (40, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.0, 0.00), "rot": (-6.0, 0.0, -12.0)},
            "Spine": (-6.0, 0.0, 6.0), "Chest": (-8.0, 0.0, 10.0), "Head": (-8.0, 0.0, -6.0),
            "UpperArm_L": (-148.0, 0.0, 20.0), "LowerArm_L": (-14.0, 0.0, 0.0), "Finger_L": (-70.0, 0.0, 0.0),
            "UpperArm_R": (14.0, 0.0, -34.0), "LowerArm_R": (-58.0, 0.0, 0.0),
            "Cape_01": (16.0, 0.0, -8.0),
            "Weapon": (-18.0, 0.0, 0.0) if has_weapon else (0.0, 0.0, 0.0),
        }, {"expr_determined": 0.8}),
    ]
    build_clip("victory", vic_frames)

    # 16. defeat (34 frames: stagger -> drop to knees -> defeated slump)
    def_frames = [
        (0, base_stance(0.0), {}),
        (12, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.06, -0.34), "rot": (16.0, 0.0, 0.0)},
            "Spine": (20.0, 0.0, 0.0), "Chest": (22.0, 0.0, 0.0), "Head": (24.0, 0.0, 0.0),
            "Thigh_L": (-56.0, 0.0, 10.0), "Shin_L": (104.0, 0.0, 0.0), "Foot_L": (34.0, 0.0, 0.0),
            "Thigh_R": (-56.0, 0.0, -10.0), "Shin_R": (104.0, 0.0, 0.0), "Foot_R": (34.0, 0.0, 0.0),
            "UpperArm_L": (24.0, 0.0, 18.0), "LowerArm_L": (-18.0, 0.0, 0.0),
            "UpperArm_R": (24.0, 0.0, -18.0), "LowerArm_R": (-18.0, 0.0, 0.0),
        }, {"blink": 0.7, "expr_surprised": 0.4}),
        (34, {
            **base_stance(0.0),
            "Pelvis": {"loc": (0.0, 0.08, -0.44), "rot": (28.0, 0.0, 0.0)},
            "Spine": (28.0, 0.0, 0.0), "Chest": (28.0, 0.0, 0.0), "Head": (38.0, 0.0, 12.0),
            "Thigh_L": (-64.0, 0.0, 12.0), "Shin_L": (114.0, 0.0, 0.0), "Foot_L": (42.0, 0.0, 0.0),
            "Thigh_R": (-64.0, 0.0, -12.0), "Shin_R": (114.0, 0.0, 0.0), "Foot_R": (42.0, 0.0, 0.0),
            "UpperArm_L": (36.0, 0.0, 16.0), "LowerArm_L": (-14.0, 0.0, 0.0),
            "UpperArm_R": (36.0, 0.0, -16.0), "LowerArm_R": (-14.0, 0.0, 0.0),
            "Cape_01": (-12.0, 0.0, 0.0), "Tail_01": (-24.0, 0.0, 0.0),
        }, {"blink": 1.0}),
    ]
    build_clip("defeat", def_frames)

    # 17. Character-specific Signature Combat Animation!
    if style == "kick":  # Sanji: Diable Jambe double spinning high-kick flurry
        sig_frames = [
            (0, base_stance(0.0), {}),
            (8, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, 0.0, 0.12), "rot": (-18.0, -14.0, -70.0)},
                "Thigh_R": (-92.0, 0.0, -24.0), "Shin_R": (14.0, 0.0, 0.0),
                "UpperArm_L": (30.0, 0.0, 26.0), "LowerArm_L": (-66.0, 0.0, 0.0),
                "UpperArm_R": (30.0, 0.0, -26.0), "LowerArm_R": (-66.0, 0.0, 0.0),
                "Cape_01": (40.0, 0.0, 42.0), "Cape_02": (36.0, 0.0, 48.0),
            }, {"expr_angry": 0.9, "mouth_open": 0.6}),
            (18, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, -0.14, 0.06), "rot": (-14.0, -12.0, 52.0)},
                "Spine": (-8.0, -8.0, 14.0), "Chest": (-6.0, -4.0, -24.0), "Head": (10.0, 6.0, -34.0),
                "Thigh_L": (-102.0, 0.0, 18.0), "Shin_L": (8.0, 0.0, 0.0), "Foot_L": (28.0, 0.0, 0.0),
                "Thigh_R": (12.0, 0.0, -6.0), "Shin_R": (18.0, 0.0, 0.0),
                "UpperArm_L": (28.0, 0.0, 28.0), "LowerArm_L": (-64.0, 0.0, 0.0),
                "UpperArm_R": (28.0, 0.0, -28.0), "LowerArm_R": (-64.0, 0.0, 0.0),
                "Cape_01": (48.0, 0.0, -48.0), "Cape_02": (44.0, 0.0, -54.0),
            }, {"expr_angry": 1.0, "mouth_open": 1.0}),
            (32, base_stance(0.0), {}),
        ]
    elif style in ("beam", "beam_ext"):  # Vegeta, Gohan, Piccolo: iconic charge -> energy beam release
        is_piccolo = (style == "beam_ext")
        sig_frames = [
            (0, base_stance(0.0), {}),
            (11, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, 0.10, -0.16), "rot": (12.0, 0.0, -34.0 if not is_piccolo else 10.0)},
                "Spine": (8.0, 0.0, -14.0 if not is_piccolo else 6.0),
                "Chest": (8.0, 0.0, -18.0 if not is_piccolo else 8.0),
                "Head": (-14.0, 0.0, 32.0 if not is_piccolo else -10.0),
                "UpperArm_L": (-124.0 if is_piccolo else -48.0, 0.0, 12.0 if is_piccolo else -34.0),
                "LowerArm_L": (-96.0 if is_piccolo else -72.0, 0.0, 0.0),
                "UpperArm_R": (-38.0 if is_piccolo else -48.0, 0.0, -24.0),
                "LowerArm_R": (-78.0, 0.0, 0.0),
                "Thigh_L": (-36.0, 0.0, 10.0), "Shin_L": (52.0, 0.0, 0.0),
                "Thigh_R": (-36.0, 0.0, -10.0), "Shin_R": (52.0, 0.0, 0.0),
                "Cape_01": (26.0, 0.0, 0.0), "Cape_02": (30.0, 0.0, 0.0),
            }, {"expr_angry": 0.9, "mouth_open": 0.5}),
            (20, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, -0.16, -0.10), "rot": (18.0, 0.0, 0.0)},
                "Spine": (14.0, 0.0, 0.0), "Chest": (14.0, 0.0, 0.0), "Head": (-22.0, 0.0, 0.0),
                "UpperArm_L": (-92.0, 0.0, -16.0), "LowerArm_L": (-6.0, 0.0, 0.0),
                "UpperArm_R": (-92.0 if not is_piccolo else 24.0, 0.0, 16.0 if not is_piccolo else -22.0),
                "LowerArm_R": (-6.0 if not is_piccolo else -54.0, 0.0, 0.0),
                "Thigh_L": (-40.0, 0.0, 8.0), "Shin_L": (54.0, 0.0, 0.0),
                "Thigh_R": (16.0, 0.0, -8.0), "Shin_R": (22.0, 0.0, 0.0),
                "Cape_01": (44.0, 0.0, 0.0), "Cape_02": (46.0, 0.0, 0.0), "Cape_03": (48.0, 0.0, 0.0),
            }, {"expr_angry": 1.0, "mouth_open": 1.0}),
            (34, base_stance(0.0), {}),
        ]
    elif style == "agile_ki":  # Frieza: levitating fingertip Death Beam + tail whip
        sig_frames = [
            (0, base_stance(0.0), {}),
            (10, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, 0.06, 0.24), "rot": (-10.0, 0.0, 28.0)},
                "Chest": (-6.0, 0.0, 16.0), "Head": (6.0, 0.0, -28.0),
                "UpperArm_R": (-96.0, 0.0, -8.0), "LowerArm_R": (-6.0, 0.0, 0.0),
                "UpperArm_L": (20.0, 0.0, 28.0), "LowerArm_L": (-54.0, 0.0, 0.0),
                "Thigh_L": (-24.0, 0.0, 6.0), "Shin_L": (42.0, 0.0, 0.0), "Foot_L": (28.0, 0.0, 0.0),
                "Thigh_R": (10.0, 0.0, -4.0), "Shin_R": (18.0, 0.0, 0.0), "Foot_R": (32.0, 0.0, 0.0),
                "Tail_01": (18.0, 0.0, -42.0), "Tail_02": (24.0, 0.0, -48.0), "Tail_03": (28.0, 0.0, -52.0),
            }, {"expr_determined": 1.0}),
            (20, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, -0.10, 0.20), "rot": (12.0, 0.0, -32.0)},
                "Chest": (10.0, 0.0, -18.0), "Head": (-10.0, 0.0, 32.0),
                "UpperArm_R": (-88.0, 0.0, 18.0), "LowerArm_R": (-4.0, 0.0, 0.0),
                "UpperArm_L": (-88.0, 0.0, -18.0), "LowerArm_L": (-4.0, 0.0, 0.0),
                "Tail_01": (12.0, 0.0, 48.0), "Tail_02": (18.0, 0.0, 56.0), "Tail_03": (22.0, 0.0, 62.0),
            }, {"expr_angry": 1.0, "mouth_open": 0.8}),
            (32, base_stance(0.0), {}),
        ]
    elif style in ("caster", "ninja"):  # Nami, Gaara, Itachi: dramatic sky/elemental/genjutsu cast
        sig_frames = [
            (0, base_stance(0.0), {}),
            (10, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, 0.04, -0.08), "rot": (-6.0, 0.0, 0.0)},
                "Spine": (-8.0, 0.0, 0.0), "Chest": (-10.0, 0.0, 0.0), "Head": (-12.0, 0.0, 0.0),
                "UpperArm_L": (-140.0, 0.0, 26.0), "LowerArm_L": (-20.0, 0.0, 0.0),
                "UpperArm_R": (-140.0, 0.0, -26.0), "LowerArm_R": (-20.0, 0.0, 0.0),
                "Cape_01": (28.0, 0.0, 0.0), "Cape_02": (30.0, 0.0, 0.0),
                "Gourd": (0.0, 8.0, 0.0),
            }, {"expr_determined": 1.0, "mouth_open": 0.4}),
            (20, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, -0.14, -0.06), "rot": (16.0, 0.0, 0.0)},
                "Spine": (12.0, 0.0, 0.0), "Chest": (12.0, 0.0, 0.0), "Head": (-16.0, 0.0, 0.0),
                "UpperArm_L": (-94.0, 0.0, 12.0), "LowerArm_L": (-6.0, 0.0, 0.0),
                "UpperArm_R": (-94.0, 0.0, -12.0), "LowerArm_R": (-6.0, 0.0, 0.0),
                "Cape_01": (40.0, 0.0, 0.0), "Cape_02": (38.0, 0.0, 0.0),
                "Gourd": (0.0, -10.0, 0.0),
            }, {"expr_angry": 1.0, "mouth_open": 1.0}),
            (32, base_stance(0.0), {}),
        ]
    elif style in ("sword", "heavy_wp"):  # Shanks, Whitebeard, Law, Sasuke, Madara, Trunks: signature weapon cleave/slam
        sig_frames = [
            (0, base_stance(0.0), {}),
            (9, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, 0.14, -0.18), "rot": (-12.0, 0.0, 54.0)},
                "Spine": (-12.0, 0.0, 22.0), "Chest": (-10.0, 0.0, 26.0), "Head": (8.0, 0.0, -48.0),
                "UpperArm_L": (-148.0, 0.0, 38.0), "LowerArm_L": (-26.0, 0.0, 0.0), "Weapon": (-46.0, 0.0, 0.0),
                "UpperArm_R": (-110.0, 0.0, 24.0), "LowerArm_R": (-42.0, 0.0, 0.0),
                "Thigh_L": (-36.0, 0.0, 8.0), "Shin_L": (52.0, 0.0, 0.0),
                "Thigh_R": (-36.0, 0.0, -8.0), "Shin_R": (52.0, 0.0, 0.0),
                "Cape_01": (26.0, 0.0, -30.0), "Cape_02": (30.0, 0.0, -36.0),
            }, {"expr_angry": 0.9, "mouth_open": 0.5}),
            (18, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, -0.20, -0.10), "rot": (12.0, 0.0, -30.0)},
                "Spine": (8.0, 0.0, -14.0), "Chest": (8.0, 0.0, -16.0), "Head": (-14.0, 0.0, 42.0),
                "UpperArm_L": (-48.0, 0.0, -44.0), "LowerArm_L": (-14.0, 0.0, 0.0), "Weapon": (48.0, 0.0, -20.0),
                "UpperArm_R": (32.0, 0.0, -28.0), "LowerArm_R": (-42.0, 0.0, 0.0),
                "Thigh_L": (-38.0, 0.0, 8.0), "Shin_L": (46.0, 0.0, 0.0),
                "Thigh_R": (18.0, 0.0, -8.0), "Shin_R": (16.0, 0.0, 0.0),
                "Cape_01": (28.0, 0.0, 22.0), "Cape_02": (24.0, 0.0, 26.0), "Cape_03": (20.0, 0.0, 28.0),
            }, {"expr_angry": 1.0, "mouth_open": 1.0}),
            (32, base_stance(0.0), {}),
        ]
    else:  # Sakura, Android 18: aerial powerhouse slam / fast martial blitz
        sig_frames = [
            (0, base_stance(0.0), {}),
            (8, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, 0.0, 0.34), "rot": (-22.0, 0.0, -24.0)},
                "Spine": (-16.0, 0.0, 0.0), "Chest": (-14.0, 0.0, 0.0),
                "UpperArm_R": (-154.0, 0.0, -20.0), "LowerArm_R": (-16.0, 0.0, 0.0), "Finger_R": (-80.0, 0.0, 0.0),
                "UpperArm_L": (-130.0, 0.0, 26.0), "LowerArm_L": (-36.0, 0.0, 0.0),
                "Thigh_L": (-48.0, 0.0, 8.0), "Shin_L": (72.0, 0.0, 0.0),
                "Thigh_R": (16.0, 0.0, -8.0), "Shin_R": (24.0, 0.0, 0.0),
            }, {"expr_angry": 0.9, "mouth_open": 0.6}),
            (17, {
                **base_stance(0.0),
                "Pelvis": {"loc": (0.0, -0.18, -0.10), "rot": (12.0, 0.0, 26.0)},
                "Spine": (8.0, 0.0, 12.0), "Chest": (8.0, 0.0, 14.0), "Head": (-14.0, 0.0, -34.0),
                "UpperArm_R": (-92.0, 0.0, -8.0), "LowerArm_R": (-8.0, 0.0, 0.0), "Finger_R": (-80.0, 0.0, 0.0),
                "UpperArm_L": (28.0, 0.0, 26.0), "LowerArm_L": (-58.0, 0.0, 0.0),
                "Thigh_L": (-40.0, 0.0, 8.0), "Shin_L": (48.0, 0.0, 0.0),
                "Thigh_R": (18.0, 0.0, -8.0), "Shin_R": (18.0, 0.0, 0.0),
            }, {"expr_angry": 1.0, "mouth_open": 1.0}),
            (32, base_stance(0.0), {}),
        ]
    build_clip(sig_name, sig_frames)

    # Leave neutral rest pose active for clean default export frame
    reset_pose(arm_obj, mesh_obj)


def verify_skin_weights(mesh_obj):
    """Strictly validate skinning integrity: 0 unweighted verts, <=4 influences, normalized sum == 1.0."""
    unweighted = 0
    max_inf = 0
    max_err = 0.0
    for v in mesh_obj.data.vertices:
        if len(v.groups) == 0:
            unweighted += 1
        max_inf = max(max_inf, len(v.groups))
        s = sum(g.weight for g in v.groups)
        max_err = max(max_err, abs(s - 1.0))
    return unweighted, max_inf, max_err


def render_pose_sheet(arm_obj, mesh_obj, char_name, sig_name, out_png):
    """Render a 4-pose visual QA sheet (Neutral, Run, Heavy/Signature Attack, Knockdown) via Cycles CPU."""
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.device = 'CPU'
    scene.cycles.samples = 16
    scene.cycles.use_denoising = False
    scene.render.resolution_x = 1280
    scene.render.resolution_y = 420
    scene.render.image_settings.file_format = 'PNG'

    world = bpy.data.worlds.new("QAWorld")
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.14, 0.16, 0.21, 1.0)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.85

    sun_d = bpy.data.lights.new("QASun", type='SUN')
    sun_d.energy = 3.2
    sun_o = bpy.data.objects.new("QASun", sun_d)
    scene.collection.objects.link(sun_o)
    sun_o.rotation_euler = (math.radians(48), math.radians(15), math.radians(-28))

    # Ground plane for foot-placement inspection
    bpy.ops.mesh.primitive_plane_add(size=18.0, location=(0, 0, 0))
    ground = bpy.context.active_object
    gmat = bpy.data.materials.new("GroundMat")
    gmat.use_nodes = True
    gmat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.20, 0.22, 0.26, 1.0)
    gmat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.9
    ground.data.materials.append(gmat)

    # Duplicate the rigged character 4 times side-by-side in 4 distinct poses
    poses = [
        ("idle", 0, -3.3),
        ("run", 5, -1.1),
        (sig_name, 18, 1.1),
        ("guard", 15, 3.3),
    ]
    created_objs = [sun_o, ground]
    # Hide original
    arm_obj.hide_render = True
    mesh_obj.hide_render = True

    for act_name, frame_num, x_pos in poses:
        dup_arm = arm_obj.copy()
        dup_arm.data = arm_obj.data.copy()
        dup_arm.hide_render = False
        scene.collection.objects.link(dup_arm)

        dup_mesh = mesh_obj.copy()
        dup_mesh.data = mesh_obj.data.copy()
        dup_mesh.hide_render = False
        dup_mesh.parent = dup_arm
        for m in dup_mesh.modifiers:
            if m.type == 'ARMATURE':
                m.object = dup_arm
        scene.collection.objects.link(dup_mesh)
        dup_arm.location.x = x_pos
        if act_name == "run":
            dup_arm.rotation_euler.z = math.radians(-30.0)
        elif act_name == sig_name:
            dup_arm.rotation_euler.z = math.radians(-20.0)
        elif act_name == "guard":
            dup_arm.rotation_euler.z = math.radians(22.0)

        # Evaluate target action at key extreme frame
        act = bpy.data.actions.get(act_name)
        if act:
            dup_arm.animation_data_clear()
            dup_arm.animation_data_create()
            dup_arm.animation_data.action = act
        sk_act = bpy.data.actions.get(f"{act_name}_sk")
        if sk_act and dup_mesh.data.shape_keys:
            dup_mesh.data.shape_keys.animation_data_clear()
            dup_mesh.data.shape_keys.animation_data_create()
            dup_mesh.data.shape_keys.animation_data.action = sk_act
        scene.frame_set(frame_num)
        bpy.context.view_layer.update()
        # Bake posed mesh snapshot so all 4 poses render simultaneously on 1 frame!
        depsgraph = bpy.context.evaluated_depsgraph_get()
        eval_obj = dup_mesh.evaluated_get(depsgraph)
        baked_me = bpy.data.meshes.new_from_object(eval_obj)
        baked_obj = bpy.data.objects.new(f"{char_name}_{act_name}_baked", baked_me)
        baked_obj.matrix_world = dup_mesh.matrix_world.copy()
        scene.collection.objects.link(baked_obj)
        created_objs.append(baked_obj)

        bpy.data.objects.remove(dup_mesh, do_unlink=True)
        bpy.data.objects.remove(dup_arm, do_unlink=True)

    cam_d = bpy.data.cameras.new("QACam")
    cam_d.lens = 38
    cam_o = bpy.data.objects.new("QACam", cam_d)
    scene.collection.objects.link(cam_o)
    cam_o.location = (0.0, -11.4, 2.0)
    direction = Vector((0.0, 0.0, 1.68)) - cam_o.location
    cam_o.rotation_euler = direction.to_track_quat('-Z', 'Y').to_euler()
    scene.camera = cam_o
    created_objs.append(cam_o)

    os.makedirs(os.path.dirname(out_png), exist_ok=True)
    scene.render.filepath = out_png
    bpy.ops.render.render(write_still=True)

    for o in created_objs:
        bpy.data.objects.remove(o, do_unlink=True)
    arm_obj.hide_render = False
    mesh_obj.hide_render = False


def process_character(char_name):
    src_path = os.path.join(SRC_DIR, f"{char_name}.glb")
    out_path = os.path.join(OUT_DIR, f"{char_name}.glb")
    profile = CHAR_PROFILES[char_name]

    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = FPS
    bpy.ops.import_scene.gltf(filepath=src_path)

    meshes = sorted([o for o in bpy.data.objects if o.type == 'MESH'], key=lambda o: o.name)
    src_tris = sum(sum(max(1, len(p.vertices) - 2) for p in o.data.polygons) for o in meshes)
    src_meshes = len(meshes)

    parts_by_role = {}
    ordered_parts = []
    for idx, obj in enumerate(meshes):
        mn, mx = bbox_world(obj)
        ctr = ((mn + mx) * 0.5)
        sz = (mx - mn)
        role = classify_part(char_name, idx, (ctr.x, ctr.y, ctr.z), (sz.x, sz.y, sz.z))
        bake_world_transform(obj)
        parts_by_role.setdefault(role, []).append(obj)
        ordered_parts.append((role, obj))

    # Remove empty container nodes left by glTF importer
    for o in list(bpy.data.objects):
        if o.type == 'EMPTY':
            bpy.data.objects.remove(o, do_unlink=True)

    # Phase 1.1: Geometry repair & optimization
    repair_geometry(parts_by_role, profile)

    # Phase 1.2: Create skeleton
    arm_obj = create_skeleton(char_name, parts_by_role, profile)
    bone_names = [b.name for b in arm_obj.data.bones]

    # Phase 1.3: Assign exact smooth skin weights per part BEFORE merging, tracking facial vertex offsets
    facial_roles = {"eye_l", "pupil_l", "eye_r", "pupil_r", "brow_l", "brow_r", "mouth"}
    facial_v_ranges = {}
    cursor = 0
    # Note: bpy.ops.object.join appends vertices in reverse selection order or active-first;
    # to guarantee 100% exact vertex ranges for shape keys, join deterministically via bmesh/object copy
    for role, obj in ordered_parts:
        assign_part_weights(obj, role, bone_names)

    # Merge deterministically in exact order so vertex ranges are 100% known:
    # Start with first part as active, join remaining one-by-one (or join all after recording vertex count via custom vertex group!)
    # Even cleaner & 100% immune to join order: tag facial vertices with temporary vertex groups before join!
    for role, obj in ordered_parts:
        if role in facial_roles:
            tvg = obj.vertex_groups.new(name=f"__facial_{role}")
            tvg.add(list(range(len(obj.data.vertices))), 1.0, 'REPLACE')

    bpy.ops.object.select_all(action='DESELECT')
    active_mesh = ordered_parts[0][1]
    for _, obj in ordered_parts:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = active_mesh
    bpy.ops.object.join()
    merged_obj = bpy.context.active_object
    merged_obj.name = f"{char_name}_Mesh"
    merged_obj.data.name = f"{char_name}_MeshData"

    # Extract exact facial vertex indices from temporary vertex groups, then remove temp groups
    facial_v_ranges = {}
    for role in facial_roles:
        gname = f"__facial_{role}"
        vg = merged_obj.vertex_groups.get(gname)
        if vg is not None:
            idxs = [v.index for v in merged_obj.data.vertices if any(g.group == vg.index for g in v.groups)]
            # Group into contiguous spans or individual 1-length spans
            facial_v_ranges[role] = [(k, k + 1) for k in idxs]
            merged_obj.vertex_groups.remove(vg)

    # Normalize and clamp skin weights to max 4 influences per vertex (mobile GL Compatibility safe!)
    bpy.ops.object.select_all(action='DESELECT')
    merged_obj.select_set(True)
    bpy.context.view_layer.objects.active = merged_obj
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)

    # Bind merged mesh to armature
    merged_obj.parent = arm_obj
    arm_mod = merged_obj.modifiers.new(name="Armature", type='ARMATURE')
    arm_mod.object = arm_obj
    arm_mod.use_vertex_groups = True

    # Verify skin weights strictly
    unweighted, max_inf, max_err = verify_skin_weights(merged_obj)
    if unweighted != 0 or max_inf > 4 or max_err > 1e-3:
        raise RuntimeError(f"{char_name} skinning verification failed: unweighted={unweighted}, max_inf={max_inf}, max_err={max_err}")

    # Ensure a clean UVMap (TEXCOORD_0) exists on every face so Godot 4.3 generates tangents with zero import errors
    if not merged_obj.data.uv_layers:
        uv_layer = merged_obj.data.uv_layers.new(name="UVMap")
        verts_co = [v.co for v in merged_obj.data.vertices]
        for poly in merged_obj.data.polygons:
            n = poly.normal
            ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
            for li in poly.loop_indices:
                co = verts_co[merged_obj.data.loops[li].vertex_index]
                if az >= ax and az >= ay:
                    u, v = co.x * 0.5 + 0.5, co.y * 0.5 + 0.5
                elif ax >= ay:
                    u, v = co.y * 0.5 + 0.5, co.z * 0.33
                else:
                    u, v = co.x * 0.5 + 0.5, co.z * 0.33
                uv_layer.data[li].uv = (u, v)

    # Phase 1.4: Facial blend shapes (9 morph targets)
    create_facial_blend_shapes(merged_obj, facial_v_ranges)

    # Phase 2: Build all 17 animations (16 core + 1 signature)
    build_all_animations(arm_obj, merged_obj, char_name, profile)

    # Export glTF 2.0 (.glb) with skeleton, skin weights, morph targets, and all NLA animations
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
        export_all_influences=False,  # Strict max 4 influences per vertex for Android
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

    # Optional visual QA pose render
    qa_img = None
    if render_qa_dir:
        qa_img = os.path.join(render_qa_dir, f"{char_name}_poses.png")
        render_pose_sheet(arm_obj, merged_obj, char_name, profile["sig"], qa_img)

    out_tris = sum(max(1, len(p.vertices) - 2) for p in merged_obj.data.polygons)
    out_verts = len(merged_obj.data.vertices)
    out_mats = len(merged_obj.data.materials)
    out_shapes = len(merged_obj.data.shape_keys.key_blocks) - 1 if merged_obj.data.shape_keys else 0
    out_anims = sorted([t.name for t in arm_obj.animation_data.nla_tracks])
    sec_bones = [b for b in bone_names if b.startswith(("Cape_", "Tail_", "Hair_", "Armor_", "Gourd", "Weapon"))]
    mn, mx = bbox_world(merged_obj)

    return {
        "name": char_name,
        "output_glb": f"res://assets/characters/anu_v10_rigged/{char_name}.glb",
        "source_glb": f"res://assets/characters/anu_v9/{char_name}.glb",
        "source_meshes": src_meshes,
        "source_tris": src_tris,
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
        "facial_note": profile["facial_note"],
        "qa_render": qa_img,
    }


def main():
    targets = [c for c in ALL_CHARACTERS if selected_chars is None or c in selected_chars]
    metrics_path = os.path.join(OUT_DIR, "production_metrics.json")
    all_metrics = {}
    if os.path.exists(metrics_path):
        try:
            with open(metrics_path) as f:
                all_metrics = json.load(f)
        except Exception:
            all_metrics = {}

    for ch in targets:
        m = process_character(ch)
        all_metrics[ch] = m
        print(
            f"[OK] {ch:14s} | tris: {m['source_tris']:5d}->{m['output_tris']:5d} | "
            f"meshes: {m['source_meshes']:2d}->1 | bones: {m['bone_count']:2d} | "
            f"shapes: {m['blend_shapes']} | anims: {m['animation_count']:2d} ({m['signature_animation']}) | "
            f"unweighted: {m['unweighted_verts']} | size: {m['glb_size_kb']} KB"
        )

    with open(metrics_path, "w") as f:
        json.dump(all_metrics, f, indent=2)
    print(f"Wrote metrics: {metrics_path}")


if __name__ == "__main__":
    main()
