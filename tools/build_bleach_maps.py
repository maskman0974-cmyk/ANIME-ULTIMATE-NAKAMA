#!/usr/bin/env python3
"""
ANU — 4 Konoha-Scale Playable Bleach 3D Worlds (Blender Python)
Generates 4 large (~150m x 150m), architecturally distinct, Android-optimized GLBs:
  1. Karakura_Town.glb      — Kurosaki Clinic, Urahara Shop, Karakura High School, river bridge, arcade & streets
  2. Seireitei.glb          — White-walled Soul Society citadel, West Gate, 11th Div Barracks, Senzaikyu & Sokyoku Hill
  3. Hueco_Mundo.glb        — Endless moonlit white-sand desert, quartz trees, ruins & Las Noches dome fortress
  4. Ichigo_Inner_World.glb — Surreal glass-skyscraper realm, Zangetsu's Rain Spire, Mirror Skywalks & Clocktower
"""

import math
import os
import random
import bpy
import bmesh
from mathutils import Vector, Matrix

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT_DIR = os.path.join(REPO_ROOT, "assets", "worlds", "anu_story_maps")
os.makedirs(OUT_DIR, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_mat(name, color, rough=0.78, metal=0.0, emit=None, emit_strength=0.0):
    mat = bpy.data.materials.get(name)
    if mat is None:
        mat = bpy.data.materials.new(name)
        mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if emit is not None and emit_strength > 0.0:
        bsdf.inputs["Emission Color"].default_value = (emit[0], emit[1], emit[2], 1.0)
        bsdf.inputs["Emission Strength"].default_value = emit_strength
    return mat


def add_box(bm_list, pos, size, mat_idx, rot_z=0.0, rot_x=0.0, rot_y=0.0):
    bm_list.append(("box", pos, size, mat_idx, (rot_x, rot_y, rot_z)))


def add_cyl(bm_list, pos, radius, height, mat_idx, segs=12, rot_x=0.0, rot_y=0.0, rot_z=0.0):
    bm_list.append(("cyl", pos, (radius, height, segs), mat_idx, (rot_x, rot_y, rot_z)))


def add_cone(bm_list, pos, r1, r2, height, mat_idx, segs=12):
    bm_list.append(("cone", pos, (r1, r2, height, segs), mat_idx, (0.0, 0.0, 0.0)))


def add_sphere(bm_list, pos, radius, mat_idx, segs=14, scale=(1.0, 1.0, 1.0)):
    bm_list.append(("sphere", pos, (radius, segs, scale), mat_idx, (0.0, 0.0, 0.0)))


def build_mesh_from_ops(name, ops, mats):
    bm = bmesh.new()
    for kind, pos, dims, midx, rot in ops:
        x, y, z = pos[0], pos[2], pos[1]  # Godot (X, Y_up, Z) -> Blender (X, Z_depth, Y_up)
        # Note: glTF exporter converts Blender (X, Y_back, Z_up) -> Godot (X, Y_up, -Z).
        # To map Godot (gx, gy, gz) directly: Blender = (gx, -gz, gy)
        bx, by, bz = pos[0], -pos[2], pos[1]
        mat_rot = Matrix.Rotation(rot[2], 4, 'Z') @ Matrix.Rotation(rot[1], 4, 'Y') @ Matrix.Rotation(rot[0], 4, 'X')
        mat_loc = Matrix.Translation((bx, by, bz))
        if kind == "box":
            sx, sy, sz = dims[0], dims[2], dims[1]
            res = bmesh.ops.create_cube(bm, size=1.0)
            verts = res["verts"]
            for v in verts:
                v.co = Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz))
                v.co = (mat_loc @ mat_rot @ v.co)
        elif kind == "cyl":
            r, h, segs = dims
            res = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=r, radius2=r, depth=h)
            verts = res["verts"]
            for v in verts:
                v.co = (mat_loc @ mat_rot @ v.co)
        elif kind == "cone":
            r1, r2, h, segs = dims
            res = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=r1, radius2=r2, depth=h)
            verts = res["verts"]
            for v in verts:
                v.co = (mat_loc @ mat_rot @ v.co)
        elif kind == "sphere":
            r, segs, sc = dims
            res = bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=max(8, segs // 2), radius=r)
            verts = res["verts"]
            for v in verts:
                v.co = Vector((v.co.x * sc[0], v.co.y * sc[2], v.co.z * sc[1]))
                v.co = (mat_loc @ mat_rot @ v.co)
        else:
            continue
        vset = set(verts)
        for f in bm.faces:
            if all(v in vset for v in f.verts):
                f.material_index = midx

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name + "_Mesh")
    bm.to_mesh(mesh)
    bm.free()
    for m in mats:
        mesh.materials.append(m)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return obj


