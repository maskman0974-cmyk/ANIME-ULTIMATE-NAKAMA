class_name CombatCinematic
extends RefCounted

# ==============================================================================
# ANU REUSABLE ANIME CINEMATIC BATTLE FRAMEWORK (v15)
# Data-driven attack presentation profiles inspired by DBZ Dokkan Battle,
# adapted to ANU's third-person hybrid turn-based combat system.
# Differentiates Basic, Heavy, Sword, Martial, Energy, AoE, Transformation,
# Ultimate/Signature, Boss, and K.O. Finisher presentations cleanly.
# ==============================================================================

const TIER_BASIC     := "BASIC"
const TIER_HEAVY     := "HEAVY"
const TIER_SWORD     := "SWORD"
const TIER_MARTIAL   := "MARTIAL"
const TIER_ENERGY    := "ENERGY"
const TIER_AOE       := "AOE"
const TIER_TRANSFORM := "TRANSFORM"
const TIER_ULTIMATE  := "ULTIMATE"
const TIER_BOSS      := "BOSS"

# Character visual monogram / emblem tags & accent colors for portrait cut-ins
const HERO_BADGES := {
	"CHAR_LUFFY":      {"tag": "STRAW HAT",    "emblem": "☠",  "col": Color(0.96, 0.22, 0.20)},
	"CHAR_ZORO":       {"tag": "3-SWORD",      "emblem": "⚔",  "col": Color(0.18, 0.84, 0.42)},
	"CHAR_SANJI":      {"tag": "BLACK LEG",    "emblem": "🔥", "col": Color(0.98, 0.72, 0.16)},
	"CHAR_NAMI":       {"tag": "CLIMA-TACT",   "emblem": "⚡", "col": Color(0.22, 0.76, 1.00)},
	"CHAR_SHANKS":     {"tag": "RED HAIR",     "emblem": "⚔",  "col": Color(0.86, 0.14, 0.18)},
	"CHAR_WHITEBEARD": {"tag": "QUAKE YONKO",  "emblem": "💥", "col": Color(0.96, 0.96, 1.00)},
	"CHAR_LAW":        {"tag": "SURGEON",      "emblem": "◎",  "col": Color(0.96, 0.80, 0.16)},
	"CHAR_NARUTO":     {"tag": "NINE-TAILS",   "emblem": "🌀", "col": Color(1.00, 0.56, 0.10)},
	"CHAR_SASUKE":     {"tag": "SHARINGAN",    "emblem": "⚡", "col": Color(0.56, 0.30, 0.98)},
	"CHAR_SAKURA":     {"tag": "BYAKUGOU",     "emblem": "🌸", "col": Color(0.98, 0.46, 0.70)},
	"CHAR_KAKASHI":    {"tag": "COPY NINJA",   "emblem": "⚡", "col": Color(0.24, 0.74, 0.98)},
	"CHAR_ITACHI":     {"tag": "MANGEKYO",     "emblem": "🔥", "col": Color(0.88, 0.14, 0.18)},
	"CHAR_GAARA":      {"tag": "KAZEKAGE",     "emblem": "砂", "col": Color(0.86, 0.44, 0.22)},
	"CHAR_MADARA":     {"tag": "RINNEGAN",     "emblem": "☄",  "col": Color(0.76, 0.16, 0.26)},
	"CHAR_GOKU":       {"tag": "SUPER SAIYAN", "emblem": "✦",  "col": Color(1.00, 0.52, 0.08)},
	"CHAR_VEGETA":     {"tag": "SAIYAN PRINCE","emblem": "✦",  "col": Color(0.22, 0.44, 0.98)},
	"CHAR_GOHAN":      {"tag": "AWAKENED",     "emblem": "✦",  "col": Color(0.60, 0.28, 0.96)},
	"CHAR_PICCOLO":    {"tag": "NAMEKIAN",     "emblem": "⚡", "col": Color(0.24, 0.82, 0.38)},
	"CHAR_FRIEZA":     {"tag": "EMPEROR",      "emblem": "✧",  "col": Color(0.74, 0.24, 0.96)},
	"CHAR_TRUNKS":     {"tag": "FUTURE BLADE", "emblem": "⚔",  "col": Color(0.64, 0.54, 0.98)},
	"CHAR_A18":        {"tag": "INFINITE KI",  "emblem": "⚡", "col": Color(0.22, 0.72, 1.00)},
}

