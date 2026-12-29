#!/usr/bin/env python3
"""
ANU V21 World Quality Overhaul — 4 New Konoha-Scale Playable Worlds
Replaces procedural/empty placeholders with rich, multi-district, landmark-packed
3D environments calibrated for non-overexposed Android GLES3 Filmic rendering:
  1. Sabaody_Archipelago (One Piece: Yarukiman Mangroves, Grove 13 Plaza, Shakky's Bar, Coating Dock, Resin Bubbles)
  2. Dressrosa           (One Piece: Harbor Promenade, Acacia Terracotta Streets, Sunflower Hill, Corrida Colosseum)
  3. Mount_Paozu         (DBZ: Goku's Domed Home, Safe River Bridge, Pine Training Yard, Grandpa Gohan's Shrine)
  4. Kame_House_Island   (DBZ: Expanded 3-Islet Boardwalk Archipelago, Iconic Pink Kame House, Sparring Sandbar, Pier)

Usage:
  python3 tools/build_story_maps_v21.py --textures-only
  blender --background --python tools/build_story_maps_v21.py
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
    rng = random.Random(2028)

    def save_tex(name, img):
        p = os.path.join(TEX_DIR, f"{name}.png")
        img.save(p, "PNG", optimize=True)
        print("  [TEX]", p)

    # 1. Sabaody mossy mangrove root / earth ground
    img = Image.new("RGB", (512, 512), (96, 118, 76))
    dr = ImageDraw.Draw(img)
    for row in range(16):
        y0 = row * 32
        for col in range(8):
            x0 = col * 64 + (row % 2) * 32
            v = rng.randint(-12, 12)
            dr.rectangle([x0 + 2, y0 + 2, x0 + 62, y0 + 30], fill=(98 + v, 118 + v, 78 + v), outline=(66, 82, 54))
    save_tex("sabaody_ground", img)

    # 2. Sabaody mangrove bark
    img = Image.new("RGB", (512, 512), (104, 78, 56))
    dr = ImageDraw.Draw(img)
    for x in range(0, 512, 16):
        v = rng.randint(-14, 14)
        dr.rectangle([x, 0, x + 14, 512], fill=(104 + v, 78 + v // 2, 56 + v // 3))
        dr.line([(x + 15, 0), (x + 15, 512)], fill=(62, 46, 32), width=2)
    save_tex("sabaody_bark", img)

    # 3. Dressrosa warm Mediterranean cobble
    img = Image.new("RGB", (512, 512), (168, 142, 114))
    dr = ImageDraw.Draw(img)
    for row in range(16):
        y0 = row * 32
        for col in range(-1, 9):
            x0 = col * 64 + (row % 2) * 32
            v = rng.randint(-12, 12)
            dr.rectangle([x0 + 2, y0 + 2, x0 + 62, y0 + 30], fill=(168 + v, 142 + v, 114 + v), outline=(108, 88, 68))
    save_tex("dressrosa_cobble", img)

    # 4. Dressrosa terracotta roof tiles
    img = Image.new("RGB", (512, 512), (164, 72, 46))
    dr = ImageDraw.Draw(img)
    for row in range(16):
        y = row * 32
        dr.rectangle([0, y, 512, y + 4], fill=(104, 42, 26))
        for col in range(16):
            x = col * 32 + (row % 2) * 16
            v = rng.randint(-12, 12)
            dr.rectangle([x + 1, y + 4, x + 30, y + 31], fill=(164 + v, 72 + v // 2, 46 + v // 3))
    save_tex("dressrosa_roof", img)

    # 5. Mount Paozu lush mountain meadow grass
    img = Image.new("RGB", (512, 512), (76, 134, 62))
    dr = ImageDraw.Draw(img)
    for _ in range(2200):
        px, py = rng.randint(0, 511), rng.randint(0, 511)
        v = rng.randint(-18, 18)
        dr.rectangle([px, py, px + 4, py + 4], fill=(max(30, min(200, 76 + v)), max(50, min(210, 134 + v)), max(25, min(180, 62 + v))))
    save_tex("paozu_grass", img)

    # 6. Kame House warm tropical beach sand
    img = Image.new("RGB", (512, 512), (192, 166, 116))
    dr = ImageDraw.Draw(img)
    for y in range(0, 512, 10):
        w = int(8 * math.sin(y * 0.09))
        dr.line([(0, y), (512, y)], fill=(188 + w, 162 + w, 112 + w // 2), width=5)
    for _ in range(1400):
        px, py = rng.randint(0, 511), rng.randint(0, 511)
        v = rng.randint(-14, 14)
        dr.point((px, py), fill=(192 + v, 166 + v, 116 + v))
    save_tex("kame_sand", img)

    print("V21 Stage 1 complete: 6 calibrated world textures generated.")


def build_worlds_in_blender():
    import bpy
    import bmesh
    from mathutils import Matrix

    def clear_scene():
        bpy.ops.wm.read_factory_settings(use_empty=True)

    mat_cache = {}

    def get_mat(name, color=(0.7, 0.7, 0.7), roughness=0.82, metallic=0.0, tex_name=None, emit=0.0, alpha=1.0):
        if name in mat_cache:
            return mat_cache[name]
        mat = bpy.data.materials.new(name=name)
        mat.use_nodes = True
        nt = mat.node_tree
        bsdf = nt.nodes.get("Principled BSDF")
        bsdf.inputs["Roughness"].default_value = roughness
        bsdf.inputs["Metallic"].default_value = metallic
        if alpha < 0.99:
            bsdf.inputs["Alpha"].default_value = alpha
            mat.blend_method = "BLEND"
        if emit > 0.0:
            bsdf.inputs["Emission Color"].default_value = (color[0], color[1], color[2], 1.0)
            bsdf.inputs["Emission Strength"].default_value = emit
        if tex_name:
            tp = os.path.join(TEX_DIR, f"{tex_name}.png")
            if os.path.exists(tp):
                tex_node = nt.nodes.new("ShaderNodeTexImage")
                img = bpy.data.images.load(tp, check_existing=True)
                img.pack()
                tex_node.image = img
                nt.links.new(tex_node.outputs["Color"], bsdf.inputs["Base Color"])
            else:
                bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
        else:
            bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
        mat_cache[name] = mat
        return mat

    class WorldBuilder:
        def __init__(self, name):
            clear_scene()
            mat_cache.clear()
            self.name = name
            self.buckets = {}

        def _bm(self, mat):
            if mat not in self.buckets:
                self.buckets[mat] = bmesh.new()
            return self.buckets[mat]

        def _box_uv(self, bm, faces, uv_scale=0.14):
            uv_layer = bm.loops.layers.uv.verify()
            for f in faces:
                n = f.normal
                ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
                for l in f.loops:
                    co = l.vert.co
                    if az >= ax and az >= ay:
                        u, v = co.x * uv_scale, co.y * uv_scale
                    elif ax >= ay:
                        u, v = co.y * uv_scale, co.z * uv_scale
                    else:
                        u, v = co.x * uv_scale, co.z * uv_scale
                    l[uv_layer].uv = (u, v)

        def add_box(self, cx, gy, gz, sx, sy, sz, mat, rot_z=0.0, uv_scale=0.14):
            bm = self._bm(mat)
            m = Matrix.Translation((cx, -gz, gy)) @ Matrix.Rotation(rot_z, 4, 'Z') @ Matrix.Diagonal((sx, sz, sy, 1.0))
            ret = bmesh.ops.create_cube(bm, size=1.0, matrix=m)
            verts = ret["verts"]
            faces = list({f for v in verts for f in v.link_faces})
            bmesh.ops.recalc_face_normals(bm, faces=faces)
            self._box_uv(bm, faces, uv_scale)

        def add_cyl(self, cx, gy, gz, r_bot, r_top, h, segs, mat, uv_scale=0.18):
            bm = self._bm(mat)
            m = Matrix.Translation((cx, -gz, gy))
            ret = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=r_bot, radius2=r_top, depth=h, matrix=m)
            verts = ret["verts"]
            faces = list({f for v in verts for f in v.link_faces})
            bmesh.ops.recalc_face_normals(bm, faces=faces)
            self._box_uv(bm, faces, uv_scale)

        def add_dome(self, cx, gy, gz, r, mat, segs=10, rings=5, squash_y=1.0):
            bm = self._bm(mat)
            m = Matrix.Translation((cx, -gz, gy)) @ Matrix.Diagonal((r, r, r * squash_y, 1.0))
            ret = bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=1.0, matrix=m)
            verts = ret["verts"]
            faces = list({f for v in verts for f in v.link_faces})
            bmesh.ops.recalc_face_normals(bm, faces=faces)
            self._box_uv(bm, faces, 0.22)

        def add_stairs(self, cx, y0, y1, z0, z1, width, steps, mat, axis="z"):
            for i in range(steps):
                t0 = i / float(steps)
                t1 = (i + 1) / float(steps)
                top = y0 + (y1 - y0) * t1
                h = max(0.35, top - y0 + 0.35)
                cy = y0 + h * 0.5 - 0.15
                if axis == "z":
                    cz = z0 + (z1 - z0) * ((t0 + t1) * 0.5)
                    step_d = abs(z1 - z0) / float(steps) + 0.22
                    self.add_box(cx, cy, cz, width, h, step_d, mat)
                else:
                    px = z0 + (z1 - z0) * ((t0 + t1) * 0.5)
                    step_w = abs(z1 - z0) / float(steps) + 0.22
                    self.add_box(px, cy, cx, step_w, h, width, mat)

        def export_glb(self, out_path):
            total_tris = 0
            for mat, bm in self.buckets.items():
                mesh = bpy.data.meshes.new(f"{self.name}_{mat.name}")
                bm.to_mesh(mesh)
                bm.free()
                mesh.materials.append(mat)
                obj = bpy.data.objects.new(f"{self.name}_{mat.name}", mesh)
                bpy.context.collection.objects.link(obj)
                total_tris += sum(max(1, len(p.vertices) - 2) for p in mesh.polygons)
            bpy.ops.export_scene.gltf(
                filepath=out_path,
                export_format="GLB",
                export_apply=True,
                export_texcoords=True,
                export_normals=True,
                export_materials="EXPORT",
            )
            sz_kb = os.path.getsize(out_path) / 1024.0
            print(f"  [GLB] {os.path.basename(out_path)} -> {total_tris} tris, {sz_kb:.1f} KB")
            return total_tris

    # ==========================================================================
    # V21 MAP 1: SABAODY ARCHIPELAGO (ONE PIECE)
    # ==========================================================================
    def build_sabaody():
        w = WorldBuilder("Sabaody_Archipelago")
        m_ground = get_mat("SabGround", (0.38, 0.46, 0.30), 0.88, tex_name="sabaody_ground")
        m_bark = get_mat("SabBark", (0.42, 0.30, 0.20), 0.88, tex_name="sabaody_bark")
        m_wood = get_mat("SabWood", (0.46, 0.32, 0.20), 0.84, tex_name="wood_planks")
        m_leaf = get_mat("SabCanopy", (0.16, 0.44, 0.20), 0.78)
        m_wall = get_mat("SabWall", (0.68, 0.62, 0.52), 0.82)
        m_roof = get_mat("SabRoof", (0.20, 0.42, 0.56), 0.74)
        m_red = get_mat("SabRed", (0.68, 0.22, 0.20), 0.76)
        m_gold = get_mat("SabGold", (0.76, 0.58, 0.22), 0.45, 0.35)
        m_bubble = get_mat("SabBubble", (0.52, 0.80, 0.94), 0.12, emit=0.22)
        m_sea = get_mat("SabOcean", (0.08, 0.44, 0.62), 0.25, 0.05)

        w.add_box(0, -3.5, 0, 320, 0.4, 320, m_sea)

        # Continuous interconnected Mangrove Island Base (zero fall-through gaps)
        # Grove 13 South Plaza (z = +26..+72, Y = 0.0)
        w.add_box(0, -1.0, 48, 124, 2.0, 48, m_ground)
        # Central Grand Mangrove Root Causeway (z = -24..+26, Y = 0.0)
        w.add_box(0, -1.0, 0, 148, 2.0, 56, m_ground)
        # Grove 1 North Auction & Marine Plaza (z = -72..-24, Y = 1.6)
        w.add_stairs(0, 0.0, 1.6, -24, -30, 22, 6, m_wood, "z")
        w.add_box(0, -0.4, -50, 130, 4.0, 44, m_ground)

        # Wide elevated Timber Boardwalks connecting Groves & Coating Docks
        w.add_box(0, 0.06, 20, 14, 0.16, 90, m_wood)
        w.add_box(0, 0.06, 0, 118, 0.16, 12, m_wood)

        # Giant Yarukiman Mangrove Trunks with sprawling root buttresses & high canopies
        for mx, mz, rad, h in [
            (-42, 46, 5.2, 34), (42, 46, 5.4, 36),
            (-48, 0, 6.0, 38), (48, 0, 5.8, 38),
            (-40, -52, 5.5, 36), (40, -52, 5.5, 36),
            (0, -68, 6.2, 40),
        ]:
            by = 1.6 if mz <= -30 else 0.0
            w.add_cyl(mx, by + h * 0.5, mz, rad * 1.35, rad * 0.85, h, 10, m_bark)
            w.add_dome(mx, by + h + 2.0, mz, rad * 3.4, m_leaf, segs=10, rings=5, squash_y=0.45)
            # Numbered Mangrove Sign Plaque
            w.add_box(mx, by + 9.0, mz + rad * 1.15, 4.6, 3.2, 0.6, m_wall)
            w.add_box(mx, by + 9.0, mz + rad * 1.25, 3.4, 2.0, 0.4, m_red)

        # Shakky's Rip-Off Bar (East of Grove 13 Spawn)
        w.add_box(24, 3.2, 44, 14, 6.4, 12, m_wall)
        w.add_box(24, 6.8, 44, 16, 1.2, 14, m_red)
        w.add_box(16.8, 4.8, 44, 0.6, 2.0, 6.4, m_gold)
        # Coating Mechanic Workshop & Ship Dock (West of Grove 13)
        w.add_box(-24, 3.4, 42, 15, 6.8, 12, m_wood)
        w.add_box(-24, 7.2, 42, 17, 1.2, 14, m_roof)
        # Sabaody Park & Market Stalls along central plaza
        for sx in (-22, 22):
            for sz in (14, -10):
                w.add_box(sx, 2.8, sz, 11, 5.6, 9, m_wall)
                w.add_box(sx, 6.0, sz, 12.8, 1.2, 10.6, m_roof if sz > 0 else m_red)
        # Grove 1 Grand Auction House / Marine Forward Garrison (North)
        w.add_box(0, 7.6, -62, 32, 12.0, 14, m_wall)
        w.add_dome(0, 14.2, -62, 12.0, m_roof, segs=12, rings=6, squash_y=0.58)
        for px in (-10, -4, 4, 10):
            w.add_cyl(px, 6.6, -54.5, 0.75, 0.65, 10.0, 8, m_wall)

        # Iconic Floating Yarukiman Resin Bubbles across the canopy & plazas
        for bx, by, bz, br in [
            (-14, 7.5, 52, 2.2), (16, 9.0, 32, 2.6), (-18, 8.5, 8, 2.4),
            (20, 10.5, -14, 2.8), (-16, 9.5, -42, 2.5), (14, 11.0, -48, 2.3),
        ]:
            w.add_dome(bx, by, bz, br, m_bubble, segs=10, rings=6)

        return w.export_glb(os.path.join(OUT_DIR, "Sabaody_Archipelago.glb"))

    # ==========================================================================
    # V21 MAP 2: DRESSROSA — KINGDOM OF PASSION (ONE PIECE)
    # ==========================================================================
    def build_dressrosa():
        w = WorldBuilder("Dressrosa")
        m_cobble = get_mat("DrCobble", (0.66, 0.56, 0.45), 0.86, tex_name="dressrosa_cobble")
        m_roof = get_mat("DrRoof", (0.64, 0.28, 0.18), 0.78, tex_name="dressrosa_roof")
        m_stucco_cream = get_mat("DrCream", (0.76, 0.68, 0.56), 0.82)
        m_stucco_ochre = get_mat("DrOchre", (0.74, 0.54, 0.34), 0.82)
        m_stucco_rose = get_mat("DrRose", (0.72, 0.44, 0.40), 0.82)
        m_stone = get_mat("DrStone", (0.58, 0.54, 0.48), 0.84)
        m_grass = get_mat("DrGrass", (0.24, 0.48, 0.22), 0.84)
        m_sunflower = get_mat("DrSunflower", (0.86, 0.68, 0.14), 0.74)
        m_gold = get_mat("DrGold", (0.80, 0.62, 0.20), 0.42, 0.40)
        m_sea = get_mat("DrSea", (0.08, 0.46, 0.72), 0.22, 0.05)

        w.add_box(0, -3.5, 0, 320, 0.4, 320, m_sea)

        # 1. Harbor Promenade & Acacia Main City (z = -18..+72, Y = 0.0)
        w.add_box(0, -1.0, 28, 152, 2.0, 92, m_cobble)
        # Dense Mediterranean Town Blocks flanking wide walkable streets (center lane x=-14..+14 clear)
        stuccos = [m_stucco_cream, m_stucco_ochre, m_stucco_rose]
        for idx, (bx, bz, bw, bh, bd) in enumerate([
            (-26, 48, 14, 10, 12), (26, 48, 14, 11, 12),
            (-46, 46, 14, 12, 14), (46, 46, 14, 10, 14),
            (-26, 26, 14, 12, 14), (26, 26, 14, 11, 14),
            (-48, 24, 16, 14, 14), (48, 24, 16, 13, 14),
            (-26, 4, 14, 10, 12),  (26, 4, 14, 12, 12),
            (-52, 0, 16, 15, 16),  (52, 0, 16, 14, 16),
        ]):
            m_st = stuccos[idx % 3]
            w.add_box(bx, bh * 0.5, bz, bw, bh, bd, m_st)
            w.add_box(bx, bh + 0.8, bz, bw + 1.8, 1.6, bd + 1.8, m_roof)
            # Mediterranean balcony awning facing main avenue
            sign = 1.0 if bx < 0 else -1.0
            w.add_box(bx + sign * (bw * 0.5 + 1.1), 3.8, bz, 2.2, 0.5, bd * 0.65, m_roof)

        # Central Fountain Plaza (z = 26, x = 0 — spacious walk-around landmark)
        w.add_cyl(0, 0.5, 26, 4.2, 4.5, 1.0, 12, m_stone)
        w.add_cyl(0, 2.2, 26, 0.9, 0.6, 3.2, 10, m_stone)
        w.add_dome(0, 3.9, 26, 1.3, m_gold, segs=10, rings=5)

        # 2. Sunflower Hill Terrace (East raised overlook, x = +38..+68, z = -54..-22, Y = 2.4)
        w.add_box(52, 1.2, -38, 28, 2.4, 30, m_grass)
        w.add_stairs(-38, 0.0, 2.4, 30, 38, 10, 6, m_stone, "x")
        for fx in (44, 52, 60):
            for fz in (-46, -38, -30):
                w.add_dome(fx, 2.8, fz, 2.2, m_sunflower, segs=7, rings=4, squash_y=0.55)

        # 3. CORRIDA COLOSSEUM GRAND ARENA (North, z = -72..-20, Y = 1.6)
        w.add_stairs(0, 0.0, 1.6, -16, -22, 20, 6, m_stone, "z")
        w.add_box(0, -0.4, -46, 86, 4.0, 52, m_cobble)
        # Walkable Colosseum Battle Ring Floor
        w.add_cyl(0, 1.75, -46, 18.0, 18.0, 0.3, 18, m_stone)
        # Iconic Curved Multi-Tier Colosseum Outer Wall (wide southern grand entrance open!)
        for deg in range(0, 360, 20):
            if 60 <= deg <= 120:
                continue  # Wide open South Entrance to the Colosseum Ring
            rad = math.radians(deg)
            cx = math.cos(rad) * 26.0
            cz = -46.0 + math.sin(rad) * 24.0
            w.add_box(cx, 8.6, cz, 8.5, 14.0, 5.2, m_stucco_cream, rot_z=-rad + math.pi * 0.5)
            w.add_box(cx, 16.2, cz, 9.2, 1.6, 5.8, m_roof, rot_z=-rad + math.pi * 0.5)
        # Colosseum Archway Pillars flanking Entrance
        for px in (-10, 10):
            w.add_cyl(px, 7.6, -24, 1.4, 1.2, 12.0, 8, m_stone)
            w.add_dome(px, 14.0, -24, 1.5, m_gold, segs=8, rings=4)

        return w.export_glb(os.path.join(OUT_DIR, "Dressrosa.glb"))

    # ==========================================================================
    # V21 MAP 3: MOUNT PAOZU — GOKU'S MOUNTAIN VALLEY (DRAGON BALL)
    # ==========================================================================
    def build_mount_paozu():
        w = WorldBuilder("Mount_Paozu")
        m_grass = get_mat("PaoGrass", (0.30, 0.52, 0.24), 0.88, tex_name="paozu_grass")
        m_dirt = get_mat("PaoDirt", (0.56, 0.44, 0.30), 0.88)
        m_rock = get_mat("PaoRock", (0.46, 0.40, 0.34), 0.88)
        m_wood = get_mat("PaoWood", (0.46, 0.30, 0.18), 0.84, tex_name="wood_planks")
        m_pine = get_mat("PaoPine", (0.14, 0.40, 0.18), 0.80)
        m_dome_orange = get_mat("PaoHouseOrange", (0.78, 0.40, 0.18), 0.72)
        m_dome_cream = get_mat("PaoHouseCream", (0.76, 0.72, 0.64), 0.76)
        m_river = get_mat("PaoRiver", (0.10, 0.50, 0.78), 0.20, 0.05)
        m_shrine = get_mat("PaoShrine", (0.68, 0.22, 0.18), 0.76)
        m_gold = get_mat("PaoGold", (0.80, 0.62, 0.20), 0.45, 0.35)

        # Continuous Safe Mountain Valley Floor (zero holes; river is bridged cleanly)
        w.add_box(0, -1.0, 0, 174, 2.0, 174, m_grass)
        # Scenic Mountain Stream recessed gently into a visual band at z = +8..+18,
        # WITH a wide, solid walkable wooden bridge & stone ford so player NEVER falls in!
        w.add_box(0, 0.04, 12, 168, 0.08, 10, m_river)
        # Wide Central Timber Bridge (x = -10..+10) + East Stone Ford (x = +34..+46)
        w.add_box(0, 0.45, 12, 18, 0.7, 16, m_wood)
        for sx in (-8.6, 8.6):
            w.add_box(sx, 1.35, 12, 0.5, 1.2, 16, m_wood)
        w.add_box(40, 0.22, 12, 14, 0.36, 14, m_rock)
        # Dirt hiking paths connecting Home -> Bridge -> Training Yard -> Shrine
        w.add_box(0, 0.05, 36, 8, 0.08, 42, m_dirt)
        w.add_box(0, 0.05, -20, 8, 0.08, 48, m_dirt)
        w.add_box(-26, 0.05, -18, 48, 0.08, 7, m_dirt)

        # 1. Iconic Goku & Chi-Chi's Domed House (South-West of Spawn, x = -20, z = +42)
        w.add_cyl(-20, 2.6, 42, 7.6, 7.6, 5.2, 14, m_dome_cream)
        w.add_dome(-20, 5.2, 42, 7.8, m_dome_orange, segs=14, rings=7, squash_y=0.72)
        w.add_box(-12.2, 2.0, 42, 2.6, 4.0, 3.6, m_wood)  # Front entry porch
        w.add_cyl(-24, 9.8, 39, 0.65, 0.75, 4.2, 8, m_rock)  # Chimney
        # Storage Shed & Yard Fence
        w.add_box(-34, 2.2, 48, 6.5, 4.4, 5.5, m_wood)
        w.add_box(-34, 4.8, 48, 7.4, 0.9, 6.4, m_dome_orange)

        # 2. Mountain Pine Training Clearing (West-North, x = -36, z = -22)
        w.add_cyl(-36, 0.12, -22, 14.0, 14.5, 0.24, 16, m_dirt)
        for bx, bz in [(-46, -16), (-46, -28), (-26, -30)]:
            w.add_dome(bx, 0.4, bz, 2.4, m_rock, segs=7, rings=4, squash_y=1.1)
        # Weighted Turtle-Style Training Boulders & Log Posts
        for lx in (-40, -32):
            w.add_cyl(lx, 1.5, -12, 0.35, 0.35, 3.0, 8, m_wood)

        # 3. Grandpa Gohan's Mountain Shrine Overlook (North, x = 0, z = -54, Y = 2.4)
        w.add_box(0, 1.2, -56, 44, 2.4, 28, m_rock)
        w.add_box(0, 2.45, -56, 42, 0.15, 26, m_grass)
        w.add_stairs(0, 0.0, 2.4, -36, -42, 14, 6, m_rock, "z")
        # Traditional Shrine Pavilion & Four-Star Ball Pedestal
        w.add_box(0, 5.4, -64, 12, 6.0, 9, m_dome_cream)
        w.add_box(0, 8.8, -64, 15, 1.4, 11.5, m_shrine)
        w.add_cyl(0, 3.4, -52, 1.4, 1.1, 2.0, 10, m_rock)
        w.add_dome(0, 4.8, -52, 0.95, m_gold, segs=10, rings=5)

        # 4. Towering Dragon Ball Conical Mountain Peaks & Pine Forests framing the valley
        for px, pz, pr, ph in [
            (-72, -54, 16, 42), (72, -52, 18, 46), (0, -82, 22, 52),
            (-74, 28, 15, 36), (74, 34, 16, 38), (64, -10, 14, 34),
        ]:
            w.add_cyl(px, ph * 0.5, pz, pr, pr * 0.18, ph, 10, m_rock)
        for tx, tz in [
            (22, 56), (34, 48), (44, 34), (-48, 32), (-56, 52),
            (28, -14), (42, -26), (-54, -4), (-22, -48), (24, -46),
            (-42, -52), (48, -56), (18, 28), (-28, 26),
        ]:
            w.add_cyl(tx, 1.5, tz, 0.38, 0.50, 3.0, 6, m_wood)
            w.add_cyl(tx, 4.4, tz, 0.20, 2.4, 4.6, 7, m_pine)
            w.add_cyl(tx, 6.8, tz, 0.10, 1.6, 3.2, 7, m_pine)

        return w.export_glb(os.path.join(OUT_DIR, "Mount_Paozu.glb"))

    # ==========================================================================
    # V21 MAP 4: KAME HOUSE ISLAND — EXPANDED TROPICAL ARCHIPELAGO (DRAGON BALL)
    # ==========================================================================
    def build_kame_house():
        w = WorldBuilder("Kame_House_Island")
        m_sand = get_mat("KameSand", (0.75, 0.65, 0.45), 0.86, tex_name="kame_sand")
        m_grass = get_mat("KameGrass", (0.24, 0.52, 0.24), 0.84)
        m_wood = get_mat("KameWood", (0.48, 0.34, 0.20), 0.84, tex_name="wood_planks")
        m_pink = get_mat("KamePink", (0.82, 0.46, 0.54), 0.74)
        m_red = get_mat("KameRoofRed", (0.68, 0.18, 0.18), 0.76)
        m_white = get_mat("KameTrim", (0.78, 0.76, 0.72), 0.78)
        m_palm_leaf = get_mat("KamePalm", (0.18, 0.48, 0.22), 0.74)
        m_rock = get_mat("KameRock", (0.44, 0.42, 0.40), 0.88)
        m_blue = get_mat("KameUmbrella", (0.18, 0.46, 0.74), 0.72)
        m_sea = get_mat("KameOcean", (0.06, 0.50, 0.76), 0.20, 0.05)

        w.add_box(0, -2.4, 0, 320, 0.4, 320, m_sea)

        # 1. Expanded Central Kame Island (radius ~36m, Y = 0.0)
        w.add_cyl(0, -1.0, 0, 38.0, 34.0, 2.0, 18, m_sand)
        w.add_cyl(0, 0.08, -2, 22.0, 20.0, 0.16, 16, m_grass)

        # 2. Iconic Two-Story Pink Kame House (x = 0, z = -10)
        # Raised Wooden Front Porch & Wide Entry Steps
        w.add_box(0, 0.4, -2, 16, 0.8, 14, m_wood)
        w.add_stairs(0, 0.0, 0.8, 7, 4, 8, 3, m_wood, "z")
        # Ground & Second Floor Pink Cottage Body
        w.add_box(0, 3.6, -10, 14, 6.4, 11, m_pink)
        w.add_box(0, 7.6, -10, 16.4, 1.8, 13.4, m_red)
        w.add_box(0, 9.4, -10, 11.0, 2.0, 9.0, m_red)
        # Front "KAME HOUSE" Signboard & White Trim Windows
        w.add_box(0, 6.0, -4.3, 6.8, 1.4, 0.4, m_white)
        for wx in (-4.4, 4.4):
            w.add_box(wx, 3.6, -4.3, 2.4, 2.2, 0.3, m_white)
        # Porch Pillars & Roof Overhang
        for px in (-6.5, -2.5, 2.5, 6.5):
            w.add_cyl(px, 2.6, 3.8, 0.16, 0.16, 3.6, 6, m_white)
        w.add_box(0, 4.6, 1.2, 15.2, 0.45, 6.4, m_red)

        # 3. West Turtle School Sparring Sandbar (connected via wide wooden boardwalk)
        w.add_box(-38, 0.15, 4, 26, 0.5, 8, m_wood)  # Wide safe bridge
        w.add_cyl(-58, -1.0, 4, 24.0, 21.0, 2.0, 16, m_sand)
        w.add_cyl(-58, 0.10, 4, 11.0, 11.0, 0.20, 16, m_wood)  # Sparring ring deck
        # Beach Umbrellas & Training Boulders on West Sandbar
        for ux, uz in [(-66, -6), (-50, 14)]:
            w.add_cyl(ux, 1.6, uz, 0.10, 0.10, 3.2, 6, m_white)
            w.add_dome(ux, 3.2, uz, 2.4, m_blue, segs=8, rings=4, squash_y=0.35)
        w.add_dome(-68, 0.8, 10, 2.6, m_rock, segs=7, rings=4, squash_y=1.1)

        # 4. East Supply Pier & Lighthouse Islet (connected via wide wooden boardwalk)
        w.add_box(38, 0.15, 4, 26, 0.5, 8, m_wood)  # Wide safe bridge
        w.add_cyl(58, -1.0, 4, 22.0, 19.0, 2.0, 16, m_sand)
        # Coastal Beacon Lighthouse & Fishing Pier
        w.add_cyl(64, 5.5, -4, 3.0, 2.0, 11.0, 10, m_white)
        w.add_cyl(64, 11.8, -4, 2.2, 2.2, 1.8, 10, m_red)
        w.add_dome(64, 13.0, -4, 2.2, m_red, segs=10, rings=5, squash_y=0.6)
        w.add_box(54, 0.25, 18, 8, 0.6, 16, m_wood)

        # Tropical Palm Groves & Coastal Rocks around all 3 islets
        for px, pz, h in [
            (-16, -14, 6.4), (16, -14, 6.8), (-20, 14, 5.8), (18, 16, 6.2),
            (-12, 24, 5.6), (12, 24, 6.0), (-50, -10, 6.2), (-64, 16, 5.8),
            (50, -8, 6.0), (68, 12, 6.4),
        ]:
            w.add_cyl(px, h * 0.5, pz, 0.36, 0.24, h, 7, m_wood)
            w.add_dome(px, h + 0.3, pz, 2.8, m_palm_leaf, segs=8, rings=4, squash_y=0.35)
        for rx, rz, rr in [(-28, -22, 3.2), (28, -20, 3.4), (0, -32, 3.8)]:
            w.add_dome(rx, 0.4, rz, rr, m_rock, segs=7, rings=4, squash_y=0.9)

        return w.export_glb(os.path.join(OUT_DIR, "Kame_House_Island.glb"))

    print("=== V21 Stage 2: Building 4 New Konoha-Scale Playable Worlds ===")
    t1 = build_sabaody()
    t2 = build_dressrosa()
    t3 = build_mount_paozu()
    t4 = build_kame_house()
    print(f"=== V21 COMPLETE: Sabaody={t1}, Dressrosa={t2}, Mount_Paozu={t3}, Kame_House={t4} tris ===")


if __name__ == "__main__":
    if "--textures-only" in sys.argv:
        generate_textures()
    else:
        build_worlds_in_blender()