def export_glb(obj, filename):
    out_path = os.path.join(OUT_DIR, filename)
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.gltf(
        filepath=out_path,
        export_format='GLB',
        use_selection=True,
        export_yup=True,
        export_materials='EXPORT',
        export_normals=True,
    )
    kb = os.path.getsize(out_path) / 1024.0
    print(f"[BLEACH MAP OK] {filename:24s} | polys={len(obj.data.polygons):5d} | size={kb:6.1f} KB")


# ==============================================================================
# 1. KARAKURA TOWN (Modern Japanese Riverside Town)
# ==============================================================================
def build_karakura_town():
    clear_scene()
    mats = [
        make_mat("Asphalt", (0.20, 0.21, 0.24), 0.88),         # 0
        make_mat("Sidewalk", (0.64, 0.63, 0.60), 0.84),        # 1
        make_mat("Grass", (0.20, 0.44, 0.22), 0.90),           # 2
        make_mat("RiverWater", (0.14, 0.40, 0.58), 0.25),      # 3
        make_mat("ClinicWall", (0.90, 0.88, 0.82), 0.78),      # 4
        make_mat("SchoolBrick", (0.76, 0.66, 0.56), 0.82),     # 5
        make_mat("WoodDark", (0.28, 0.19, 0.12), 0.80),        # 6
        make_mat("UraharaGreen", (0.14, 0.40, 0.24), 0.76),    # 7
        make_mat("RoofTile", (0.20, 0.24, 0.30), 0.72),        # 8
        make_mat("WindowGlow", (0.62, 0.82, 0.96), 0.22, 0.15, (0.45, 0.72, 0.94), 0.45),  # 9
        make_mat("Crosswalk", (0.92, 0.92, 0.90), 0.80),       # 10
        make_mat("TreeLeaf", (0.16, 0.42, 0.18), 0.86),        # 11
        make_mat("AccentRed", (0.78, 0.18, 0.18), 0.62),       # 12
    ]
    ops = []
    # Main ground & avenues (160m x 160m walkable base at Y=0)
    add_box(ops, (0, -0.5, 0), (168, 1.0, 168), 1)
    add_box(ops, (0, 0.02, 0), (16, 0.06, 152), 0)       # Main North-South Avenue
    add_box(ops, (0, 0.02, 16), (152, 0.06, 14), 0)      # East-West Commercial Blvd
    add_box(ops, (0, 0.02, -32), (144, 0.06, 12), 0)     # School Avenue
    # White crosswalk stripes
    for sx in range(-6, 7, 2):
        add_box(ops, (sx, 0.06, 25), (0.9, 0.02, 4.2), 10)
        add_box(ops, (sx, 0.06, 7), (0.9, 0.02, 4.2), 10)
    # Karakura Riverbank park (south-east decorative canal with wide flat bridges)
    add_box(ops, (46, -0.18, 46), (52, 0.12, 24), 3)
    add_box(ops, (46, 0.04, 46), (12, 0.18, 28), 1)      # Pedestrian bridge over canal
    add_box(ops, (-46, 0.03, 46), (48, 0.08, 36), 2)     # Karakura River Park lawn

    # LANDMARK 1: Kurosaki Clinic (West of Main Ave, around x=-24, z=36)
    add_box(ops, (-24, 5.0, 36), (14, 10.0, 12), 4)
    add_box(ops, (-24, 10.4, 36), (15, 0.8, 13), 8)
    add_box(ops, (-16.9, 7.2, 36), (0.3, 1.8, 7.5), 12)  # Clinic sign
    for wy in (3.0, 7.0):
        for wz in (32, 36, 40):
            add_box(ops, (-16.9, wy, wz), (0.25, 1.8, 2.2), 9)

    # LANDMARK 2: Urahara Shop (East traditional wooden storehouse, x=26, z=0)
    add_box(ops, (26, 3.4, 0), (16, 6.8, 14), 6)
    add_box(ops, (26, 7.6, 0), (18, 1.6, 16), 7)         # Iconic dark green tiled roof
    add_box(ops, (17.8, 2.2, 0), (0.4, 3.6, 6.0), 4)     # Sliding shoji entrance
    add_box(ops, (17.6, 4.8, 0), (0.5, 1.2, 7.0), 12)    # Urahara Shop signboard

    # LANDMARK 3: Karakura High School (North landmark, x=0, z=-52)
    add_box(ops, (0, 6.5, -52), (44, 13.0, 16), 5)
    add_box(ops, (0, 13.4, -52), (46, 0.8, 18), 8)
    add_box(ops, (0, 15.2, -44.2), (6.5, 3.4, 1.2), 4)   # Rooftop clock housing
    for wx in range(-18, 19, 6):
        for wy in (3.5, 7.5, 10.8):
            add_box(ops, (wx, wy, -43.9), (3.8, 1.8, 0.3), 9)
    # School courtyard & gates
    add_box(ops, (-16, 2.2, -39), (1.4, 4.4, 1.4), 5)
    add_box(ops, (16, 2.2, -39), (1.4, 4.4, 1.4), 5)

    # Commercial shopping arcade & residential houses
    blocks = [
        (-48, -14, 16, 10, 12, 4), (-26, -14, 14, 9, 12, 5),
        (48, -14, 16, 11, 14, 4),  (48, 28, 14, 8, 12, 5),
        (-52, 28, 14, 8, 12, 4),   (28, -48, 16, 9, 12, 4),
        (-34, -48, 16, 9, 12, 6),  (-54, -42, 14, 10, 14, 5),
    ]
    for bx, bz, bw, bh, bd, m in blocks:
        add_box(ops, (bx, bh * 0.5, bz), (bw, bh, bd), m)
        add_box(ops, (bx, bh + 0.45, bz), (bw + 0.8, 0.9, bd + 0.8), 8)
        add_box(ops, (bx, bh * 0.55, bz + bd * 0.5 + 0.15), (bw * 0.65, bh * 0.35, 0.2), 9)

    # Streetlights, utility poles & riverside cherry/green trees
    for z in range(-28, 58, 16):
        for sx in (-10.5, 10.5):
            add_cyl(ops, (sx, 3.6, z), 0.18, 7.2, 8, 8)
            add_box(ops, (sx + (0.8 if sx < 0 else -0.8), 7.1, z), (1.8, 0.25, 0.45), 9)
    tree_pts = [(-38, 42), (-46, 52), (-54, 40), (-34, 54), (24, 32), (34, 32), (-22, -26), (22, -26)]
    for tx, tz in tree_pts:
        add_cyl(ops, (tx, 2.0, tz), 0.38, 4.0, 6, 8)
        add_sphere(ops, (tx, 5.2, tz), 2.6, 11, 10, (1.1, 0.9, 1.1))

    obj = build_mesh_from_ops("Karakura_Town", ops, mats)
    export_glb(obj, "Karakura_Town.glb")