static func classify_tier(attacker: Dictionary, atk: Dictionary, choreo: String) -> String:
	var side: String = str(attacker.get("side", "HERO"))
	var power: float = float(atk.get("power", 1.0))
	var sp: int = int(atk.get("sp", 0))
	var is_aoe: bool = (str(atk.get("target", "SINGLE")) == "AOE" or bool(atk.get("aoe", false)))
	var aid: String = str(atk.get("id", ""))
	var fx: String = str(atk.get("fx", "punch"))

	if side == "ENEMY":
		var arch: String = str(attacker.get("archetype", "MELEE"))
		var p2: bool = int(attacker.get("phase", 1)) >= 2
		if p2 or arch == "BOSS" or power >= 1.55:
			return TIER_BOSS
		if fx == "beam":
			return TIER_ENERGY
		if fx == "slash":
			return TIER_SWORD
		return TIER_BASIC

	# Hero signature / ultimate moves receive the strongest cinematic treatment.
	# v15 pacing: reserved for true supers (SP >= 50 / power >= 2.70 / signature list) so
	# mid-tier specials (Rasengan, Kamehameha, Chidori…) use the quicker ENERGY/SWORD/MARTIAL tiers.
	if power >= 2.70 or sp >= 50 or aid in [
		"ATK_BAJRANG", "ATK_ASHURA", "ATK_3000_WORLDS", "ATK_DIVINE_DEP", "ATK_GURA_QUAKE",
		"ATK_RASENSHUR", "ATK_INDRA_ARROW", "ATK_METEOR_DROP", "ATK_KAMUI",
		"ATK_SPIRIT_BOMB", "ATK_FINAL_FLASH", "ATK_SPEC_BEAM", "ATK_ZEUS_TEMP"
	]:
		return TIER_ULTIMATE

	# Basic zero-SP strikes stay crisp and readable without excessive camera cuts
	if sp == 0 and power <= 1.25 and not is_aoe:
		return TIER_BASIC

	if is_aoe or choreo == "sky_summon":
		return TIER_AOE
	if choreo == "beam_cannon" or fx in ["beam", "galick", "final_flash", "spirit"]:
		return TIER_ENERGY
	if choreo == "iaijutsu_dash" or fx == "slash":
		return TIER_SWORD
	if choreo in ["z_vanish_combo", "flurry_rush", "spin_vortex", "clone_assault"]:
		return TIER_MARTIAL
	return TIER_HEAVY

