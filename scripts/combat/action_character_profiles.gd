class_name ActionCharProfiles
extends RefCounted

# ==============================================================================
# ANIME ULTIMATE NAKAMA — 26 CHARACTER-SPECIFIC REAL-TIME ACTION COMBAT PROFILES
# Every single playable character has distinct combat stats, reach, attack speed,
# character-faithful combo chains (4-hit Gum-Gum for Luffy, 4-hit Santoryu for
# Zoro, unique 3D VFX per step for all 26 heroes), dodge style, defensive/parry
# identity, signature specials, and transformation gameplay modifiers.
# ==============================================================================

static func get_profile(cid: String) -> Dictionary:
	var profiles := _all_profiles()
	if profiles.has(cid):
		return (profiles[cid] as Dictionary).duplicate(true)
	return (profiles["CHAR_LUFFY"] as Dictionary).duplicate(true)

static func get_all_ids() -> Array:
	return _all_profiles().keys()

static func _all_profiles() -> Dictionary:
	return {
		# ======================= ONE PIECE (7) =======================
		"CHAR_LUFFY": {
			"style": "Gum-Gum Elastic Brawler", "move_speed": 11.5, "atk_speed": 1.16, "reach": 7.6,
			"knockback": 4.4, "block_mit": 0.74, "parry_win": 0.30, "dodge_dist": 5.8,
			"dodge_style": "gum_snap", "defense_style": "gum_balloon", "weapon_prop": "",
			"combo": [
				{"name": "Gum-Gum Pistol",  "mult": 0.98, "reach": 7.4, "dur": 0.27, "kb": 2.8, "fx": "punch",   "vfx": "rubber_punch",   "aoe": false, "clip": "attack_basic"},
				{"name": "Gum-Gum Whip",    "mult": 1.14, "reach": 7.8, "dur": 0.29, "kb": 3.8, "fx": "punch",   "vfx": "rubber_whip",    "aoe": true,  "clip": "attack_basic"},
				{"name": "Gum-Gum Gatling", "mult": 1.28, "reach": 7.6, "dur": 0.32, "kb": 3.2, "fx": "gatling", "vfx": "rubber_gatling", "aoe": false, "clip": "attack_basic"},
				{"name": "Gum-Gum Bazooka", "mult": 1.64, "reach": 8.4, "dur": 0.38, "kb": 7.4, "fx": "gatling", "vfx": "rubber_bazooka", "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_GUM_GATLING", "sp2": "ATK_RED_HAWK", "ult": "ATK_BAJRANG",
			"tf_bonus": {"atk_speed": 1.34, "reach_add": 1.8, "move_speed": 13.4, "label": "Gear 5 Bounce"}
		},
		"CHAR_ZORO": {
			"style": "Three Sword Style (Santoryu)", "move_speed": 11.2, "atk_speed": 1.22, "reach": 4.8,
			"knockback": 4.0, "block_mit": 0.82, "parry_win": 0.35, "dodge_dist": 5.6,
			"dodge_style": "iaijutsu_step", "defense_style": "three_sword_parry", "weapon_prop": "santoryu_3blades",
			"combo": [
				{"name": "Santoryu Cross Cut",  "mult": 1.04, "reach": 4.6, "dur": 0.24, "kb": 2.2, "fx": "slash", "vfx": "santoryu_h",    "aoe": false, "clip": "attack_basic"},
				{"name": "Rising Tiger Fang",   "mult": 1.20, "reach": 4.9, "dur": 0.26, "kb": 3.0, "fx": "slash", "vfx": "santoryu_diag", "aoe": false, "clip": "attack_basic"},
				{"name": "108 Pound Phoenix",   "mult": 1.32, "reach": 7.2, "dur": 0.28, "kb": 4.0, "fx": "slash", "vfx": "santoryu_wave", "aoe": true,  "clip": "attack_basic"},
				{"name": "Oni Giri Whirlwind",  "mult": 1.68, "reach": 5.6, "dur": 0.36, "kb": 6.2, "fx": "slash", "vfx": "santoryu_spin", "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_ONI_GIRI", "sp2": "ATK_TATSUMAKI", "ult": "ATK_3000_WORLDS",
			"tf_bonus": {"atk_speed": 1.40, "reach_add": 1.5, "move_speed": 12.8, "label": "Asura Nine-Sword"}
		},
		"CHAR_SANJI": {
			"style": "Black Leg Aerial Kicks", "move_speed": 12.4, "atk_speed": 1.28, "reach": 3.8,
			"knockback": 3.6, "block_mit": 0.70, "parry_win": 0.30, "dodge_dist": 6.4,
			"dodge_style": "sky_walk", "defense_style": "leg_deflect", "weapon_prop": "",
			"combo": [
				{"name": "Collier Kick",      "mult": 0.96, "reach": 3.6, "dur": 0.22, "kb": 2.0, "fx": "punch", "vfx": "flame_kick", "aoe": false, "clip": "attack_basic"},
				{"name": "Party Table Spin",  "mult": 1.16, "reach": 4.2, "dur": 0.26, "kb": 3.2, "fx": "punch", "vfx": "flame_kick", "aoe": true,  "clip": "attack_basic"},
				{"name": "Concasse Axe-Drop", "mult": 1.54, "reach": 4.5, "dur": 0.34, "kb": 5.8, "fx": "punch", "vfx": "flame_kick", "aoe": false, "clip": "attack_heavy"},
			],
			"sp1": "ATK_SANJI_PARTY", "sp2": "ATK_DIABLE", "ult": "ATK_IFRIT_BOEUF",
			"tf_bonus": {"atk_speed": 1.45, "reach_add": 1.0, "move_speed": 14.2, "label": "Diable Jambe Flame"}
		},
		"CHAR_NAMI": {
			"style": "Clima-Tact Weather Caster", "move_speed": 10.6, "atk_speed": 1.08, "reach": 7.8,
			"knockback": 3.0, "block_mit": 0.68, "parry_win": 0.28, "dodge_dist": 5.6,
			"dodge_style": "mirage_tempo", "defense_style": "gust_barrier", "weapon_prop": "",
			"combo": [
				{"name": "Heat Ball Flick",   "mult": 0.92, "reach": 7.4, "dur": 0.27, "kb": 1.8, "fx": "zap",       "vfx": "ki_blast",      "aoe": false, "clip": "attack_basic"},
				{"name": "Gust Sword Arc",    "mult": 1.12, "reach": 7.8, "dur": 0.29, "kb": 3.2, "fx": "zap",       "vfx": "sword_wave",    "aoe": true,  "clip": "attack_basic"},
				{"name": "Thunderbolt Tempo", "mult": 1.52, "reach": 8.6, "dur": 0.36, "kb": 4.8, "fx": "lightning", "vfx": "lightning_arc", "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_NAMI_CYCLONE", "sp2": "ATK_CLIMA_BOLT", "ult": "ATK_ZEUS_TEMP",
			"tf_bonus": {"atk_speed": 1.24, "reach_add": 2.0, "move_speed": 12.0, "label": "Zeus Storm Cloud"}
		},
		"CHAR_SHANKS": {
			"style": "Emperor Haki Swordsman", "move_speed": 11.5, "atk_speed": 1.22, "reach": 4.9,
			"knockback": 4.8, "block_mit": 0.84, "parry_win": 0.35, "dodge_dist": 5.8,
			"dodge_style": "haki_flash", "defense_style": "conqueror_parry", "weapon_prop": "",
			"combo": [
				{"name": "Gryphon Draw",     "mult": 1.08, "reach": 4.7, "dur": 0.24, "kb": 2.6, "fx": "slash", "vfx": "sword_h",    "aoe": false, "clip": "attack_basic"},
				{"name": "Crimson Haki Arc", "mult": 1.26, "reach": 5.4, "dur": 0.27, "kb": 3.8, "fx": "slash", "vfx": "sword_diag", "aoe": true,  "clip": "attack_basic"},
				{"name": "Emperor Cleave",   "mult": 1.66, "reach": 6.2, "dur": 0.35, "kb": 6.6, "fx": "slash", "vfx": "sword_wave", "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_SHANKS_CRIMSON", "sp2": "ATK_SHANKS_HAKI", "ult": "ATK_DIVINE_DEP",
			"tf_bonus": {"atk_speed": 1.36, "reach_add": 1.5, "move_speed": 13.0, "label": "Conqueror Surge"}
		},
		"CHAR_WHITEBEARD": {
			"style": "Tremor Colossus", "move_speed": 9.6, "atk_speed": 0.88, "reach": 5.6,
			"knockback": 7.0, "block_mit": 0.86, "parry_win": 0.30, "dodge_dist": 4.4,
			"dodge_style": "quake_stomp", "defense_style": "gura_wall", "weapon_prop": "",
			"combo": [
				{"name": "Murakumogiri Sweep", "mult": 1.22, "reach": 5.2, "dur": 0.34, "kb": 4.4, "fx": "slash", "vfx": "sword_h",    "aoe": true,  "clip": "attack_basic"},
				{"name": "Air-Crack Punch",    "mult": 1.40, "reach": 5.8, "dur": 0.36, "kb": 6.0, "fx": "punch", "vfx": "quake_slam", "aoe": true,  "clip": "attack_basic"},
				{"name": "Seismic Slam",       "mult": 1.80, "reach": 6.6, "dur": 0.44, "kb": 8.2, "fx": "punch", "vfx": "quake_slam", "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_WB_AIRCRACK", "sp2": "ATK_WB_HELM", "ult": "ATK_GURA_QUAKE",
			"tf_bonus": {"atk_speed": 1.08, "reach_add": 2.0, "move_speed": 11.0, "label": "World-Shaker Quake"}
		},
		"CHAR_LAW": {
			"style": "Ope-Ope Room Tactician", "move_speed": 11.4, "atk_speed": 1.16, "reach": 5.8,
			"knockback": 3.4, "block_mit": 0.76, "parry_win": 0.33, "dodge_dist": 6.8,
			"dodge_style": "room_shambles", "defense_style": "curtain_shield", "weapon_prop": "",
			"combo": [
				{"name": "Kikoku Scalpel", "mult": 1.02, "reach": 5.0, "dur": 0.25, "kb": 2.0, "fx": "slash", "vfx": "sword_diag", "aoe": false, "clip": "attack_basic"},
				{"name": "Room Amputate",  "mult": 1.20, "reach": 6.0, "dur": 0.28, "kb": 3.2, "fx": "slash", "vfx": "room_cut",   "aoe": true,  "clip": "attack_basic"},
				{"name": "Injection Shot", "mult": 1.56, "reach": 6.8, "dur": 0.35, "kb": 5.2, "fx": "zap",   "vfx": "ki_beam",    "aoe": false, "clip": "attack_heavy"},
			],
			"sp1": "ATK_LAW_SHAMBLES", "sp2": "ATK_LAW_INJECTION", "ult": "ATK_ROOM_SHAM",
			"tf_bonus": {"atk_speed": 1.32, "reach_add": 2.2, "move_speed": 13.0, "label": "K-ROOM Awakening"}
		},

		# ======================= NARUTO (7) =======================
		"CHAR_NARUTO": {
			"style": "Shadow Clone & Rasengan", "move_speed": 11.8, "atk_speed": 1.24, "reach": 4.2,
			"knockback": 4.0, "block_mit": 0.74, "parry_win": 0.30, "dodge_dist": 5.8,
			"dodge_style": "clone_feint", "defense_style": "chakra_cloak", "weapon_prop": "",
			"combo": [
				{"name": "Uzumaki Barrage",     "mult": 0.98, "reach": 3.8, "dur": 0.23, "kb": 2.0, "fx": "clones", "vfx": "shadow_clone", "aoe": false, "clip": "attack_basic"},
				{"name": "Clone Launch Kick",   "mult": 1.16, "reach": 4.4, "dur": 0.25, "kb": 3.4, "fx": "clones", "vfx": "shadow_clone", "aoe": true,  "clip": "attack_basic"},
				{"name": "Point-Blank Rasengan","mult": 1.56, "reach": 4.8, "dur": 0.33, "kb": 6.0, "fx": "beam",   "vfx": "rasengan_hit", "aoe": false, "clip": "attack_heavy"},
			],
			"sp1": "ATK_CLONES", "sp2": "ATK_RASENGAN", "ult": "ATK_RASENSHUR",
			"tf_bonus": {"atk_speed": 1.40, "reach_add": 1.4, "move_speed": 14.0, "label": "Kurama Chakra Mode"}
		},
		"CHAR_KAKASHI": {
			"style": "Copy Ninja Precision", "move_speed": 11.6, "atk_speed": 1.22, "reach": 4.4,
			"knockback": 3.6, "block_mit": 0.80, "parry_win": 0.34, "dodge_dist": 6.0,
			"dodge_style": "substitution_warp", "defense_style": "mud_wall_guard", "weapon_prop": "",
			"combo": [
				{"name": "Kunai Flash",           "mult": 1.00, "reach": 4.4, "dur": 0.23, "kb": 1.8, "fx": "slash",     "vfx": "sword_h",       "aoe": false, "clip": "attack_basic"},
				{"name": "Lightning Hound Sweep", "mult": 1.18, "reach": 5.0, "dur": 0.26, "kb": 3.0, "fx": "zap",       "vfx": "lightning_arc", "aoe": true,  "clip": "attack_basic"},
				{"name": "Raikiri Thrust",        "mult": 1.56, "reach": 5.6, "dur": 0.33, "kb": 5.4, "fx": "lightning", "vfx": "lightning_arc", "aoe": false, "clip": "attack_heavy"},
			],
			"sp1": "ATK_CHIDORI", "sp2": "ATK_RAIKIRI", "ult": "ATK_KAMUI",
			"tf_bonus": {"atk_speed": 1.38, "reach_add": 1.5, "move_speed": 13.2, "label": "Double Mangekyo"}
		},
		"CHAR_SASUKE": {
			"style": "Sharingan Blade & Lightning", "move_speed": 12.0, "atk_speed": 1.26, "reach": 4.6,
			"knockback": 3.8, "block_mit": 0.82, "parry_win": 0.35, "dodge_dist": 6.4,
			"dodge_style": "amenotejikara", "defense_style": "susanoo_rib", "weapon_prop": "",
			"combo": [
				{"name": "Kusanagi Draw",       "mult": 1.02, "reach": 4.4, "dur": 0.22, "kb": 2.0, "fx": "slash",     "vfx": "sword_diag",    "aoe": false, "clip": "attack_basic"},
				{"name": "Chidori Stream",      "mult": 1.20, "reach": 5.0, "dur": 0.25, "kb": 3.2, "fx": "zap",       "vfx": "lightning_arc", "aoe": true,  "clip": "attack_basic"},
				{"name": "Lion's Barrage Slash","mult": 1.58, "reach": 5.4, "dur": 0.33, "kb": 5.6, "fx": "lightning", "vfx": "sword_x",       "aoe": false, "clip": "attack_heavy"},
			],
			"sp1": "ATK_CHIDORI", "sp2": "ATK_AMATERASU", "ult": "ATK_INDRA_ARROW",
			"tf_bonus": {"atk_speed": 1.42, "reach_add": 2.0, "move_speed": 13.6, "label": "Susanoo Armored"}
		},
		"CHAR_SAKURA": {
			"style": "Byakugo Heavy Brawler", "move_speed": 10.6, "atk_speed": 1.04, "reach": 4.0,
			"knockback": 6.2, "block_mit": 0.78, "parry_win": 0.30, "dodge_dist": 5.0,
			"dodge_style": "chakra_leap", "defense_style": "byakugo_guard", "weapon_prop": "",
			"combo": [
				{"name": "Chakra Palm",          "mult": 1.08, "reach": 3.6, "dur": 0.27, "kb": 3.2, "fx": "punch", "vfx": "impact",     "aoe": false, "clip": "attack_basic"},
				{"name": "Cherry Uppercut",      "mult": 1.26, "reach": 3.8, "dur": 0.29, "kb": 4.4, "fx": "punch", "vfx": "impact",     "aoe": false, "clip": "attack_basic"},
				{"name": "Shanaro Ground Smash", "mult": 1.70, "reach": 5.2, "dur": 0.38, "kb": 7.4, "fx": "punch", "vfx": "quake_slam", "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_CHERRY_SMASH", "sp2": "ATK_SAKURA_CRATER", "ult": "ATK_SAKURA_BYAKUGO",
			"tf_bonus": {"atk_speed": 1.24, "reach_add": 1.2, "move_speed": 12.2, "label": "100 Healings Seal"}
		},
		"CHAR_ITACHI": {
			"style": "Crow Genjutsu & Amaterasu", "move_speed": 11.6, "atk_speed": 1.22, "reach": 6.6,
			"knockback": 3.4, "block_mit": 0.82, "parry_win": 0.36, "dodge_dist": 6.6,
			"dodge_style": "crow_dissolve", "defense_style": "yata_mirror", "weapon_prop": "",
			"combo": [
				{"name": "Crow Shuriken",      "mult": 0.98, "reach": 6.4, "dur": 0.23, "kb": 1.8, "fx": "slash", "vfx": "ki_blast",   "aoe": false, "clip": "attack_basic"},
				{"name": "Fireball Burst",     "mult": 1.18, "reach": 7.0, "dur": 0.27, "kb": 3.2, "fx": "beam",  "vfx": "ki_beam",    "aoe": true,  "clip": "attack_basic"},
				{"name": "Amaterasu Ignition", "mult": 1.58, "reach": 7.6, "dur": 0.35, "kb": 5.0, "fx": "zap",   "vfx": "flame_kick", "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_ITACHI_FIRE", "sp2": "ATK_ITACHI_TSUKU", "ult": "ATK_AMATERASU",
			"tf_bonus": {"atk_speed": 1.36, "reach_add": 1.8, "move_speed": 13.0, "label": "Mangekyo Susanoo"}
		},
		"CHAR_GAARA": {
			"style": "Sand Fortress Controller", "move_speed": 10.2, "atk_speed": 1.02, "reach": 7.4,
			"knockback": 4.6, "block_mit": 0.88, "parry_win": 0.32, "dodge_dist": 5.2,
			"dodge_style": "sand_glide", "defense_style": "absolute_sand_shield", "weapon_prop": "",
			"combo": [
				{"name": "Sand Shuriken",     "mult": 0.98, "reach": 7.2, "dur": 0.27, "kb": 2.4, "fx": "punch", "vfx": "ki_blast",   "aoe": false, "clip": "attack_basic"},
				{"name": "Desert Wave",       "mult": 1.18, "reach": 7.6, "dur": 0.31, "kb": 4.0, "fx": "punch", "vfx": "sword_wave", "aoe": true,  "clip": "attack_basic"},
				{"name": "Sand Coffin Crush", "mult": 1.58, "reach": 8.0, "dur": 0.38, "kb": 6.0, "fx": "punch", "vfx": "quake_slam", "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_GAARA_WAVE", "sp2": "ATK_GAARA_SPEAR", "ult": "ATK_SAND_COFFIN",
			"tf_bonus": {"atk_speed": 1.20, "reach_add": 2.0, "move_speed": 11.4, "label": "Kazekage Sand Storm"}
		},
		"CHAR_MADARA": {
			"style": "Uchiha Warlord", "move_speed": 11.2, "atk_speed": 1.18, "reach": 5.2,
			"knockback": 5.4, "block_mit": 0.86, "parry_win": 0.34, "dodge_dist": 5.8,
			"dodge_style": "rinnegan_shift", "defense_style": "gunbai_reflect", "weapon_prop": "",
			"combo": [
				{"name": "Gunbai Sweep",        "mult": 1.10, "reach": 5.0, "dur": 0.25, "kb": 3.2, "fx": "slash", "vfx": "sword_h", "aoe": true,  "clip": "attack_basic"},
				{"name": "Majestic Flame Arc",  "mult": 1.28, "reach": 6.0, "dur": 0.29, "kb": 4.4, "fx": "beam",  "vfx": "ki_beam", "aoe": true,  "clip": "attack_basic"},
				{"name": "Susanoo Twin Cleave", "mult": 1.68, "reach": 6.8, "dur": 0.37, "kb": 7.0, "fx": "slash", "vfx": "sword_x", "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_MADARA_FLAME", "sp2": "ATK_MADARA_SUSAN", "ult": "ATK_METEOR_DROP",
			"tf_bonus": {"atk_speed": 1.32, "reach_add": 2.0, "move_speed": 12.8, "label": "Perfect Susanoo"}
		},

		# ======================= DRAGON BALL Z (7) =======================
		"CHAR_GOKU": {
			"style": "Saiyan Martial Arts & Ki", "move_speed": 12.2, "atk_speed": 1.28, "reach": 4.4,
			"knockback": 4.4, "block_mit": 0.78, "parry_win": 0.32, "dodge_dist": 6.6,
			"dodge_style": "instant_transmission", "defense_style": "ki_deflect", "weapon_prop": "",
			"combo": [
				{"name": "Meteor Jab",         "mult": 1.00, "reach": 4.0, "dur": 0.22, "kb": 2.2, "fx": "punch", "vfx": "shadow_clone", "aoe": false, "clip": "attack_basic"},
				{"name": "Z-Vanish Ki Volley", "mult": 1.18, "reach": 5.6, "dur": 0.25, "kb": 3.4, "fx": "beam",  "vfx": "ki_blast",     "aoe": false, "clip": "attack_basic"},
				{"name": "Dragon Fist Beam",   "mult": 1.58, "reach": 6.4, "dur": 0.33, "kb": 6.4, "fx": "beam",  "vfx": "ki_beam",      "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_KAIOKEN", "sp2": "ATK_KAMEHAMEHA", "ult": "ATK_SPIRIT_BOMB",
			"tf_bonus": {"atk_speed": 1.48, "reach_add": 1.5, "move_speed": 14.4, "label": "Super Saiyan Surge"}
		},
		"CHAR_VEGETA": {
			"style": "Saiyan Prince Assault", "move_speed": 12.0, "atk_speed": 1.26, "reach": 4.6,
			"knockback": 4.6, "block_mit": 0.78, "parry_win": 0.31, "dodge_dist": 6.4,
			"dodge_style": "z_vanish", "defense_style": "royal_guard", "weapon_prop": "",
			"combo": [
				{"name": "Pride Knuckle",    "mult": 1.02, "reach": 4.0, "dur": 0.22, "kb": 2.4, "fx": "punch", "vfx": "impact",   "aoe": false, "clip": "attack_basic"},
				{"name": "Galick Ki Barrage","mult": 1.20, "reach": 6.0, "dur": 0.25, "kb": 3.6, "fx": "beam",  "vfx": "ki_blast", "aoe": false, "clip": "attack_basic"},
				{"name": "Big Bang Blast",   "mult": 1.60, "reach": 6.6, "dur": 0.33, "kb": 6.2, "fx": "beam",  "vfx": "ki_beam",  "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_GALICK_GUN", "sp2": "ATK_VEG_BIGBANG", "ult": "ATK_FINAL_FLASH",
			"tf_bonus": {"atk_speed": 1.46, "reach_add": 1.6, "move_speed": 14.0, "label": "Super Saiyan Blue"}
		},
		"CHAR_GOHAN": {
			"style": "Hybrid Potential Striker", "move_speed": 12.0, "atk_speed": 1.24, "reach": 4.4,
			"knockback": 4.4, "block_mit": 0.76, "parry_win": 0.32, "dodge_dist": 6.2,
			"dodge_style": "z_vanish", "defense_style": "mystic_guard", "weapon_prop": "",
			"combo": [
				{"name": "Potential Strike",    "mult": 1.00, "reach": 4.0, "dur": 0.23, "kb": 2.2, "fx": "punch", "vfx": "impact",   "aoe": false, "clip": "attack_basic"},
				{"name": "Soaring Dragon Kick", "mult": 1.18, "reach": 4.6, "dur": 0.26, "kb": 3.4, "fx": "punch", "vfx": "ki_blast", "aoe": false, "clip": "attack_basic"},
				{"name": "Masenko Burst",       "mult": 1.58, "reach": 6.4, "dur": 0.33, "kb": 6.0, "fx": "beam",  "vfx": "ki_beam",  "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_GOHAN_MASENKO", "sp2": "ATK_GOHAN_RUSH", "ult": "ATK_MASENKO",
			"tf_bonus": {"atk_speed": 1.44, "reach_add": 1.5, "move_speed": 13.8, "label": "Potential Unleashed"}
		},
		"CHAR_PICCOLO": {
			"style": "Namekian Stretch & Energy", "move_speed": 10.8, "atk_speed": 1.12, "reach": 6.4,
			"knockback": 4.4, "block_mit": 0.82, "parry_win": 0.32, "dodge_dist": 5.4,
			"dodge_style": "namek_dash", "defense_style": "elastic_parry", "weapon_prop": "",
			"combo": [
				{"name": "Mystic Stretch Hook", "mult": 1.04, "reach": 6.2, "dur": 0.26, "kb": 2.8, "fx": "punch", "vfx": "stretch_arm", "aoe": false, "clip": "attack_basic"},
				{"name": "Demon Stretch Slam",  "mult": 1.20, "reach": 6.6, "dur": 0.28, "kb": 3.8, "fx": "punch", "vfx": "stretch_arm", "aoe": false, "clip": "attack_basic"},
				{"name": "Light Grenade Beam",  "mult": 1.58, "reach": 7.4, "dur": 0.36, "kb": 6.0, "fx": "beam",  "vfx": "ki_beam",     "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_PIC_HELLZONE", "sp2": "ATK_PIC_LIGHTGREN", "ult": "ATK_SPEC_BEAM",
			"tf_bonus": {"atk_speed": 1.28, "reach_add": 1.8, "move_speed": 12.2, "label": "Orange Namekian"}
		},
		"CHAR_FRIEZA": {
			"style": "Hovering Tyrant Beams", "move_speed": 12.4, "atk_speed": 1.22, "reach": 7.6,
			"knockback": 4.0, "block_mit": 0.76, "parry_win": 0.30, "dodge_dist": 6.8,
			"dodge_style": "hover_glide", "defense_style": "psychic_barrier", "weapon_prop": "",
			"combo": [
				{"name": "Death Finger Ray",  "mult": 1.02, "reach": 7.4, "dur": 0.24, "kb": 2.0, "fx": "beam",  "vfx": "ki_beam",    "aoe": false, "clip": "attack_basic"},
				{"name": "Emperor Tail Lash", "mult": 1.18, "reach": 5.8, "dur": 0.26, "kb": 3.8, "fx": "punch", "vfx": "sword_h",    "aoe": true,  "clip": "attack_basic"},
				{"name": "Death Saucer Twin", "mult": 1.58, "reach": 8.0, "dur": 0.35, "kb": 5.6, "fx": "slash", "vfx": "sword_wave", "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_DEATH_BEAM", "sp2": "ATK_FRI_SAUCER", "ult": "ATK_FRI_SUPERNOVA",
			"tf_bonus": {"atk_speed": 1.40, "reach_add": 2.0, "move_speed": 14.0, "label": "Golden Frieza"}
		},
		"CHAR_TRUNKS": {
			"style": "Future Sword & Ki", "move_speed": 11.8, "atk_speed": 1.24, "reach": 4.8,
			"knockback": 4.0, "block_mit": 0.78, "parry_win": 0.33, "dodge_dist": 6.0,
			"dodge_style": "z_vanish", "defense_style": "blade_guard", "weapon_prop": "",
			"combo": [
				{"name": "Shining Slash",          "mult": 1.02, "reach": 4.6, "dur": 0.23, "kb": 2.2, "fx": "slash", "vfx": "sword_h",    "aoe": false, "clip": "attack_basic"},
				{"name": "Rising Ki Arc",          "mult": 1.20, "reach": 5.2, "dur": 0.26, "kb": 3.4, "fx": "slash", "vfx": "sword_diag", "aoe": false, "clip": "attack_basic"},
				{"name": "Burning Slash Finisher", "mult": 1.58, "reach": 6.2, "dur": 0.34, "kb": 5.8, "fx": "beam",  "vfx": "sword_wave", "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_TRK_BUSTER", "sp2": "ATK_BURNING_ATK", "ult": "ATK_TRK_HEATDOME",
			"tf_bonus": {"atk_speed": 1.40, "reach_add": 1.6, "move_speed": 13.4, "label": "Super Saiyan Rage"}
		},
		"CHAR_A18": {
			"style": "Infinite Reactor Striker", "move_speed": 11.6, "atk_speed": 1.24, "reach": 4.8,
			"knockback": 3.8, "block_mit": 0.84, "parry_win": 0.32, "dodge_dist": 5.8,
			"dodge_style": "cyber_dash", "defense_style": "android_barrier", "weapon_prop": "",
			"combo": [
				{"name": "Reactor Snap Kick", "mult": 0.98, "reach": 4.2, "dur": 0.22, "kb": 2.2, "fx": "punch", "vfx": "impact",   "aoe": false, "clip": "attack_basic"},
				{"name": "Sadistic Ki Combo", "mult": 1.18, "reach": 5.4, "dur": 0.25, "kb": 3.4, "fx": "beam",  "vfx": "ki_blast", "aoe": false, "clip": "attack_basic"},
				{"name": "Power Blitz Shot",  "mult": 1.54, "reach": 6.6, "dur": 0.33, "kb": 5.4, "fx": "beam",  "vfx": "ki_beam",  "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_POWER_BLITZ", "sp2": "ATK_A18_SADISTIC", "ult": "ATK_A18_ACCEL",
			"tf_bonus": {"atk_speed": 1.40, "reach_add": 1.4, "move_speed": 13.0, "label": "Infinite Overdrive"}
		},

		# ======================= BLEACH (5) =======================
		"CHAR_ICHIGO": {
			"style": "Zangetsu Soul Reaper", "move_speed": 12.2, "atk_speed": 1.26, "reach": 5.0,
			"knockback": 4.4, "block_mit": 0.78, "parry_win": 0.33, "dodge_dist": 6.6,
			"dodge_style": "flash_step", "defense_style": "zangetsu_guard", "weapon_prop": "",
			"combo": [
				{"name": "Zangetsu Cleave",    "mult": 1.04, "reach": 4.8, "dur": 0.23, "kb": 2.4, "fx": "slash", "vfx": "sword_h",    "aoe": false, "clip": "attack_basic"},
				{"name": "Shunpo Cross Slash", "mult": 1.22, "reach": 5.2, "dur": 0.25, "kb": 3.4, "fx": "slash", "vfx": "sword_x",    "aoe": false, "clip": "attack_basic"},
				{"name": "Getsuga Crescent",   "mult": 1.62, "reach": 7.0, "dur": 0.34, "kb": 6.0, "fx": "beam",  "vfx": "sword_wave", "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_GETSUGA_TENSHO", "sp2": "ATK_BANKAI_FLASH", "ult": "ATK_BLACK_GETSUGA",
			"tf_bonus": {"atk_speed": 1.48, "reach_add": 1.8, "move_speed": 14.6, "label": "Bankai: Tensa Zangetsu"}
		},
		"CHAR_AIZEN": {
			"style": "Kyoka Illusion & Kido", "move_speed": 11.8, "atk_speed": 1.24, "reach": 5.8,
			"knockback": 4.2, "block_mit": 0.86, "parry_win": 0.36, "dodge_dist": 6.8,
			"dodge_style": "kyoka_mirage", "defense_style": "dankuu_barrier", "weapon_prop": "",
			"combo": [
				{"name": "Kyoka Suigetsu Cut",  "mult": 1.04, "reach": 5.2, "dur": 0.23, "kb": 2.2, "fx": "slash", "vfx": "sword_diag", "aoe": false, "clip": "attack_basic"},
				{"name": "Illusion Feint Slash","mult": 1.22, "reach": 6.0, "dur": 0.25, "kb": 3.4, "fx": "zap",   "vfx": "room_cut",   "aoe": true,  "clip": "attack_basic"},
				{"name": "Hado Burst",          "mult": 1.64, "reach": 7.2, "dur": 0.34, "kb": 5.8, "fx": "beam",  "vfx": "ki_beam",    "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_SHATTER_ILLUSION", "sp2": "ATK_RAIKOHU", "ult": "ATK_KUROHITSUGI",
			"tf_bonus": {"atk_speed": 1.42, "reach_add": 2.2, "move_speed": 13.8, "label": "Hogyoku Transcendence"}
		},
		"CHAR_GRIMMJOW": {
			"style": "Feral Arrancar Claws", "move_speed": 12.8, "atk_speed": 1.34, "reach": 4.2,
			"knockback": 4.2, "block_mit": 0.72, "parry_win": 0.30, "dodge_dist": 7.0,
			"dodge_style": "sonido_blink", "defense_style": "hierro_guard", "weapon_prop": "",
			"combo": [
				{"name": "Pantera Claw Rip", "mult": 1.02, "reach": 4.0, "dur": 0.20, "kb": 2.2, "fx": "slash", "vfx": "claw_rend", "aoe": false, "clip": "attack_basic"},
				{"name": "Feral Spin Rake",  "mult": 1.20, "reach": 4.6, "dur": 0.23, "kb": 3.4, "fx": "slash", "vfx": "claw_rend", "aoe": true,  "clip": "attack_basic"},
				{"name": "Point-Blank Cero", "mult": 1.60, "reach": 6.4, "dur": 0.32, "kb": 6.2, "fx": "beam",  "vfx": "ki_beam",   "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_CERO_BARRAGE", "sp2": "ATK_GARRA_PANTERA", "ult": "ATK_GRAN_REY_CERO",
			"tf_bonus": {"atk_speed": 1.52, "reach_add": 1.6, "move_speed": 14.8, "label": "Resurreccion: Pantera"}
		},
		"CHAR_URAHARA": {
			"style": "Benihime & Kido Tactician", "move_speed": 11.4, "atk_speed": 1.20, "reach": 5.4,
			"knockback": 3.6, "block_mit": 0.84, "parry_win": 0.35, "dodge_dist": 6.4,
			"dodge_style": "gigai_decoy", "defense_style": "chigasumi_shield", "weapon_prop": "",
			"combo": [
				{"name": "Benihime Cane Cut",    "mult": 1.02, "reach": 4.8, "dur": 0.23, "kb": 2.0, "fx": "slash", "vfx": "sword_h",    "aoe": false, "clip": "attack_basic"},
				{"name": "Crimson Mist Arc",     "mult": 1.20, "reach": 5.6, "dur": 0.26, "kb": 3.2, "fx": "slash", "vfx": "sword_diag", "aoe": true,  "clip": "attack_basic"},
				{"name": "Kamisori Crimson Wave","mult": 1.56, "reach": 6.8, "dur": 0.34, "kb": 5.2, "fx": "beam",  "vfx": "sword_wave", "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_CHIGASUMI_SHIELD", "sp2": "ATK_KAMISORI_BENIHIME", "ult": "ATK_SHIBARI_BENIHIME",
			"tf_bonus": {"atk_speed": 1.36, "reach_add": 1.8, "move_speed": 13.2, "label": "Kannonbiraki Benihime"}
		},
		"CHAR_KENPACHI": {
			"style": "Berserker Heavy Cleave", "move_speed": 10.6, "atk_speed": 0.96, "reach": 5.4,
			"knockback": 6.8, "block_mit": 0.80, "parry_win": 0.31, "dodge_dist": 4.8,
			"dodge_style": "reiatsu_charge", "defense_style": "iron_stance", "weapon_prop": "",
			"combo": [
				{"name": "Zaraki Overhead Hack", "mult": 1.22, "reach": 5.0, "dur": 0.32, "kb": 4.2, "fx": "slash", "vfx": "sword_diag", "aoe": false, "clip": "attack_basic"},
				{"name": "Jagged Wide Cleave",   "mult": 1.40, "reach": 5.6, "dur": 0.34, "kb": 5.4, "fx": "slash", "vfx": "sword_h",    "aoe": true,  "clip": "attack_basic"},
				{"name": "Ryodan Two-Hand Smash","mult": 1.82, "reach": 6.4, "dur": 0.42, "kb": 8.0, "fx": "slash", "vfx": "sword_x",    "aoe": true,  "clip": "attack_heavy"},
			],
			"sp1": "ATK_BATTLE_FRENZY", "sp2": "ATK_REIATSU_CRUSH", "ult": "ATK_KENDO_TWO_HAND",
			"tf_bonus": {"atk_speed": 1.18, "reach_add": 2.2, "move_speed": 12.2, "label": "Nozarashi Unsealed"}
		},
	}