# ==============================================================================
# 2. SEIREITEI / SOUL SOCIETY (White-Walled Citadel, Sokyoku Hill & Barracks)
# ==============================================================================
def build_seireitei():
    clear_scene()
    mats = [
        make_mat("StonePlaza", (0.74, 0.73, 0.70), 0.84),      # 0
        make_mat("WhiteWall", (0.90, 0.89, 0.86), 0.78),       # 1
        make_mat("DarkTileRoof", (0.16, 0.19, 0.26), 0.70),    # 2
        make_mat("WoodCedar", (0.42, 0.25, 0.15), 0.80),       # 3
        make_mat("CrimsonTorii", (0.76, 0.14, 0.14), 0.65),    # 4
        make_mat("GoldTrim", (0.86, 0.72, 0.24), 0.35, 0.65),  # 5
        make_mat("CourtyardGrass", (0.24, 0.48, 0.24), 0.88),  # 6
        make_mat("LanternGlow", (0.98, 0.86, 0.46), 0.25, 0.0, (0.98, 0.82, 0.36), 1.1),  # 7
        make_mat("PathSlate", (0.50, 0.52, 0.56), 0.86),       # 8
    ]
    ops = []
    # Main stone citadel floor
    add_box(ops, (0, -0.5, 0), (168, 1.0, 168), 0)
    add_box(ops, (0, 0.03, 0), (14, 0.08, 148), 8)         # Grand Central Boulevard
    add_box(ops, (0, 0.03, 0), (148, 0.08, 14), 8)         # Cross District Avenue

    # Perimeter Sekkiseki White Walls & Watchtowers
    for sx in (-74, 74):
        add_box(ops, (sx, 6.0, 0), (3.5, 12.0, 152), 1)
        add_box(ops, (sx, 12.6, 0), (4.8, 1.4, 154), 2)
    for sz in (-74, 74):
        add_box(ops, (0, 6.0, sz), (152, 12.0, 3.5), 1)
        add_box(ops, (0, 12.6, sz), (154, 1.4, 4.8), 2)

    # LANDMARK 1: Grand Hakuto Gatehouse (South entrance, z=48)
    add_box(ops, (-11, 7.0, 48), (6, 14.0, 7), 1)
    add_box(ops, (11, 7.0, 48), (6, 14.0, 7), 1)
    add_box(ops, (0, 12.5, 48), (28, 3.5, 8), 1)
    add_box(ops, (0, 15.2, 48), (32, 2.2, 11), 2)
    add_box(ops, (0, 12.4, 52.1), (6.0, 2.2, 0.4), 5)

    # LANDMARK 2: Sokyoku Hill & Execution Scaffold (North landmark, z=-44)
    # Smooth climbable stepped terrace
    for step in range(4):
        add_box(ops, (0, 0.35 + step * 0.45, -24 - step * 3.5), (16, 0.5, 4.0), 8)
    add_box(ops, (0, 1.0, -48), (38, 2.0, 28), 0)
    add_cyl(ops, (-4.5, 7.0, -52), 0.55, 12.0, 3, 10)
    add_cyl(ops, (4.5, 7.0, -52), 0.55, 12.0, 3, 10)
    add_box(ops, (0, 12.6, -52), (12.0, 1.2, 1.4), 3)
    add_box(ops, (0, 13.8, -52), (14.5, 1.2, 3.0), 2)

    # LANDMARK 3: Senzaikyu White Penitence Tower (West, x=-42, z=-22)
    add_cyl(ops, (-42, 14.0, -22), 7.5, 28.0, 1, 16)
    add_cone(ops, (-42, 30.0, -22), 9.2, 1.2, 5.0, 2, 16)
    add_box(ops, (-34.5, 2.5, -22), (4.0, 5.0, 6.0), 1)

    # LANDMARK 4: 11th Division Barracks & Sparring Courtyard (East, x=40, z=12)
    add_box(ops, (40, 0.04, 12), (34, 0.08, 30), 6)
    add_box(ops, (48, 4.5, 12), (12, 9.0, 22), 1)
    add_box(ops, (48, 9.8, 12), (15, 2.0, 25), 2)
    add_box(ops, (41.8, 2.5, 12), (0.6, 4.2, 14), 3)

    # District Noble Compounds & White-Walled Courtyards
    compounds = [
        (-42, 24, 18, 8, 14), (-44, 48, 16, 7, 12),
        (42, -32, 18, 9, 14), (44, 48, 16, 7, 12),
        (-24, -52, 14, 8, 12), (26, -52, 14, 8, 12),
    ]
    for cx, cz, cw, ch, cd in compounds:
        add_box(ops, (cx, ch * 0.5, cz), (cw, ch, cd), 1)
        add_box(ops, (cx, ch + 0.9, cz), (cw + 2.6, 1.8, cd + 2.6), 2)

    # Spirit Lanterns & Torii gates along Central Boulevard
    for z in range(-18, 40, 14):
        for sx in (-8.5, 8.5):
            add_cyl(ops, (sx, 1.6, z), 0.35, 3.2, 1, 8)
            add_box(ops, (sx, 3.5, z), (0.85, 0.85, 0.85), 7)
            add_cone(ops, (sx, 4.25, z), 0.9, 0.1, 0.65, 2, 8)
    for tz in (-14, 24):
        add_cyl(ops, (-6.2, 4.5, tz), 0.45, 9.0, 4, 10)
        add_cyl(ops, (6.2, 4.5, tz), 0.45, 9.0, 4, 10)
        add_box(ops, (0, 8.6, tz), (16.5, 0.9, 1.0), 4)

    obj = build_mesh_from_ops("Seireitei", ops, mats)
    export_glb(obj, "Seireitei.glb")


