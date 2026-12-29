#!/usr/bin/env python3
"""
ANU V2.0 Expansion — 3 New Konoha-Scale Playable Story Maps
  1. Marineford_HQ    (One Piece: Frozen Bay, Moby Dick Bow, Oris Plaza, Execution Scaffold, Marine Fortress)
  2. Valley_of_the_End (Naruto: River Basin, Twin Waterfalls, Hashirama & Madara Cliff Monuments, Uchiha/Senju Shrines)
  3. Wano_Country     (One Piece/Crossover: Torii Sakura Avenue, Flower Capital, Dragon Bridge, Pagoda & Skull-Gate Summit)

Usage:
  python3 tools/build_story_maps_v2.py --textures-only
  blender --background --python tools/build_story_maps_v2.py
"""
import math
import os
import random
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "assets", "worlds", "anu_story_maps")
TEX_DIR = os.path.join(OUT_DIR, "textures")
os.makedirs(TEX_DIR, exist_ok=True)


def generate_textures():
    from PIL import Image, ImageDraw
    rng = random.Random(2027)

    def save_tex(name, img):
        p = os.path.join(TEX_DIR, f"{name}.png")
        img.save(p, "PNG", optimize=True)
        print("  [TEX]", p)

    # 1. Marineford Frozen Bay Ice (deep glacial blue-slate, never blows out to white)
    img = Image.new("RGB", (512, 512), (118, 158, 186))
    dr = ImageDraw.Draw(img)
    for _ in range(110):
        x0, y0 = rng.randint(0, 511), rng.randint(0, 511)
        x1, y1 = x0 + rng.randint(-95, 95), y0 + rng.randint(-95, 95)
        dr.line([(x0, y0), (x1, y1)], fill=(162, 198, 222), width=2)
    for _ in range(60):
        x0, y0 = rng.randint(0, 511), rng.randint(0, 511)
        x1, y1 = x0 + rng.randint(-70, 70), y0 + rng.randint(-70, 70)
        dr.line([(x0, y0), (x1, y1)], fill=(68, 102, 132), width=2)
    save_tex("marineford_ice", img)

    # 2. Marineford Fortress Stone (crisp dark-grout marine masonry)
    img = Image.new("RGB", (512, 512), (132, 138, 148))
    dr = ImageDraw.Draw(img)
    for row in range(16):
        y0 = row * 32
        off = (row % 2) * 32
        for col in range(-1, 9):
            x0 = col * 64 + off
            v = rng.randint(-12, 12)
            dr.rectangle([x0 + 2, y0 + 2, x0 + 62, y0 + 30], fill=(132 + v, 138 + v, 148 + v), outline=(72, 78, 88))
    save_tex("marineford_stone", img)

    # 3. Valley of the End Basalt Rock
    img = Image.new("RGB", (512, 512), (76, 82, 92))
    dr = ImageDraw.Draw(img)
    for row in range(20):
        y = row * 26
        v = rng.randint(-14, 14)
        dr.rectangle([0, y, 512, y + 26], fill=(76 + v, 82 + v, 92 + v))
    for _ in range(1200):
        px, py = rng.randint(0, 511), rng.randint(0, 511)
        v = rng.randint(52, 118)
        dr.point((px, py), fill=(v, v + 4, v + 8))
    save_tex("valley_basalt", img)

    # 4. Valley Waterfall Foam
    img = Image.new("RGB", (512, 512), (72, 168, 232))
    dr = ImageDraw.Draw(img)
    for x in range(0, 512, 12):
        v = rng.randint(-18, 28)
        dr.rectangle([x, 0, x + 8, 512], fill=(min(255, 110 + v), min(255, 198 + v), 248))
    save_tex("valley_waterfall", img)

    # 5. Wano Sakura Cobble & Petals
    img = Image.new("RGB", (512, 512), (168, 158, 152))
    dr = ImageDraw.Draw(img)
    for row in range(16):
        y0 = row * 32
        for col in range(8):
            x0 = col * 64 + (row % 2) * 32
            v = rng.randint(-10, 10)
            dr.rectangle([x0 + 2, y0 + 2, x0 + 62, y0 + 30], fill=(168 + v, 158 + v, 152 + v), outline=(114, 106, 102))
    for _ in range(160):
        px, py = rng.randint(0, 505), rng.randint(0, 505)
        dr.ellipse([px, py, px + 7, py + 5], fill=(246, 162, 194))
    save_tex("wano_cobble", img)

    # 6. Wano Lacquer Roof Tiles
    img = Image.new("RGB", (512, 512), (38, 64, 96))
    dr = ImageDraw.Draw(img)
    for row in range(16):
        y = row * 32
        dr.rectangle([0, y, 512, y + 4], fill=(20, 34, 54))
        for col in range(16):
            x = col * 32 + (row % 2) * 16
            v = rng.randint(-10, 10)
            dr.rectangle([x + 1, y + 4, x + 30, y + 31], fill=(38 + v, 66 + v, 98 + v))
    save_tex("wano_roof", img)

    print("V2 Stage 1 complete: 6 tiled textures generated.")