static func build_profile(attacker: Dictionary, atk: Dictionary, choreo: String) -> Dictionary:
	var tier := classify_tier(attacker, atk, choreo)
	var cid: String = str(attacker.get("cid", ""))
	var badge: Dictionary = HERO_BADGES.get(cid, {
		"tag": str(attacker.get("data", {}).get("franchise", "BOSS")).to_upper(),
		"emblem": "⚔",
		"col": atk.get("color", attacker.get("data", {}).get("color", Color(1.0, 0.74, 0.18)))
	})
	var accent: Color = atk.get("color", badge["col"])
	var speaker: String = str(attacker.get("data", {}).get("name", "Warrior"))
	var move_name: String = str(atk.get("name", "Attack"))

	# Deliberate, dramatic anime pacing (scaled consistently by Battle Speed 0.75x..1.5x)
	match tier:
		TIER_BASIC:
			return {
				"tier": tier,
				"speaker": speaker,
				"move_name": move_name,
				"tag": badge["tag"],
				"emblem": badge["emblem"],
				"accent": accent,
				"use_manga_panel": false,
				"use_cutin_banner": false,
				"intro_cam": "side_on",
				"action_cam": "side_on",
				"reaction_cam": "none",
				"prep_sec": 0.16,
				"anticipation_sec": 0.08,
				"impact_hold_sec": 0.30,
				"hitstop_sec": 0.05,
				"shake": 0.36,
				"speedline_density": 0,
				"panel_label": ""
			}
		TIER_ULTIMATE:
			return {
				"tier": tier,
				"speaker": speaker,
				"move_name": move_name,
				"tag": badge["tag"],
				"emblem": badge["emblem"],
				"accent": accent,
				"use_manga_panel": true,
				"use_cutin_banner": true,
				"intro_cam": "face_closeup",
				"action_cam": "low_hero" if choreo in ["sky_slam", "sky_summon"] else ("over_shoulder" if choreo == "beam_cannon" else "dash_track"),
				"reaction_cam": "enemy_reaction",
				"prep_sec": 0.42,
				"anticipation_sec": 0.24,
				"impact_hold_sec": 0.62,
				"hitstop_sec": 0.14,
				"shake": 0.92,
				"speedline_density": 44,
				"panel_label": "ULTIMATE SIGNATURE ATTACK"
			}
		TIER_BOSS:
			return {
				"tier": tier,
				"speaker": speaker,
				"move_name": move_name,
				"tag": "BOSS" if int(attacker.get("phase", 1)) < 2 else "PHASE 2 OVERDRIVE",
				"emblem": "🔥",
				"accent": accent,
				"use_manga_panel": int(attacker.get("phase", 1)) >= 2,
				"use_cutin_banner": true,
				"intro_cam": "low_hero",
				"action_cam": "wide_aoe" if choreo in ["sky_summon", "beam_cannon"] else "dash_track",
				"reaction_cam": "enemy_reaction",
				"prep_sec": 0.34,
				"anticipation_sec": 0.18,
				"impact_hold_sec": 0.50,
				"hitstop_sec": 0.11,
				"shake": 0.78,
				"speedline_density": 36,
				"panel_label": "BOSS SPECIAL ATTACK"
			}
		TIER_ENERGY:
			return {
				"tier": tier,
				"speaker": speaker,
				"move_name": move_name,
				"tag": badge["tag"],
				"emblem": badge["emblem"],
				"accent": accent,
				"use_manga_panel": true,
				"use_cutin_banner": true,
				"intro_cam": "over_shoulder",
				"action_cam": "beam_sweep",
				"reaction_cam": "enemy_reaction",
				"prep_sec": 0.32,
				"anticipation_sec": 0.20,
				"impact_hold_sec": 0.52,
				"hitstop_sec": 0.10,
				"shake": 0.72,
				"speedline_density": 34,
				"panel_label": "ENERGY BLAST"
			}
		TIER_SWORD:
			return {
				"tier": tier,
				"speaker": speaker,
				"move_name": move_name,
				"tag": badge["tag"],
				"emblem": badge["emblem"],
				"accent": accent,
				"use_manga_panel": true,
				"use_cutin_banner": true,
				"intro_cam": "face_closeup",
				"action_cam": "side_on",
				"reaction_cam": "enemy_reaction",
				"prep_sec": 0.28,
				"anticipation_sec": 0.18,
				"impact_hold_sec": 0.46,
				"hitstop_sec": 0.10,
				"shake": 0.68,
				"speedline_density": 32,
				"panel_label": "BLADE TECHNIQUE"
			}
		TIER_AOE:
			return {
				"tier": tier,
				"speaker": speaker,
				"move_name": move_name,
				"tag": badge["tag"],
				"emblem": badge["emblem"],
				"accent": accent,
				"use_manga_panel": true,
				"use_cutin_banner": true,
				"intro_cam": "low_hero",
				"action_cam": "wide_aoe",
				"reaction_cam": "enemy_reaction",
				"prep_sec": 0.32,
				"anticipation_sec": 0.18,
				"impact_hold_sec": 0.50,
				"hitstop_sec": 0.10,
				"shake": 0.74,
				"speedline_density": 34,
				"panel_label": "AREA SPECIAL"
			}
		TIER_MARTIAL:
			return {
				"tier": tier,
				"speaker": speaker,
				"move_name": move_name,
				"tag": badge["tag"],
				"emblem": badge["emblem"],
				"accent": accent,
				"use_manga_panel": false,
				"use_cutin_banner": true,
				"intro_cam": "low_hero",
				"action_cam": "dash_track",
				"reaction_cam": "enemy_reaction",
				"prep_sec": 0.26,
				"anticipation_sec": 0.14,
				"impact_hold_sec": 0.44,
				"hitstop_sec": 0.08,
				"shake": 0.62,
				"speedline_density": 28,
				"panel_label": "COMBO RUSH"
			}
		_:
			# TIER_HEAVY
			return {
				"tier": TIER_HEAVY,
				"speaker": speaker,
				"move_name": move_name,
				"tag": badge["tag"],
				"emblem": badge["emblem"],
				"accent": accent,
				"use_manga_panel": false,
				"use_cutin_banner": true,
				"intro_cam": "low_hero",
				"action_cam": "dash_track",
				"reaction_cam": "enemy_reaction",
				"prep_sec": 0.28,
				"anticipation_sec": 0.16,
				"impact_hold_sec": 0.46,
				"hitstop_sec": 0.09,
				"shake": 0.66,
				"speedline_density": 26,
				"panel_label": "HEAVY STRIKE"
			}