# ==============================================================================
# 3. HUECO MUNDO & LAS NOCHES (Moonlit White Sand Desert & Dome Fortress)
# ==============================================================================
def build_hueco_mundo():
    clear_scene()
    mats = [
        make_mat("WhiteSand", (0.86, 0.87, 0.90), 0.92),       # 0
        make_mat("LasNochesWhite", (0.94, 0.95, 0.98), 0.72),  # 1
        make_mat("QuartzTree", (0.78, 0.82, 0.88), 0.55),      # 2
        make_mat("ObsidianTrim", (0.14, 0.16, 0.22), 0.65),    # 3
        make_mat("HollowBlueGlow", (0.20, 0.72, 1.0), 0.20, 0.1, (0.18, 0.68, 1.0), 1.4),  # 4
        make_mat("CrescentMoon", (0.96, 0.97, 1.0), 0.15, 0.0, (0.92, 0.96, 1.0), 2.2),    # 5
        make_mat("RuinsStone", (0.68, 0.70, 0.75), 0.86),      # 6
    ]
    ops = []
    # Vast white-sand desert floor
    add_box(ops, (0, -0.5, 0), (168, 1.0, 168), 0)
    # Low walkable dunes around perimeter
    dunes = [(-44, 34, 24, 1.4, 18), (46, 28, 26, 1.6, 20), (-50, -10, 22, 1.8, 24), (52, -14, 24, 1.5, 22)]
    for dx, dz, dw, dh, dd in dunes:
        add_box(ops, (dx, dh * 0.35, dz), (dw, dh, dd), 0)

    # LANDMARK 1: Las Noches Monumental White Dome Fortress (North, z=-46)
    add_box(ops, (0, 6.0, -52), (62, 12.0, 32), 1)
    add_sphere(ops, (0, 12.0, -52), 26.0, 1, 20, (1.15, 0.72, 0.95))
    # Twin flanking Las Noches towers
    for tx in (-34, 34):
        add_cyl(ops, (tx, 16.0, -48), 5.5, 32.0, 1, 14)
        add_cyl(ops, (tx, 33.0, -48), 6.2, 2.0, 3, 14)
    # Grand causeway & Espada entry arch
    add_box(ops, (0, 0.12, -16), (16, 0.24, 48), 6)
    add_box(ops, (-7.5, 7.5, -34), (3.0, 15.0, 3.0), 1)
    add_box(ops, (7.5, 7.5, -34), (3.0, 15.0, 3.0), 1)
    add_box(ops, (0, 15.0, -34), (19.0, 2.5, 3.6), 1)
    add_box(ops, (0, 14.5, -32.1), (8.0, 1.2, 0.3), 4)

    # LANDMARK 2: Espada Pillar Duel Plaza (Center, x=0, z=12)
    add_cyl(ops, (0, 0.14, 12), 16.0, 0.28, 6, 24)
    for i in range(8):
        ang = i * (math.pi * 2.0 / 8.0)
        px = math.cos(ang) * 18.5
        pz = 12.0 + math.sin(ang) * 18.5
        h = 9.0 if i % 2 == 0 else 5.5
        add_cyl(ops, (px, h * 0.5, pz), 1.15, h, 1, 10)
        if i % 2 == 0:
            add_box(ops, (px, h + 0.4, pz), (0.9, 0.9, 0.9), 4)

    # LANDMARK 3: Quartz-Tree Menos Forest Rim & Shattered White Ruins
    rng = random.Random(2306)
    for _ in range(22):
        angle = rng.uniform(0.0, math.tau)
        rad = rng.uniform(34.0, 68.0)
        tx, tz = math.cos(angle) * rad, math.sin(angle) * rad
        if tz < -26 and abs(tx) < 42:
            continue
        if abs(tx) < 12 and tz > 20:
            continue
        th = rng.uniform(10.0, 20.0)
        add_cyl(ops, (tx, th * 0.5, tz), 0.75, th, 2, 7)
        for b in range(3):
            ba = b * 2.1 + rng.uniform(-0.3, 0.3)
            add_cyl(ops, (tx + math.cos(ba) * 2.0, th * 0.82, tz + math.sin(ba) * 2.0), 0.32, 4.8, 2, 6, 0.45, 0.0, ba)

    # Floating Crescent Moon high in the Hueco Mundo sky
    add_sphere(ops, (0, 56.0, -78.0), 11.0, 5, 16, (1.0, 1.0, 0.35))

    obj = build_mesh_from_ops("Hueco_Mundo", ops, mats)
    export_glb(obj, "Hueco_Mundo.glb")