def build_worlds_in_blender():
    import bpy
    import bmesh
    from mathutils import Matrix

    def clear_scene():
        bpy.ops.wm.read_factory_settings(use_empty=True)

    mat_cache = {}

    def get_mat(name, color=(0.8, 0.8, 0.8), roughness=0.82, metallic=0.0, tex_name=None, emit=0.0):
        if name in mat_cache:
            return mat_cache[name]
        mat = bpy.data.materials.new(name=name)
        mat.use_nodes = True
        nt = mat.node_tree
        bsdf = nt.nodes.get("Principled BSDF")
        bsdf.inputs["Roughness"].default_value = roughness
        bsdf.inputs["Metallic"].default_value = metallic
        if emit > 0.0:
            bsdf.inputs["Emission Color"].default_value = (color[0], color[1], color[2], 1.0)
            bsdf.inputs["Emission Strength"].default_value = emit
        if tex_name:
            tpath = os.path.join(TEX_DIR, f"{tex_name}.png")
            if os.path.exists(tpath):
                img = bpy.data.images.load(tpath, check_existing=True)
                img.pack()
                tex = nt.nodes.new("ShaderNodeTexImage")
                tex.image = img
                nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
            else:
                bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
        else:
            bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
        mat_cache[name] = mat
        return mat

    class WorldAssembler:
        def __init__(self, world_name):
            self.world_name = world_name
            self.objs = []

        def _box_uv(self, bm, uv_scale=0.12):
            uv_layer = bm.loops.layers.uv.verify()
            for face in bm.faces:
                n = face.normal
                ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
                for loop in face.loops:
                    co = loop.vert.co
                    if az >= ax and az >= ay:
                        u, v = co.x * uv_scale, co.y * uv_scale
                    elif ax >= ay:
                        u, v = co.y * uv_scale, co.z * uv_scale
                    else:
                        u, v = co.x * uv_scale, co.z * uv_scale
                    loop[uv_layer].uv = (u, v)

        def _commit(self, name, bm, mat, uv_scale=0.12):
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            self._box_uv(bm, uv_scale)
            mesh = bpy.data.meshes.new(name)
            bm.to_mesh(mesh)
            bm.free()
            obj = bpy.data.objects.new(name, mesh)
            obj.data.materials.append(mat)
            bpy.context.collection.objects.link(obj)
            self.objs.append(obj)
            return obj

        def add_box(self, cx, cy, cz, sx, sy, sz, mat, rot_z=0.0, uv_scale=0.12):
            bm = bmesh.new()
            bmesh.ops.create_cube(bm, size=1.0)
            bmesh.ops.scale(bm, vec=(sx, sz, sy), verts=bm.verts)
            if abs(rot_z) > 1e-4:
                bmesh.ops.rotate(bm, matrix=Matrix.Rotation(rot_z, 3, 'Z'), verts=bm.verts)
            bmesh.ops.translate(bm, vec=(cx, -cz, cy), verts=bm.verts)
            return self._commit("Box", bm, mat, uv_scale)

        def add_cyl(self, cx, cy, cz, r_bot, r_top, h, segs, mat, uv_scale=0.12):
            bm = bmesh.new()
            bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=r_bot, radius2=r_top, depth=h)
            bmesh.ops.translate(bm, vec=(cx, -cz, cy), verts=bm.verts)
            return self._commit("Cyl", bm, mat, uv_scale)

        def add_dome(self, cx, cy, cz, r, mat, segs=12, rings=6, squash_y=1.0, uv_scale=0.12):
            bm = bmesh.new()
            bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=r)
            for v in bm.verts:
                if v.co.z < 0.0: v.co.z = 0.0
                v.co.z *= squash_y
            bmesh.ops.translate(bm, vec=(cx, -cz, cy), verts=bm.verts)
            return self._commit("Dome", bm, mat, uv_scale)

        def add_stairs(self, cx, y0, y1, z0, z1, width, steps, mat, axis="z"):
            dy = (y1 - y0) / float(steps)
            for i in range(steps):
                t0 = float(i) / float(steps)
                t1 = float(i + 1) / float(steps)
                top_y = y0 + dy * (i + 1)
                step_h = max(0.35, top_y - min(y0, y1) + 0.35)
                mid_y = top_y - step_h * 0.5
                if axis == "z":
                    sz = abs(z1 - z0) / float(steps) + 0.08
                    cz = z0 + (z1 - z0) * ((t0 + t1) * 0.5)
                    self.add_box(cx, mid_y, cz, width, step_h, sz, mat)
                else:
                    sx = abs(z1 - z0) / float(steps) + 0.08
                    px = z0 + (z1 - z0) * ((t0 + t1) * 0.5)
                    self.add_box(px, mid_y, cx, sx, step_h, width, mat)

        def add_torii(self, cx, base_y, cz, span, h, mat_red, mat_dark):
            self.add_cyl(cx - span * 0.5, base_y + h * 0.5, cz, 0.48, 0.40, h, 8, mat_red)
            self.add_cyl(cx + span * 0.5, base_y + h * 0.5, cz, 0.48, 0.40, h, 8, mat_red)
            self.add_box(cx, base_y + h - 0.8, cz, span + 2.8, 0.7, 0.9, mat_red)
            self.add_box(cx, base_y + h + 0.4, cz, span + 4.0, 0.9, 1.3, mat_dark)

        def export_glb(self, out_path):
            bpy.ops.object.select_all(action='DESELECT')
            for o in self.objs: o.select_set(True)
            bpy.context.view_layer.objects.active = self.objs[0]
            bpy.ops.object.join()
            root_obj = bpy.context.view_layer.objects.active
            root_obj.name = f"{self.world_name}_WorldMesh"
            tri_count = sum(len(p.vertices) - 2 for p in root_obj.data.polygons)
            bpy.ops.export_scene.gltf(
                filepath=out_path, export_format='GLB', use_selection=True,
                export_apply=True, export_texcoords=True, export_normals=True,
                export_materials='EXPORT', export_yup=True
            )
            kb = os.path.getsize(out_path) / 1024.0
            print(f"  [GLB] {self.world_name}: {tri_count} tris, {len(root_obj.data.materials)} mats, {kb:.1f} KB")
            return tri_count

    # ==========================================================================
    # V2 MAP 1: MARINEFORD HQ — PARAMOUNT WAR BATTLEFIELD (ONE PIECE)
    # ==========================================================================
    def build_marineford():
        clear_scene(); mat_cache.clear()
        w = WorldAssembler("Marineford_HQ")
        m_ice = get_mat("MFIce", (0.76, 0.90, 0.98), 0.32, 0.05, "marineford_ice")
        m_stone = get_mat("MFStone", (0.72, 0.74, 0.78), 0.84, 0.0, "marineford_stone")
        m_wall = get_mat("MFWall", (0.88, 0.89, 0.92), 0.72, 0.0, "enies_marble")
        m_roof = get_mat("MFRoof", (0.16, 0.34, 0.62), 0.65, 0.0, "wano_roof")
        m_wood = get_mat("MFWood", (0.50, 0.34, 0.20), 0.86, 0.0, "wood_planks")
        m_gold = get_mat("MFGold", (0.90, 0.74, 0.22), 0.35, 0.55)
        m_lava = get_mat("MFMagma", (0.98, 0.32, 0.10), 0.28, 0.0, emit=1.6)

        # 1. Frozen Crescent Bay (z = +36..+78, Y = 0.0)
        w.add_box(0, -1.0, 56, 152, 2.0, 44, m_ice)
        # Moby Dick Pirate Ship Bow docked on west bay
        w.add_box(-36, 2.6, 62, 16, 5.2, 26, m_wood)
        w.add_dome(-36, 6.2, 52, 6.5, m_wall, segs=10, rings=5, squash_y=0.7)
        w.add_cyl(-36, 12.0, 62, 0.8, 0.6, 18.0, 8, m_wood)
        # Magma-cracked battlefield embers
        for mx, mz in [(-18, 44), (20, 48), (12, 34)]:
            w.add_cyl(mx, 0.15, mz, 3.2, 2.8, 0.3, 10, m_lava)

        # 2. Oris Plaza Siege Ramp & Courtyard (z = -38..+36, Y = 1.6)
        w.add_stairs(0, 0.0, 1.6, 38, 32, 24, 6, m_stone, "z")
        w.add_stairs(-36, 0.0, 1.6, 38, 32, 14, 6, m_stone, "z")
        w.add_stairs(36, 0.0, 1.6, 38, 32, 14, 6, m_stone, "z")
        w.add_box(0, -0.4, -2, 144, 4.0, 74, m_stone)
        # Curved Harbor Flanking Siege Walls & Watchtowers
        for sx in (-64, 64):
            w.add_box(sx, 7.6, 10, 14, 12, 58, m_wall)
            w.add_box(sx, 14.2, 10, 16, 1.6, 60, m_roof)
            w.add_box(sx * 0.82, 9.6, 36, 12, 16, 12, m_wall)
            w.add_dome(sx * 0.82, 17.6, 36, 7.5, m_roof, segs=10, rings=5, squash_y=0.65)
        # Tactical Siege Barricades in Oris Plaza
        for bx, bz in [(-24, 14), (24, 14), (-28, -8), (28, -8)]:
            w.add_box(bx, 3.2, bz, 10, 3.2, 2.2, m_stone)

        # 3. Iconic Elevated Execution Scaffold (z = -24..-6, Y = 4.4)
        w.add_box(0, 2.2, -16, 22, 4.4, 16, m_wood)
        w.add_stairs(0, 1.6, 4.4, -2, -8, 12, 8, m_wood, "z")
        w.add_stairs(-16, 1.6, 4.4, -18, -11, 8, 8, m_wood, "x")
        w.add_stairs(-16, 1.6, 4.4, 18, 11, 8, 8, m_wood, "x")
        for sx in (-9, 9):
            w.add_cyl(sx, 7.6, -22, 0.55, 0.45, 6.4, 6, m_wood)
        w.add_box(0, 10.6, -22, 20, 1.2, 2.4, m_roof)

        # 4. Grand Marineford Fortress Pagoda (z = -76..-40, Y = 3.2)
        w.add_stairs(0, 1.6, 3.2, -38, -44, 24, 6, m_stone, "z")
        w.add_box(0, 1.2, -58, 120, 4.0, 34, m_stone)
        # Towering 3-tier Marine HQ Castle behind courtyard
        w.add_box(0, 14.0, -72, 44, 22, 18, m_wall)
        w.add_box(0, 25.8, -72, 48, 2.2, 22, m_roof)
        w.add_box(0, 33.0, -72, 28, 14, 14, m_wall)
        w.add_box(0, 40.8, -72, 32, 2.0, 18, m_roof)
        w.add_box(0, 46.5, -72, 14, 10, 10, m_wall)
        w.add_box(0, 52.0, -72, 18, 1.6, 14, m_gold)
        # Marine Emblem Plaque
        w.add_box(0, 18.0, -62.6, 16, 6, 0.8, m_roof)
        w.add_box(0, 18.0, -62.2, 12, 3.5, 0.6, m_gold)

        # V21 Marineford Architectural Overhaul: Fortress battlements, coastal cannons,
        # Marine Justice banners, dark-iron fortress windows & glacial ice ridges
        m_iron_mf = get_mat("MarineIron", (0.20, 0.22, 0.26), 0.52, 0.65)
        m_banner_mf = get_mat("MarineBanner", (0.14, 0.30, 0.58), 0.74)
        for sx in (-64, 64):
            # Crenelated wall battlements & coastal battery cannons
            for cz in (-14, -2, 10, 22, 34):
                w.add_box(sx * 0.89, 15.8, cz, 2.2, 1.8, 3.2, m_stone)
                w.add_cyl(sx * 0.84, 15.2, cz + 4.0, 0.48, 0.62, 3.2, 8, m_iron_mf)
        # Dark recessed window bays on Marine HQ castle tiers for strong architectural contrast
        for wx in (-14, -7, 0, 7, 14):
            w.add_box(wx, 12.0, -62.8, 2.6, 4.4, 0.6, m_iron_mf)
        for wx in (-8, 0, 8):
            w.add_box(wx, 33.0, -64.8, 2.4, 4.0, 0.6, m_iron_mf)
        # Tall Marine Justice banners flanking Oris Plaza & the Execution Scaffold
        for sx in (-16, 16):
            for bz in (24, 4, -30, -48):
                by = 3.2 if bz <= -44 else 1.6
                w.add_cyl(sx, by + 3.6, bz, 0.12, 0.15, 7.2, 6, m_iron_mf)
                w.add_box(sx, by + 5.8, bz + 0.16, 2.0, 2.8, 0.14, m_banner_mf)
                w.add_box(sx, by + 5.8, bz + 0.26, 1.1, 1.2, 0.12, m_gold)
        # Sculpted glacial ice ridges framing the outer Frozen Bay (clear of spawn)
        for ix, iz, ih in [(-48, 46, 5.2), (48, 48, 5.6), (-52, 68, 4.4), (50, 68, 4.8)]:
            w.add_cyl(ix, ih * 0.5, iz, 0.6, 4.2, ih, 6, m_ice)

        return w.export_glb(os.path.join(OUT_DIR, "Marineford_HQ.glb"))

    # ==========================================================================
    # V2 MAP 2: VALLEY OF THE END (NARUTO)
    # ==========================================================================
    def build_valley_of_the_end():
        clear_scene(); mat_cache.clear()
        w = WorldAssembler("Valley_of_the_End")
        m_rock = get_mat("ValleyRock", (0.34, 0.36, 0.40), 0.90, 0.0, "valley_basalt")
        m_stone = get_mat("ValleyStone", (0.62, 0.60, 0.56), 0.85, 0.0, "enies_cobble")
        m_water = get_mat("ValleyWater", (0.14, 0.56, 0.84), 0.22, 0.05)
        m_fall = get_mat("ValleyFall", (0.52, 0.82, 0.98), 0.25, 0.0, "valley_waterfall", emit=0.35)
        m_wood = get_mat("ValleyWood", (0.48, 0.32, 0.18), 0.86, 0.0, "wood_planks")
        m_leaf = get_mat("ValleyForest", (0.16, 0.46, 0.22), 0.85)
        m_gold = get_mat("ValleyGold", (0.90, 0.72, 0.22), 0.38, 0.45)
        m_uchiha = get_mat("UchihaRed", (0.82, 0.16, 0.18), 0.70)

        # River surface (below water_y = -1.2)
        w.add_box(0, -2.2, 0, 220, 0.4, 220, m_water)

        # 1. Southern Riverside Landing & Wooden Bridge (z = +46..+76, Y = 0.0)
        w.add_box(0, -1.0, 62, 118, 2.0, 28, m_stone)
        w.add_box(0, -0.5, 42, 18, 1.0, 18, m_wood)

        # 2. Central Waterfall Battle Island & Stepping Bridges (z = -56..+36, Y = 0.4)
        w.add_cyl(0, -0.6, 12, 20.0, 20.5, 2.0, 16, m_stone)
        w.add_box(0, -0.4, -18, 16, 1.6, 44, m_stone)
        w.add_cyl(0, -0.6, -46, 22.0, 22.5, 2.0, 18, m_stone)
        # Wide stone bridges connecting central island to West (Hashirama) & East (Madara) cliffs
        w.add_box(-28, -0.4, 12, 24, 1.6, 12, m_stone)
        w.add_box(28, -0.4, 12, 24, 1.6, 12, m_stone)
        w.add_box(-28, -0.4, -46, 24, 1.6, 12, m_stone)
        w.add_box(28, -0.4, -46, 24, 1.6, 12, m_stone)

        # 3. Western Hashirama Cliff Terrace & Colossal Statue (x = -76..-36, Y = 2.8)
        w.add_stairs(12, 0.4, 2.8, -34, -42, 12, 7, m_stone, "x")
        w.add_stairs(-46, 0.4, 2.8, -34, -42, 12, 7, m_stone, "x")
        w.add_box(-58, 0.8, -16, 36, 4.0, 88, m_rock)
        # Hashirama Colossal Statue Silhouette overlooking the waterfall
        w.add_box(-56, 15.0, -28, 14, 24, 14, m_rock)
        w.add_dome(-56, 28.0, -28, 6.2, m_rock, segs=10, rings=5)
        w.add_box(-46, 17.0, -28, 10, 4.5, 5.0, m_rock)
        # Senju Wood Shrine
        w.add_cyl(-56, 5.0, 10, 4.5, 4.0, 4.2, 8, m_wood)
        w.add_dome(-56, 7.2, 10, 5.2, m_leaf, segs=10, rings=5, squash_y=0.7)

        # 4. Eastern Madara Cliff Terrace & Colossal Statue (x = +36..+76, Y = 2.8)
        w.add_stairs(12, 0.4, 2.8, 34, 42, 12, 7, m_stone, "x")
        w.add_stairs(-46, 0.4, 2.8, 34, 42, 12, 7, m_stone, "x")
        w.add_box(58, 0.8, -16, 36, 4.0, 88, m_rock)
        # Madara Colossal Statue Silhouette facing Hashirama
        w.add_box(56, 15.0, -28, 14, 24, 14, m_rock)
        w.add_dome(56, 28.0, -28, 6.5, m_rock, segs=10, rings=5)
        w.add_box(46, 17.0, -28, 10, 4.5, 5.0, m_rock)
        # Uchiha Stone Tablet Shrine
        w.add_box(56, 5.4, 10, 6.0, 5.2, 2.0, m_rock)
        w.add_box(56, 6.0, 8.9, 3.6, 3.2, 0.4, m_uchiha)

        # 5. Monumental Northern Cliff & Twin Waterfalls (z = -74..-68)
        w.add_box(0, 18.0, -76, 156, 38, 16, m_rock)
        w.add_box(-16, 16.0, -67.6, 18, 34, 1.2, m_fall)
        w.add_box(16, 16.0, -67.6, 18, 34, 1.2, m_fall)
        # Pine trees along cliff rims
        for tx, tz in [(-64, 26), (-64, -6), (64, 26), (64, -6), (-44, 58), (44, 58)]:
            y_b = 2.8 if abs(tx) > 50 else 0.0
            w.add_cyl(tx, y_b + 2.2, tz, 0.45, 0.25, 4.4, 6, m_wood)
            w.add_dome(tx, y_b + 4.2, tz, 2.8, m_leaf, segs=8, rings=4, squash_y=1.1)

        return w.export_glb(os.path.join(OUT_DIR, "Valley_of_the_End.glb"))

    # ==========================================================================
    # V2 MAP 3: WANO COUNTRY — FLOWER CAPITAL & ONIGASHIMA SUMMIT
    # ==========================================================================
    def build_wano_country():
        clear_scene(); mat_cache.clear()
        w = WorldAssembler("Wano_Country")
        m_cobble = get_mat("WanoCobble", (0.72, 0.68, 0.66), 0.84, 0.0, "wano_cobble")
        m_roof = get_mat("WanoRoof", (0.18, 0.30, 0.46), 0.64, 0.0, "wano_roof")
        m_wall = get_mat("WanoPlaster", (0.94, 0.90, 0.84), 0.78, 0.0, "enies_marble")
        m_red = get_mat("WanoTorii", (0.84, 0.16, 0.16), 0.62)
        m_dark = get_mat("WanoDark", (0.16, 0.16, 0.20), 0.70)
        m_sakura = get_mat("WanoSakura", (0.98, 0.64, 0.78), 0.78)
        m_wood = get_mat("WanoWood", (0.48, 0.30, 0.18), 0.86, 0.0, "wood_planks")
        m_gold = get_mat("WanoGold", (0.92, 0.74, 0.22), 0.35, 0.55)
        m_water = get_mat("WanoMoat", (0.12, 0.46, 0.68), 0.25)

        # Moat water below bridges
        w.add_box(0, -2.5, 0, 240, 0.4, 240, m_water)

        # 1. Kuri Torii Avenue & Sakura Promenade (z = +44..+78, Y = 0.0)
        w.add_box(0, -1.0, 60, 128, 2.0, 34, m_cobble)
        for tz in (70, 58, 46):
            w.add_torii(0, 0.0, tz, 11.0, 9.0, m_red, m_dark)
        for sx in (-20, 20):
            for tz in (66, 52):
                w.add_cyl(sx, 2.2, tz, 0.45, 0.28, 4.4, 6, m_wood)
                w.add_dome(sx, 4.4, tz, 3.4, m_sakura, segs=8, rings=4, squash_y=0.72)

        # 2. Flower Capital Terraced Castle Town (z = +4..+44, Y = 1.6)
        w.add_stairs(0, 0.0, 1.6, 46, 40, 22, 6, m_cobble, "z")
        w.add_box(0, -0.4, 22, 136, 4.0, 38, m_cobble)
        # Flanking Edo-style merchant houses & stealth alleys
        for sx in (-38, 38):
            for mz in (32, 14):
                w.add_box(sx, 6.2, mz, 16, 9.2, 12, m_wall)
                w.add_box(sx, 11.4, mz, 19, 1.6, 15, m_roof)
                w.add_box(sx, 15.2, mz, 11, 6.0, 8, m_wall)
                w.add_box(sx, 18.8, mz, 14, 1.4, 11, m_roof)
        # Raised East & West Tea-House Watch Terraces
        for sx in (-54, 54):
            w.add_box(sx, 2.6, 22, 14, 2.0, 28, m_wood)
            w.add_stairs(22, 1.6, 3.6, sx * 0.78, sx * 0.87, 10, 6, m_wood, "x")

        # 3. Vermilion Dragon Bridge over Koi Moat (z = -34..+4, Y = 2.0)
        w.add_stairs(0, 1.6, 2.0, 4, 0, 16, 3, m_red, "z")
        w.add_box(0, 1.2, -16, 16, 1.6, 34, m_wood)
        for sx in (-7.6, 7.6):
            w.add_box(sx, 2.8, -16, 0.7, 1.4, 34, m_red)
        w.add_torii(0, 2.0, -16, 12.0, 9.5, m_red, m_gold)

        # 4. Shogun's Pagoda & Onigashima Skull-Gate Summit (z = -78..-34, Y = 3.2)
        w.add_stairs(0, 2.0, 3.2, -33, -38, 18, 5, m_cobble, "z")
        w.add_box(0, 1.2, -56, 112, 4.0, 40, m_cobble)
        # Grand 4-Tier Shogun Pagoda
        w.add_box(0, 12.0, -72, 34, 18, 16, m_wall)
        w.add_box(0, 21.8, -72, 40, 2.0, 20, m_roof)
        w.add_box(0, 28.0, -72, 24, 11, 12, m_wall)
        w.add_box(0, 34.2, -72, 30, 1.8, 16, m_roof)
        w.add_box(0, 39.0, -72, 14, 8, 9, m_wall)
        w.add_box(0, 43.8, -72, 18, 1.6, 12, m_gold)
        # Iconic Onigashima Giant Horns flanking the Summit Boss Ring
        for sx in (-28, 28):
            w.add_cyl(sx, 11.0, -58, 3.2, 0.8, 18.0, 8, m_wall)
            w.add_cyl(sx * 0.65, 5.2, -44, 0.45, 0.28, 4.4, 6, m_wood)
            w.add_dome(sx * 0.65, 7.4, -44, 3.2, m_sakura, segs=8, rings=4, squash_y=0.72)

        # V21 Wano Country Japanese Architecture Overhaul: Curved pagoda ridge finials,
        # dark timber framing, Edo market stalls with noren curtains, stone & hanging lanterns,
        # and extra Flower Capital sakura groves
        m_lantern = get_mat("WanoLantern", (0.95, 0.62, 0.24), 0.35, emit=0.75)
        m_noren = get_mat("WanoNoren", (0.68, 0.16, 0.20), 0.78)
        m_bamboo = get_mat("WanoBamboo", (0.20, 0.44, 0.18), 0.74)
        # Golden shachihoko finials & stepped eave trims on the Shogun Pagoda
        w.add_box(0, 46.2, -72, 10, 3.2, 6, m_roof)
        w.add_cyl(0, 49.4, -72, 0.25, 0.65, 4.2, 8, m_gold)
        for sx in (-16, 16):
            w.add_box(sx, 23.2, -72, 2.2, 1.4, 21.5, m_gold)
        # Edo Merchant Street Stalls with crimson noren banners & timber frames
        for sx in (-21, 21):
            for mz in (34, 22, 10):
                w.add_box(sx, 3.6, mz, 5.4, 3.8, 4.6, m_wood)
                w.add_box(sx, 5.8, mz, 6.6, 0.8, 5.8, m_roof)
                w.add_box(sx * 0.85, 4.2, mz, 0.18, 1.6, 3.8, m_noren)
        # Stone & Paper Lantern Posts lining Sakura Promenade, Dragon Bridge & Summit
        for sx in (-9.5, 9.5):
            for lz in (68, 56, 36, 20, 8, -42, -56):
                ly = 0.0 if lz >= 46 else (1.6 if lz >= 6 else 3.2)
                w.add_cyl(sx, ly + 1.4, lz, 0.24, 0.34, 2.8, 6, m_dark)
                w.add_box(sx, ly + 3.0, lz, 0.65, 0.85, 0.65, m_lantern)
                w.add_box(sx, ly + 3.55, lz, 1.05, 0.25, 1.05, m_roof)
        # Additional Flower Capital Sakura & Bamboo Groves framing outer avenues
        for gx, gz, gy in [
            (-30, 58, 0.0), (30, 58, 0.0), (-26, 28, 1.6), (26, 28, 1.6),
            (-42, -52, 3.2), (42, -52, 3.2), (-36, -64, 3.2), (36, -64, 3.2),
        ]:
            w.add_cyl(gx, gy + 2.4, gz, 0.48, 0.32, 4.8, 6, m_wood)
            w.add_dome(gx, gy + 5.0, gz, 3.8, m_sakura, segs=8, rings=4, squash_y=0.68)
            w.add_cyl(gx + 2.4, gy + 2.6, gz + 1.4, 0.14, 0.16, 5.2, 6, m_bamboo)

        return w.export_glb(os.path.join(OUT_DIR, "Wano_Country.glb"))

    print("=== V2 Stage 2: Building 3 New Konoha-Scale Story Worlds ===")
    t1 = build_marineford()
    t2 = build_valley_of_the_end()
    t3 = build_wano_country()
    print(f"V2 Stage 2 complete: Marineford={t1}, Valley={t2}, Wano={t3}")


if __name__ == "__main__":
    if "--textures-only" in sys.argv:
        generate_textures()
    else:
        build_worlds_in_blender()
