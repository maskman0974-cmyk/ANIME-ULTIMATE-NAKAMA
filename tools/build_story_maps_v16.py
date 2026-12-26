#!/usr/bin/env python3
"""
ANU v16 Story Expansion — Large Konoha-Scale 3D Map Builder
Builds 3 distinct, multi-district anime worlds (~176m x 176m, matching Konoha scale):
  1. Enies_Lobby       (One Piece: Sea-Train Pier, Judicial Gate, Courthouse, Bridge of Hesitation, Tower of Law)
  2. Sunagakure        (Naruto: Canyon Gate, Windmill Market, Kazekage Spire, Sand Gourd Shrine, Akatsuki Gorge)
  3. Cell_Games_Plateau (DBZ: Capsule Forward Base, Gravity Crater, Lookout Overlook, Ancient Rift Shrine, Cell Games Ring)

Two-stage execution (system python3 has PIL; Blender 4.0.2 builds & exports GLBs):
  python3 tools/build_story_maps_v16.py --textures-only
  blender --background --python tools/build_story_maps_v16.py
"""
import math
import os
import random
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "assets", "worlds", "anu_story_maps")
TEX_DIR = os.path.join(OUT_DIR, "textures")
os.makedirs(TEX_DIR, exist_ok=True)


# ==============================================================================
# STAGE 1: CRISP TILED PBR ALBEDO TEXTURES (512x512 PNG — MOBILE FRIENDLY)
# ==============================================================================
def generate_textures():
    from PIL import Image, ImageDraw
    rng = random.Random(2026)

    def save_tex(name, img):
        p = os.path.join(TEX_DIR, f"{name}.png")
        img.save(p, "PNG", optimize=True)
        print("  [TEX]", p)

    # 1. Enies stone cobble (calibrated mid-value for Android GLES3 contrast)
    img = Image.new("RGB", (512, 512), (138, 134, 126))
    dr = ImageDraw.Draw(img)
    for row in range(16):
        y0 = row * 32
        off = (row % 2) * 32
        for col in range(-1, 9):
            x0 = col * 64 + off
            v = rng.randint(-14, 14)
            c = (max(0, min(255, 142 + v)), max(0, min(255, 138 + v)), max(0, min(255, 130 + v)))
            dr.rectangle([x0 + 2, y0 + 2, x0 + 62, y0 + 30], fill=c, outline=(78, 76, 72))
    save_tex("enies_cobble", img)

    # 2. Enies marble wall / courthouse limestone (warm stone, never clips pure white)
    img = Image.new("RGB", (512, 512), (168, 162, 152))
    dr = ImageDraw.Draw(img)
    for y in range(0, 512, 64):
        dr.line([(0, y), (512, y)], fill=(112, 108, 100), width=4)
    for x in range(0, 512, 128):
        dr.line([(x, 0), (x, 512)], fill=(122, 118, 110), width=3)
    for _ in range(1100):
        px, py = rng.randint(0, 511), rng.randint(0, 511)
        v = rng.randint(146, 182)
        dr.point((px, py), fill=(v, v - 3, v - 8))
    save_tex("enies_marble", img)

    # 3. Enies crimson roof tiles
    img = Image.new("RGB", (512, 512), (138, 42, 46))
    dr = ImageDraw.Draw(img)
    for row in range(16):
        y = row * 32
        dr.rectangle([0, y, 512, y + 4], fill=(92, 24, 28))
        for col in range(16):
            x = col * 32 + (row % 2) * 16
            v = rng.randint(-12, 12)
            dr.rectangle([x + 1, y + 4, x + 30, y + 31], fill=(144 + v, 44 + v // 2, 48 + v // 2))
    save_tex("enies_roof", img)

    # 4. Wood planks (pier, train dock, market awnings)
    img = Image.new("RGB", (512, 512), (124, 84, 52))
    dr = ImageDraw.Draw(img)
    for row in range(12):
        y0 = int(row * 512 / 12)
        y1 = int((row + 1) * 512 / 12)
        v = rng.randint(-14, 14)
        dr.rectangle([0, y0, 512, y1 - 2], fill=(126 + v, 86 + v // 2, 52 + v // 3))
        dr.line([(0, y1 - 1), (512, y1 - 1)], fill=(64, 40, 24), width=2)
    save_tex("wood_planks", img)

    # 5. Sunagakure desert sand ground
    img = Image.new("RGB", (512, 512), (218, 178, 120))
    dr = ImageDraw.Draw(img)
    for y in range(0, 512, 8):
        wave = int(12 * math.sin(y * 0.08))
        dr.line([(0, y), (512, y)], fill=(214 + wave // 2, 172 + wave // 2, 114 + wave // 3), width=4)
    for _ in range(1800):
        px, py = rng.randint(0, 511), rng.randint(0, 511)
        v = rng.randint(-16, 16)
        dr.point((px, py), fill=(216 + v, 174 + v, 116 + v))
    save_tex("suna_sand", img)

    # 6. Sunagakure sandstone masonry
    img = Image.new("RGB", (512, 512), (196, 146, 94))
    dr = ImageDraw.Draw(img)
    for row in range(12):
        y0 = int(row * 512 / 12)
        y1 = int((row + 1) * 512 / 12)
        off = (row % 2) * 42
        for col in range(-1, 8):
            x0 = col * 84 + off
            v = rng.randint(-14, 14)
            dr.rectangle([x0 + 2, y0 + 2, x0 + 82, y1 - 2], fill=(198 + v, 148 + v, 96 + v // 2), outline=(146, 102, 62))
    save_tex("suna_stone", img)

    # 7. Sunagakure red canyon cliff
    img = Image.new("RGB", (512, 512), (156, 86, 56))
    dr = ImageDraw.Draw(img)
    for row in range(24):
        y = row * 22
        v = rng.randint(-20, 20)
        dr.rectangle([0, y, 512, y + 22], fill=(max(60, min(230, 158 + v)), max(40, min(180, 88 + v // 2)), max(30, min(140, 56 + v // 3))))
    save_tex("suna_cliff", img)

    # 8. Cell Plateau arid rock & grass floor
    img = Image.new("RGB", (512, 512), (164, 138, 98))
    dr = ImageDraw.Draw(img)
    for _ in range(2400):
        px, py = rng.randint(0, 511), rng.randint(0, 511)
        if rng.random() < 0.25:
            dr.rectangle([px, py, px + 4, py + 4], fill=(116, 132, 74))
        else:
            v = rng.randint(-18, 18)
            dr.rectangle([px, py, px + 3, py + 3], fill=(164 + v, 138 + v, 98 + v))
    save_tex("cell_plateau_ground", img)

    # 9. Cell Games crisp white tournament tiles
    img = Image.new("RGB", (512, 512), (242, 244, 248))
    dr = ImageDraw.Draw(img)
    for row in range(8):
        for col in range(8):
            x0, y0 = col * 64, row * 64
            v = rng.randint(-6, 4)
            dr.rectangle([x0 + 2, y0 + 2, x0 + 62, y0 + 62], fill=(242 + v, 244 + v, 248 + v), outline=(148, 156, 168))
    save_tex("cell_ring_tiles", img)

    # 10. Capsule Corp tech metal
    img = Image.new("RGB", (512, 512), (222, 232, 242))
    dr = ImageDraw.Draw(img)
    for y in range(0, 512, 128):
        dr.line([(0, y), (512, y)], fill=(120, 148, 182), width=4)
    for x in range(0, 512, 128):
        dr.line([(x, 0), (x, 512)], fill=(140, 166, 196), width=3)
    dr.rectangle([0, 236, 512, 276], fill=(38, 118, 206))
    save_tex("capsule_metal", img)

    # 11. Rift ancient obsidian stone
    img = Image.new("RGB", (512, 512), (56, 48, 78))
    dr = ImageDraw.Draw(img)
    for row in range(8):
        y = row * 64
        dr.line([(0, y), (512, y)], fill=(132, 78, 214), width=3)
    for col in range(8):
        x = col * 64
        dr.line([(x, 0), (x, 512)], fill=(86, 68, 128), width=2)
    save_tex("rift_obsidian", img)

    print("Stage 1 complete: 11 tiled world textures generated.")


# ==============================================================================
# STAGE 2: BLENDER 4.0.2 KONOHA-SCALE WORLD GEOMETRY & GLB EXPORT
# ==============================================================================
def build_worlds_in_blender():
    import bpy
    import bmesh
    from mathutils import Matrix, Vector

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
        """Builds clean box-UV-mapped architecture & terrain into a unified mesh per world."""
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
            """Godot coords (x, y_up, z) -> Blender (x, -z, y_up)."""
            bm = bmesh.new()
            bmesh.ops.create_cube(bm, size=1.0)
            bmesh.ops.scale(bm, vec=(sx, sz, sy), verts=bm.verts)
            if abs(rot_z) > 1e-4:
                bmesh.ops.rotate(bm, matrix=Matrix.Rotation(rot_z, 3, 'Z'), verts=bm.verts)
            bmesh.ops.translate(bm, vec=(cx, -cz, cy), verts=bm.verts)
            return self._commit("Box", bm, mat, uv_scale)

        def add_cyl(self, cx, cy, cz, r_bot, r_top, h, segs, mat, uv_scale=0.12):
            bm = bmesh.new()
            bmesh.ops.create_cone(
                bm, cap_ends=True, cap_tris=False, segments=segs,
                radius1=r_bot, radius2=r_top, depth=h
            )
            bmesh.ops.translate(bm, vec=(cx, -cz, cy), verts=bm.verts)
            return self._commit("Cyl", bm, mat, uv_scale)

        def add_dome(self, cx, cy, cz, r, mat, segs=16, rings=8, squash_y=1.0, uv_scale=0.12):
            bm = bmesh.new()
            bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=r)
            for v in bm.verts:
                if v.co.z < 0.0:
                    v.co.z = 0.0
                v.co.z *= squash_y
            bmesh.ops.translate(bm, vec=(cx, -cz, cy), verts=bm.verts)
            return self._commit("Dome", bm, mat, uv_scale)

        def add_stairs(self, cx, y0, y1, z0, z1, width, steps, mat, axis="z"):
            """Guaranteed walkable stairs (riser <= 0.42m) connecting y0 to y1."""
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

        def add_arch_gate(self, cx, base_y, cz, span, height, thickness, mat_wall, mat_trim):
            pillar_w = max(2.4, span * 0.22)
            self.add_box(cx - span * 0.5, base_y + height * 0.5, cz, pillar_w, height, thickness, mat_wall)
            self.add_box(cx + span * 0.5, base_y + height * 0.5, cz, pillar_w, height, thickness, mat_wall)
            self.add_box(cx, base_y + height + 1.4, cz, span + pillar_w * 1.4, 2.8, thickness + 0.8, mat_wall)
            self.add_box(cx, base_y + height + 3.1, cz, span + pillar_w * 1.7, 0.9, thickness + 1.4, mat_trim)

        def add_tree(self, cx, base_y, cz, mat_trunk, mat_leaf, scale=1.0):
            self.add_cyl(cx, base_y + 1.8 * scale, cz, 0.38 * scale, 0.22 * scale, 3.6 * scale, 7, mat_trunk)
            self.add_dome(cx, base_y + 3.4 * scale, cz, 2.1 * scale, mat_leaf, segs=8, rings=5, squash_y=0.75)

        def export_glb(self, out_path):
            bpy.ops.object.select_all(action='DESELECT')
            for o in self.objs:
                o.select_set(True)
            bpy.context.view_layer.objects.active = self.objs[0]
            bpy.ops.object.join()
            root_obj = bpy.context.view_layer.objects.active
            root_obj.name = f"{self.world_name}_WorldMesh"
            tri_count = sum(len(p.vertices) - 2 for p in root_obj.data.polygons)
            bpy.ops.export_scene.gltf(
                filepath=out_path,
                export_format='GLB',
                use_selection=True,
                export_apply=True,
                export_texcoords=True,
                export_normals=True,
                export_materials='EXPORT',
                export_yup=True,
            )
            kb = os.path.getsize(out_path) / 1024.0
            print(f"  [GLB] {self.world_name}: {tri_count} tris, {len(root_obj.data.materials)} mats, {kb:.1f} KB -> {out_path}")
            return tri_count

    # ==========================================================================
    # MAP 1: ENIES LOBBY — JUDICIAL ISLAND (ONE PIECE)
    # ==========================================================================
    def build_enies_lobby():
        clear_scene(); mat_cache.clear()
        w = WorldAssembler("Enies_Lobby")
        m_cobble = get_mat("EniesCobble", (0.76, 0.74, 0.70), 0.85, 0.0, "enies_cobble")
        m_marble = get_mat("EniesMarble", (0.90, 0.89, 0.86), 0.72, 0.0, "enies_marble")
        m_roof = get_mat("EniesRoof", (0.58, 0.16, 0.18), 0.70, 0.0, "enies_roof")
        m_wood = get_mat("EniesWood", (0.50, 0.34, 0.20), 0.86, 0.0, "wood_planks")
        m_iron = get_mat("EniesIron", (0.20, 0.24, 0.30), 0.45, 0.65)
        m_gold = get_mat("EniesGold", (0.88, 0.72, 0.22), 0.35, 0.55)
        m_blue = get_mat("MarineBlue", (0.14, 0.36, 0.74), 0.75)
        m_lamp = get_mat("EniesLamp", (1.0, 0.90, 0.55), 0.3, 0.0, emit=1.6)
        m_crate = get_mat("CargoCrate", (0.64, 0.46, 0.26), 0.85, 0.0, "wood_planks")
        m_cliff = get_mat("IslandCliff", (0.44, 0.42, 0.40), 0.92)

        # 1. Sea-Train Pier & Dockside (z = +50..+78, Y = 0.0)
        w.add_box(0, -1.0, 64, 52, 2.0, 28, m_wood)
        w.add_box(0, -3.5, 64, 50, 3.0, 26, m_cliff)
        # Hidden Smugglers' East Dock Walkway (ST_OPT_01)
        w.add_box(36, -0.6, 56, 22, 1.2, 10, m_wood)
        w.add_box(46, -0.6, 38, 12, 1.2, 34, m_wood)
        # Docked Sea-Train Puffing Tom silhouette on west pier
        w.add_box(-18, 2.0, 66, 6.2, 4.0, 14.0, m_iron)
        w.add_cyl(-18, 5.2, 61, 0.9, 1.1, 2.8, 10, m_iron)
        w.add_box(-18, 2.0, 52, 5.8, 3.6, 11.0, m_blue)
        w.add_box(-18, 4.1, 59, 6.4, 0.5, 26.0, m_gold)
        # Dock cargo crates & bollards
        for cx, cz in [(14, 68), (18, 66), (16, 62), (-8, 70), (38, 56), (46, 30)]:
            w.add_box(cx, 0.9, cz, 2.2, 1.8, 2.2, m_crate)
        # Pier stairs up to Main Gate Plaza (Y=0 -> Y=1.6)
        w.add_stairs(0, 0.0, 1.6, 50, 44, 18, 6, m_cobble, "z")

        # 2. Main Judicial Gate & Plaza (z = +24..+46, Y = 1.6)
        w.add_box(0, -0.4, 35, 92, 4.0, 26, m_cobble)
        w.add_box(0, -5.0, 35, 96, 6.0, 30, m_cliff)
        # Colossal Front Judicial Gate
        w.add_arch_gate(0, 1.6, 44, 18.0, 13.0, 4.2, m_marble, m_roof)
        w.add_box(0, 16.5, 44, 12.0, 2.2, 4.8, m_blue)
        # Flanking Marine Watchtowers & Town Houses
        for sx in (-34, 34):
            w.add_box(sx, 7.6, 38, 12, 12, 12, m_marble)
            w.add_dome(sx, 13.6, 38, 6.8, m_roof, segs=12, rings=6, squash_y=0.65)
            w.add_box(sx * 0.72, 4.6, 28, 9, 6, 9, m_marble)
            w.add_box(sx * 0.72, 8.0, 28, 10, 1.2, 10, m_roof)

        # 3. Courthouse District & Stealth Courtyard (z = -12..+24, Y = 3.2)
        w.add_stairs(0, 1.6, 3.2, 24, 18, 22, 6, m_cobble, "z")
        w.add_box(0, 1.2, 4, 112, 4.0, 36, m_cobble)
        w.add_box(0, -4.5, 4, 116, 8.0, 40, m_cliff)
        # Central Fountain Plaza
        w.add_cyl(0, 3.7, 6, 4.8, 5.0, 1.0, 14, m_marble)
        w.add_cyl(0, 5.2, 6, 1.2, 0.8, 3.0, 10, m_marble)
        w.add_cyl(0, 6.8, 6, 2.4, 2.2, 0.4, 12, m_gold)
        # Grand Courthouse Flanking Wings (leaving wide central avenue + side stealth alleys!)
        for sx in (-36, 36):
            w.add_box(sx, 9.2, 4, 18, 12, 22, m_marble)
            w.add_box(sx, 15.8, 4, 20, 1.6, 24, m_roof)
            # Raised drawbridge lever platforms accessible via wide ramps
            w.add_box(sx * 0.72, 4.2, -6, 10, 2.0, 10, m_marble)
            w.add_stairs(sx * 0.72, 3.2, 5.2, 2, -1, 6, 6, m_cobble, "z")
            # Colonnade pillars lining central avenue
            for pz in (14, 6, -2, -10):
                w.add_cyl(sx * 0.42, 7.2, pz, 0.85, 0.75, 8.0, 8, m_marble)
        # Stealth alley cover walls in west/east courtyards
        for cx, cz in [(-18, 10), (-22, -2), (18, 10), (22, -2)]:
            w.add_box(cx, 4.8, cz, 5.0, 3.2, 1.4, m_marble)

        # 4. Bridge of Hesitation (z = -46..-12, Y = 3.2)
        w.add_box(0, 2.2, -29, 16, 2.0, 36, m_cobble)
        # Midpoint Guard Platform
        w.add_box(0, 2.2, -29, 24, 2.0, 12, m_marble)
        # Bridge parapets (low decorative curbs on sides)
        for sx in (-7.6, 7.6):
            w.add_box(sx, 3.8, -19, 0.8, 1.2, 12, m_marble)
            w.add_box(sx, 3.8, -39, 0.8, 1.2, 12, m_marble)
        # Lamp posts along the Bridge
        for sx in (-7.2, 7.2):
            for pz in (-16, -29, -42):
                w.add_cyl(sx, 5.6, pz, 0.22, 0.16, 4.8, 6, m_iron)
                w.add_dome(sx, 8.0, pz, 0.48, m_lamp, segs=6, rings=4)

        # 5. Tower of Law Plaza (z = -78..-46, Y = 4.4)
        w.add_stairs(0, 3.2, 4.4, -46, -50, 16, 5, m_cobble, "z")
        w.add_box(0, 2.4, -64, 72, 4.0, 32, m_cobble)
        w.add_box(0, -4.0, -64, 76, 9.0, 36, m_cliff)
        # Iconic Tower of Law Spire behind the boss courtyard
        w.add_box(0, 18.0, -76, 24, 28, 14, m_marble)
        w.add_box(0, 33.5, -76, 26, 3.0, 16, m_roof)
        w.add_box(0, 41.0, -76, 12, 12, 10, m_marble)
        w.add_dome(0, 47.0, -76, 7.0, m_roof, segs=12, rings=6, squash_y=1.1)
        w.add_box(0, 24.0, -68.6, 14, 5.0, 0.8, m_blue)
        w.add_box(0, 24.0, -68.2, 10, 3.0, 0.6, m_gold)
        # Courtyard sea-prism obelisks
        for sx in (-22, 22):
            for pz in (-54, -68):
                w.add_cyl(sx, 8.4, pz, 1.4, 1.1, 8.0, 8, m_marble)
                w.add_dome(sx, 12.6, pz, 1.2, m_gold, segs=8, rings=4)

        # V21 Architectural & Visual Depth Overhaul: Courthouse arches, crimson awnings,
        # dark iron window bays, Justice banners, cypress trees & perimeter town facades
        m_cypress = get_mat("EniesCypress", (0.14, 0.36, 0.18), 0.78)
        m_wood_trim = get_mat("EniesTimber", (0.34, 0.22, 0.14), 0.84)
        for sx in (-36, 36):
            # Stepped terracotta cupola & dark iron arched window bays on Courthouse wings
            w.add_box(sx, 17.6, 4, 14, 2.4, 16, m_marble)
            w.add_box(sx, 19.4, 4, 15.5, 1.2, 17.5, m_roof)
            for wz in (-3, 4, 11):
                w.add_box(sx * 0.74, 9.5, wz, 0.6, 4.4, 2.4, m_iron)
                w.add_box(sx * 0.74, 12.2, wz, 1.4, 0.6, 3.2, m_gold)
            # Waterfront Mediterranean town houses along outer pier promenade
            for tz in (42, 26):
                w.add_box(sx * 1.12, 6.0, tz, 12, 8.0, 10, m_marble)
                w.add_box(sx * 1.12, 10.6, tz, 13.6, 1.4, 11.6, m_roof)
                w.add_box(sx * 0.96, 4.6, tz, 2.4, 0.5, 6.0, m_blue)
        # Justice Banners & Mediterranean Cypress lining the main approach & plaza
        for sx in (-12.5, 12.5):
            for bz in (48, 34, 18, -56):
                by = 3.2 if bz == 18 else (4.4 if bz == -56 else 1.6)
                w.add_cyl(sx, by + 3.2, bz, 0.12, 0.14, 6.4, 6, m_iron)
                w.add_box(sx, by + 5.2, bz + 0.15, 1.8, 2.6, 0.12, m_blue)
                w.add_box(sx, by + 5.2, bz + 0.24, 1.0, 1.2, 0.10, m_gold)
        for sx in (-26, 26):
            for cz in (44, 30, -52, -66):
                cy = 4.4 if cz < 0 else 1.6
                w.add_cyl(sx, cy + 1.2, cz, 0.45, 0.35, 2.4, 6, m_wood_trim)
                w.add_cyl(sx, cy + 4.8, cz, 0.25, 1.6, 6.0, 8, m_cypress)

        # Sunlit Ocean Abyss plane (below water_y = -4.0)
        m_sea = get_mat("EniesOcean", (0.06, 0.44, 0.72), 0.25, 0.05)
        w.add_box(0, -6.5, 0, 340, 0.4, 340, m_sea)

        return w.export_glb(os.path.join(OUT_DIR, "Enies_Lobby.glb"))

    # ==========================================================================
    # MAP 2: SUNAGAKURE — HIDDEN SAND FORTRESS (NARUTO)
    # ==========================================================================
    def build_sunagakure():
        clear_scene(); mat_cache.clear()
        w = WorldAssembler("Sunagakure")
        m_sand = get_mat("SunaSand", (0.86, 0.70, 0.46), 0.90, 0.0, "suna_sand")
        m_stone = get_mat("SunaStone", (0.78, 0.58, 0.36), 0.84, 0.0, "suna_stone")
        m_cliff = get_mat("SunaCliff", (0.62, 0.34, 0.22), 0.92, 0.0, "suna_cliff")
        m_cloth_r = get_mat("SunaClothRed", (0.76, 0.18, 0.16), 0.85)
        m_cloth_t = get_mat("SunaClothTeal", (0.16, 0.54, 0.52), 0.85)
        m_wood = get_mat("SunaWood", (0.48, 0.32, 0.18), 0.86, 0.0, "wood_planks")
        m_gold = get_mat("SunaGold", (0.90, 0.72, 0.24), 0.40, 0.45)
        m_rift = get_mat("AkatsukiGlow", (0.88, 0.16, 0.22), 0.30, 0.0, emit=1.5)
        m_leaf = get_mat("OasisPalm", (0.20, 0.54, 0.24), 0.82)

        # Vast desert valley floor (176x176m, Y = 0.0)
        w.add_box(0, -1.0, 0, 184, 2.0, 184, m_sand)

        # Encircling towering canyon walls (leaving open central village + northern Akatsuki Gorge)
        for sx in (-82, 82):
            for pz in (-56, -24, 8, 40, 68):
                h = 22.0 + ((abs(pz) % 19) * 0.7)
                w.add_box(sx, h * 0.5, pz, 18, h, 32, m_cliff)
        # Southern Canyon Cleft Gate (z = +70)
        w.add_box(-34, 12.0, 74, 52, 24, 16, m_cliff)
        w.add_box(34, 12.0, 74, 52, 24, 16, m_cliff)
        w.add_arch_gate(0, 0.0, 64, 16.0, 11.0, 4.0, m_stone, m_cloth_r)

        # 2. Windmill Market & Terraces (z = +20..+54)
        for mx, mz, col_m in [
            (-24, 46, m_cloth_r), (-24, 32, m_cloth_t), (24, 46, m_cloth_t), (24, 32, m_cloth_r),
            (-36, 24, m_cloth_r), (36, 24, m_cloth_t)
        ]:
            # Domed sandstone adobe house
            w.add_cyl(mx, 3.0, mz, 5.2, 4.6, 6.0, 10, m_stone)
            w.add_dome(mx, 6.0, mz, 4.6, m_stone, segs=10, rings=5, squash_y=0.75)
            # Market awning stall in front
            off_x = 6.5 if mx < 0 else -6.5
            w.add_box(mx + off_x, 2.8, mz, 4.2, 0.3, 5.0, col_m)
            for dx in (-1.8, 1.8):
                for dz in (-2.0, 2.0):
                    w.add_cyl(mx + off_x + dx, 1.4, mz + dz, 0.14, 0.14, 2.8, 5, m_wood)
        # Iconic Wind-Catcher Towers
        for tx, tz in [(-48, 44), (48, 44), (-48, 12), (48, 12)]:
            w.add_cyl(tx, 9.0, tz, 3.2, 2.2, 18.0, 8, m_stone)
            w.add_box(tx, 16.5, tz, 9.0, 0.7, 1.4, m_wood)
            w.add_box(tx, 16.5, tz, 1.4, 0.7, 9.0, m_wood)
        # Raised East Canyon Exploration Ledge (walkable stairs for ST_OPT_02 scrolls)
        w.add_box(54, 1.8, 20, 16, 3.6, 36, m_stone)
        w.add_stairs(54, 0.0, 3.6, 44, 38, 8, 9, m_stone, "z")
        w.add_stairs(54, 0.0, 3.6, -4, 2, 8, 9, m_stone, "z")

        # 3. Kazekage Spire Plaza (z = -18..+16, raised terrace Y = 2.0)
        w.add_box(0, 1.0, -2, 48, 2.0, 34, m_stone)
        w.add_stairs(0, 0.0, 2.0, 22, 15, 18, 6, m_stone, "z")
        w.add_stairs(0, 0.0, 2.0, -26, -19, 16, 6, m_stone, "z")
        w.add_stairs(-2, 0.0, 2.0, -32, -24, 12, 6, m_stone, "x")
        # Iconic Spherical Kazekage Residence on East-North edge of Plaza
        w.add_cyl(14, 8.0, -6, 9.5, 9.5, 12.0, 14, m_stone)
        w.add_dome(14, 14.0, -6, 10.2, m_stone, segs=14, rings=8, squash_y=0.95)
        w.add_box(14, 24.0, -6, 3.2, 3.2, 3.2, m_cloth_r)
        w.add_box(14, 14.0, 4.2, 5.0, 5.0, 1.0, m_cloth_r)
        # Oasis Palms around Plaza
        for px, pz in [(-18, 12), (18, 12), (-18, -14), (20, -14)]:
            w.add_tree(px, 2.0, pz, m_wood, m_leaf, 1.15)

        # 4. Sand Gourd Shrine (x = -56..-26, z = -22..+12, raised Y = 1.6)
        w.add_box(-46, 0.8, -6, 28, 1.6, 30, m_stone)
        w.add_stairs(-6, 0.0, 1.6, -26, -32, 12, 5, m_stone, "x")
        # Monumental Sand Gourd Obelisk
        w.add_dome(-48, 3.8, -6, 3.6, m_stone, segs=10, rings=6, squash_y=1.2)
        w.add_dome(-48, 8.4, -6, 2.4, m_stone, segs=10, rings=6, squash_y=1.1)
        w.add_cyl(-48, 6.2, -6, 1.9, 1.9, 1.2, 10, m_cloth_r)
        # 4 Wind-Chakra Totem Pedestals
        for dx, dz in [(-10, -10), (10, -10), (-10, 10), (10, 10)]:
            w.add_cyl(-46 + dx, 2.8, -6 + dz, 1.2, 0.9, 2.4, 8, m_gold)

        # 5. Akatsuki Ambush Gorge (z = -76..-28, Y = 0.0)
        # Dramatic rock arches & stealth cover boulders
        for gz in (-36, -52):
            w.add_arch_gate(0, 0.0, gz, 22.0, 12.0, 5.0, m_cliff, m_stone)
        for bx, bz in [(-14, -42), (14, -44), (-16, -58), (16, -58)]:
            w.add_box(bx, 2.0, bz, 5.5, 4.0, 3.2, m_cliff)
        # Northern Extraction Amphitheater & Crimson Rift Spire
        w.add_cyl(0, 0.4, -66, 16.0, 16.5, 0.8, 16, m_stone)
        w.add_box(0, 12.0, -82, 92, 24, 14, m_cliff)
        for sx in (-12, 0, 12):
            w.add_cyl(sx, 5.0, -72, 1.1, 0.7, 9.0, 8, m_cliff)
            w.add_dome(sx, 9.6, -72, 1.0, m_rift, segs=8, rings=4)

        return w.export_glb(os.path.join(OUT_DIR, "Sunagakure.glb"))

    # ==========================================================================
    # MAP 3: CELL GAMES PLATEAU & CAPSULE FORWARD BASE (DRAGON BALL Z)
    # ==========================================================================
    def build_cell_games_plateau():
        clear_scene(); mat_cache.clear()
        w = WorldAssembler("Cell_Games_Plateau")
        m_ground = get_mat("CellGround", (0.64, 0.54, 0.38), 0.90, 0.0, "cell_plateau_ground")
        m_rock = get_mat("CellMesaRock", (0.56, 0.42, 0.28), 0.92, 0.0, "suna_cliff")
        m_tile = get_mat("CellRingTiles", (0.95, 0.96, 0.98), 0.42, 0.0, "cell_ring_tiles")
        m_cap = get_mat("CapsuleMetal", (0.86, 0.90, 0.96), 0.38, 0.35, "capsule_metal")
        m_cap_b = get_mat("CapsuleBlue", (0.14, 0.46, 0.86), 0.42, 0.25)
        m_rift = get_mat("RiftObsidian", (0.24, 0.18, 0.34), 0.55, 0.20, "rift_obsidian")
        m_glow = get_mat("RiftEnergy", (0.68, 0.26, 0.98), 0.25, 0.0, emit=1.8)
        m_gold = get_mat("RiftGold", (0.94, 0.76, 0.20), 0.35, 0.45)
        m_grass = get_mat("MesaGrass", (0.34, 0.54, 0.24), 0.88)

        # Vast rocky canyon plateau floor (184x184m, Y = 0.0)
        w.add_box(0, -1.0, 0, 184, 2.0, 184, m_ground)

        # Perimeter DBZ jagged mesa formations
        for mx, mz, sx, h, sz in [
            (-78, -68, 22, 26, 26), (78, -68, 22, 28, 26),
            (-80, 0, 18, 22, 34), (80, 0, 18, 24, 34),
            (-78, 66, 24, 20, 26), (78, 66, 24, 22, 26),
            (0, -82, 64, 30, 16), (-42, -82, 26, 24, 16), (42, -82, 26, 24, 16),
        ]:
            w.add_box(mx, h * 0.5, mz, sx, h, sz, m_rock)
            w.add_box(mx, h + 0.6, mz, sx * 0.88, 1.2, sz * 0.88, m_grass)

        # 1. Capsule Forward Base (z = +48..+72, Y = 0.0)
        w.add_cyl(0, 0.2, 60, 18.0, 18.5, 0.4, 18, m_cap)
        # Main Capsule Corp Command Dome (offset west so spawn at (0, 62) is wide open!)
        w.add_dome(-14, 0.0, 64, 8.5, m_cap, segs=16, rings=8, squash_y=0.88)
        w.add_box(-14, 3.2, 55.6, 4.6, 5.2, 1.4, m_cap_b)
        # Capsule Supply Pods & Comms Tower on east side
        for px, pz in [(14, 64), (20, 58)]:
            w.add_dome(px, 0.0, pz, 4.0, m_cap, segs=12, rings=6, squash_y=1.05)
            w.add_cyl(px, 4.4, pz, 0.35, 0.20, 2.2, 6, m_cap_b)
        w.add_cyl(16, 6.0, 68, 0.8, 0.5, 12.0, 8, m_cap_b)
        w.add_dome(16, 12.0, 68, 2.8, m_cap, segs=10, rings=5, squash_y=0.4)

        # 2. Gravity Training Crater (x = -56..-20, z = +8..+42)
        # Sunken crater ring rim (walkable openings north & east)
        for ang_deg in range(0, 360, 30):
            if ang_deg in (0, 30, 90, 270):
                continue
            rad = math.radians(ang_deg)
            rx = -38 + math.cos(rad) * 18.0
            rz = 24 + math.sin(rad) * 18.0
            w.add_box(rx, 1.8, rz, 6.5, 3.6, 5.0, m_rock, rot_z=-rad)
        # Capsule Gravity Relay Tower in crater center
        w.add_cyl(-38, 0.4, 24, 6.5, 7.0, 0.8, 14, m_cap)
        w.add_cyl(-38, 4.2, 24, 1.6, 1.2, 7.2, 10, m_cap_b)
        w.add_dome(-38, 8.2, 24, 2.2, m_glow, segs=10, rings=5)

        # 3. Lookout Overlook Mesa (x = +24..+62, z = -4..+38, raised Y = 3.2)
        w.add_box(46, 1.6, 16, 28, 3.2, 34, m_rock)
        w.add_box(46, 3.25, 16, 26, 0.2, 32, m_ground)
        w.add_stairs(16, 0.0, 3.2, 24, 32, 12, 8, m_rock, "x")
        w.add_stairs(46, 0.0, 3.2, 41, 33, 12, 8, m_rock, "z")
        # Lookout sparring pillars
        for px, pz in [(38, 6), (54, 6), (38, 26), (54, 26)]:
            w.add_cyl(px, 5.6, pz, 1.1, 0.9, 4.8, 8, m_cap)

        # 4. Ancient Rift Shrine Ruins (x = -56..-22, z = -64..-26, raised Y = 1.6)
        w.add_box(-40, 0.8, -46, 30, 1.6, 32, m_rift)
        w.add_stairs(-46, 0.0, 1.6, -18, -25, 12, 5, m_rift, "x")
        w.add_stairs(-40, 0.0, 1.6, -24, -30, 12, 5, m_rift, "z")
        # 3 Dimensional Monolith Pillars (OP / Naruto / DBZ)
        for mx, mz in [(-50, -56), (-40, -58), (-30, -56)]:
            w.add_box(mx, 6.0, mz, 2.6, 9.0, 2.6, m_rift)
            w.add_dome(mx, 10.8, mz, 1.4, m_glow, segs=8, rings=4)
        w.add_arch_gate(-40, 1.6, -34, 14.0, 10.0, 3.2, m_rift, m_gold)

        # 5. THE ICONIC CELL GAMES RING (x = -16..+16, z = -64..-26, raised Y = 1.6)
        w.add_box(0, 0.8, -44, 30, 1.6, 30, m_tile, uv_scale=0.16)
        # Wide stepped tournament entrance ramps (south & west)
        w.add_stairs(0, 0.0, 1.6, -23, -29, 12, 5, m_tile, "z")
        w.add_stairs(-44, 0.0, 1.6, -21, -15, 10, 5, m_tile, "x")
        # 4 Iconic Corner Stone Pillars of the Cell Games Arena
        for cx in (-14.2, 14.2):
            for cz in (-58.2, -29.8):
                w.add_box(cx, 5.6, cz, 2.2, 8.4, 2.2, m_tile)
                w.add_box(cx, 10.1, cz, 2.8, 0.7, 2.8, m_gold)

        # Rocky boulder clusters & canyon spires for rich sightlines
        for bx, bz, r in [(-18, 34, 3.2), (20, 38, 2.8), (-16, -8, 3.4), (22, -16, 3.0), (26, -50, 3.6)]:
            w.add_dome(bx, 0.0, bz, r, m_rock, segs=7, rings=4, squash_y=1.3)

        # V21 Surroundings Overhaul: DBZ canyon mesas, pine/cypress groves,
        # ZTV/Capsule spectator staging tents, viewing ridges & Cell Games banners
        m_pine = get_mat("CellPine", (0.14, 0.40, 0.18), 0.78)
        m_bark = get_mat("CellBark", (0.36, 0.24, 0.14), 0.86)
        m_tent = get_mat("CellTent", (0.68, 0.22, 0.18), 0.76)
        m_grass = get_mat("CellGrassHill", (0.28, 0.48, 0.22), 0.86)
        # Perimeter grassy foothills & towering DBZ flat-top mesas framing the plateau
        for mx, mz, mw, mh, md in [
            (-68, -20, 18, 22, 24), (68, -28, 18, 24, 26),
            (-64, 48, 16, 16, 18), (66, 48, 16, 18, 20),
            (0, -76, 38, 18, 14),
        ]:
            w.add_box(mx, mh * 0.5, mz, mw, mh, md, m_rock)
            w.add_box(mx, mh + 0.4, mz, mw + 1.2, 0.9, md + 1.2, m_grass)
        # Pine groves dotting the plateau outskirts (clear of central walking lanes)
        for tx, tz in [
            (-26, 48), (-22, 54), (26, 48), (32, 52),
            (-58, 4), (-56, -12), (58, -10), (54, -42),
            (32, -32), (38, -46), (-26, -24),
        ]:
            w.add_cyl(tx, 1.4, tz, 0.35, 0.48, 2.8, 6, m_bark)
            w.add_cyl(tx, 4.2, tz, 0.2, 2.2, 4.4, 7, m_pine)
            w.add_cyl(tx, 6.4, tz, 0.1, 1.5, 3.0, 7, m_pine)
        # Spectator & ZTV Broadcast Staging Area east of the Cell Games Ring
        w.add_box(28, 0.5, -42, 14, 1.0, 18, m_ground)
        for sz in (-48, -36):
            w.add_box(31, 2.2, sz, 5.2, 3.0, 4.4, m_cap)
            w.add_box(31, 4.0, sz, 5.8, 0.7, 5.0, m_tent)
        # Tournament approach banners leading north toward the Cell Games Ring
        for sx in (-10.0, 10.0):
            for bz in (14, -4, -18):
                w.add_cyl(sx, 3.2, bz, 0.12, 0.14, 6.4, 6, m_cap_b)
                w.add_box(sx, 5.1, bz, 1.8, 2.4, 0.14, m_gold)

        return w.export_glb(os.path.join(OUT_DIR, "Cell_Games_Plateau.glb"))

    print("=== Stage 2: Building 3 Konoha-Scale Story Worlds in Blender ===")
    t1 = build_enies_lobby()
    t2 = build_sunagakure()
    t3 = build_cell_games_plateau()
    print(f"Stage 2 complete: Enies={t1} tris, Sunagakure={t2} tris, CellGames={t3} tris.")


if __name__ == "__main__":
    if "--textures-only" in sys.argv:
        generate_textures()
    else:
        build_worlds_in_blender()