# ==============================================================================
# 4. ICHIGO'S INNER WORLD (Surreal Skyscraper Realm & Zangetsu's Rain Spire)
# ==============================================================================
def build_inner_world():
    clear_scene()
    mats = [
        make_mat("GlassDeck", (0.48, 0.62, 0.78), 0.25, 0.35),    # 0
        make_mat("TowerSteel", (0.28, 0.34, 0.44), 0.42, 0.55),   # 1
        make_mat("TowerGlass", (0.58, 0.76, 0.92), 0.18, 0.40),   # 2
        make_mat("CloudFloor", (0.72, 0.80, 0.90), 0.82),         # 3
        make_mat("ZangetsuBlue", (0.22, 0.74, 1.0), 0.18, 0.1, (0.20, 0.72, 1.0), 1.5),   # 4
        make_mat("HollowCrimson", (0.86, 0.14, 0.20), 0.22, 0.1, (0.88, 0.14, 0.22), 1.4),# 5
        make_mat("ClockGold", (0.88, 0.76, 0.36), 0.35, 0.60),    # 6
    ]
    ops = []
    # Main surreal horizontal skyscraper facade platform (walkable at Y=0)
    add_box(ops, (0, -0.5, 0), (168, 1.0, 168), 3)
    add_box(ops, (0, 0.03, 0), (42, 0.08, 140), 0)          # Central Glass Skyscraper Runway
    add_box(ops, (0, 0.03, 0), (136, 0.08, 34), 0)          # Cross Mirror Skywalk

    # Glowing window-grid inlays along the glass plaza
    for z in range(-56, 58, 12):
        add_box(ops, (0, 0.08, z), (38, 0.03, 0.45), 1)
    for x in range(-56, 58, 12):
        add_box(ops, (x, 0.08, 0), (0.45, 0.03, 30), 1)

    # LANDMARK 1: Zangetsu's Rain Spire (North towering skyscraper monument, z=-46)
    add_box(ops, (0, 22.0, -48), (16, 44.0, 16), 1)
    add_box(ops, (0, 22.0, -39.8), (12, 38.0, 0.4), 2)
    add_box(ops, (0, 46.0, -48), (6, 8.0, 6), 4)            # Glowing azure reiatsu beacon

    # LANDMARK 2: Shattered Clocktower (West tilted spire, x=-44, z=-10)
    add_box(ops, (-44, 15.0, -10), (12, 30.0, 12), 1, rot_z=0.14)
    add_cyl(ops, (-37.8, 22.0, -10), 4.2, 0.8, 6, 16, rot_x=0.0, rot_y=math.pi * 0.5)

    # LANDMARK 3: Hollow Zangetsu's Crimson Obelisk (East tilted skyscraper, x=44, z=-10)
    add_box(ops, (44, 16.0, -10), (12, 32.0, 12), 1, rot_z=-0.16)
    add_box(ops, (38.0, 18.0, -10), (0.6, 24.0, 4.5), 5, rot_z=-0.16)

    # Surrounding surreal sideways & vertical skyscrapers framing the horizon
    towers = [
        (-52, 34, 14, 28, 14, 0.08),  (52, 34, 14, 30, 14, -0.09),
        (-54, -46, 16, 36, 16, 0.12), (54, -46, 16, 34, 16, -0.11),
        (-28, -56, 12, 24, 12, 0.05), (28, -56, 12, 26, 12, -0.06),
        (-34, 48, 14, 22, 14, -0.07), (34, 48, 14, 24, 14, 0.07),
    ]
    for tx, tz, tw, th, td, tilt in towers:
        add_box(ops, (tx, th * 0.5, tz), (tw, th, td), 1, rot_z=tilt)
        add_box(ops, (tx, th * 0.5, tz + td * 0.5 + 0.2), (tw * 0.72, th * 0.82, 0.3), 2, rot_z=tilt)

    # Floating Mirror Plaza pillars around center (x=0, z=12)
    for i in range(6):
        ang = i * (math.pi * 2.0 / 6.0)
        px, pz = math.cos(ang) * 16.5, 12.0 + math.sin(ang) * 16.5
        add_box(ops, (px, 3.8, pz), (1.6, 7.6, 1.6), 2)
        add_box(ops, (px, 7.9, pz), (1.8, 0.4, 1.8), 4 if i % 2 == 0 else 5)

    obj = build_mesh_from_ops("Ichigo_Inner_World", ops, mats)
    export_glb(obj, "Ichigo_Inner_World.glb")


if __name__ == "__main__":
    build_karakura_town()
    build_seireitei()
    build_hueco_mundo()
    build_inner_world()
