class_name StoryDBBleach
extends RefCounted

# ==============================================================================
# ANIME ULTIMATE NAKAMA — BLEACH EXPANSION STORY DATABASE
# 4 Interconnected Story Arcs (12 Playable Missions) across 4 Konoha-Scale Maps:
#   Arc I:   Substitute Soul Reaper (Karakura Town)
#   Arc II:  Soul Society Infiltration (Seireitei)
#   Arc III: Arrancar / Hueco Mundo (Hueco Mundo & Las Noches)
#   Arc IV:  Inner World & Transcendence (Ichigo's Inner World)
# Mixes exploration, investigation, NPC conversations, stealth/infiltration,
# escort/rescue, puzzles, collection, optional trial & multi-phase boss battles.
# Only narratively earned allies become recruitable.
# ==============================================================================

const C_ICHIGO   := Color(0.96, 0.48, 0.14)
const C_URAHARA  := Color(0.20, 0.72, 0.42)
const C_KENPACHI := Color(0.98, 0.80, 0.18)
const C_GRIMMJOW := Color(0.20, 0.76, 1.00)
const C_AIZEN    := Color(0.72, 0.40, 1.00)
const C_CROSS    := Color(0.94, 0.86, 0.36)

static func _line(speaker: String, expr: String, text: String, col := C_CROSS, portrait := "") -> Dictionary:
	return {"speaker": speaker, "expr": expr, "text": text, "color": col, "portrait": portrait}

static func get_bleach_arcs() -> Array:
	return [
		{
			"id": "ARC_BL_SUBSTITUTE",
			"title": "Bleach I: Substitute Soul Reaper",
			"franchise": "Bleach",
			"order": 11,
			"optional": false,
			"summary": "Dimensional tears from the Nexus spill Hollows into Karakura Town. Meet Ichigo Kurosaki, investigate spiritual disturbances, and calibrate Kisuke Urahara's Senkaimon Gate."
		},
		{
			"id": "ARC_BL_SEIREITEI",
			"title": "Bleach II: Soul Society Infiltration",
			"franchise": "Bleach",
			"order": 12,
			"optional": false,
			"summary": "Slip past Seireitei's white walls, disable patrol wards, rescue an imprisoned messenger at Senzaikyu Tower, and clash with 11th Division Captain Kenpachi Zaraki."
		},
		{
			"id": "ARC_BL_HUECO",
			"title": "Bleach III: Arrancar & Hueco Mundo",
			"franchise": "Bleach",
			"order": 13,
			"optional": false,
			"summary": "Cross the Garganta into the moonlit white sands of Hueco Mundo, trace Aizen's Hogyoku signal across the ruins, and face Espada #6 Grimmjow Jaegerjaquez beneath Las Noches."
		},
		{
			"id": "ARC_BL_INNER_WORLD",
			"title": "Bleach IV: Inner World & Transcendence",
			"franchise": "Bleach",
			"order": 14,
			"optional": false,
			"summary": "Enter Ichigo's surreal glass-skyscraper Inner World, confront Hollow Zangetsu at the Rain Spire, and shatter Sosuke Aizen's Hogyoku convergence."
		},
	]

static func get_bleach_missions() -> Array:
	return [
		# ===================== ARC I: SUBSTITUTE SOUL REAPER =====================
		{
			"id": "ST_BL_01", "arc_id": "ARC_BL_SUBSTITUTE", "optional": false, "est_minutes": 8,
			"title": "Spirits Over Karakura Town",
			"type": "INVESTIGATION", "prereq": "", "location": "LOC_BL_KARAKURA",
			"giver": "Ichigo Kurosaki (Kurosaki Clinic)", "giver_model": "res://assets/characters/bleach_rigged/scenes/Ichigo.tscn", "giver_pos": Vector3(-12.0, 0.0, 36.0),
			"bg": "res://art/cutscene_nexus.jpg",
			"desc": "Investigate three spiritual pressure anomalies across Karakura High School, the River Bridge, and Urahara Shop, then speak with Ichigo.",
			"objectives": [
				{"id": "bl_01_talk_ichigo", "kind": "TALK", "label": "Meet Ichigo outside Kurosaki Clinic", "pos": Vector3(-12.0, 0.0, 36.0), "npc": "Ichigo Kurosaki", "model": "res://assets/characters/bleach_rigged/scenes/Ichigo.tscn",
				 "lines": [
					_line("Ichigo Kurosaki", "serious", "You're not from Karakura — and you can see spiritual pressure. The sky cracked open an hour ago and Hollows started pouring through.", C_ICHIGO, "ichigo"),
					_line("Roronoa Zoro", "determined", "That's the Nexus Rift. Lead the way — we'll help you track where those monsters are coming from.", C_CROSS, "zoro")
				]},
				{"id": "bl_01_school_clue", "kind": "INVESTIGATE", "label": "Inspect Spiritual Rift at Karakura High School", "pos": Vector3(0.0, 0.0, -34.0),
				 "lines": [_line("Ichigo Kurosaki", "worried", "Reiatsu burns across the school courtyard... this isn't a normal Hollow lure. Something from another world amplified it.", C_ICHIGO, "ichigo")]},
				{"id": "bl_01_river_clue", "kind": "INVESTIGATE", "label": "Scan Karakura River Bridge Anomaly", "pos": Vector3(46.0, 0.0, 44.0),
				 "lines": [_line("Ichigo Kurosaki", "determined", "The trail heads straight toward Urahara's shop. If anyone knows how to seal a dimensional tear, it's that hat-and-clogs guy.", C_ICHIGO, "ichigo")]}
			],
			"intro_lines": [
				_line("Ichigo Kurosaki", "determined", "My name's Ichigo Kurosaki, Substitute Soul Reaper. Stick close if you want to survive Karakura after dark.", C_ICHIGO, "ichigo")
			],
			"outro_lines": [
				_line("Ichigo Kurosaki", "happy", "Not bad! You actually kept up. Looks like we're partners until this rift is closed.", C_ICHIGO, "ichigo")
			],
			"xp": 260, "recruits": ["CHAR_ICHIGO"], "next_mission": "ST_BL_02"
		},
		{
			"id": "ST_BL_02", "arc_id": "ARC_BL_SUBSTITUTE", "optional": false, "est_minutes": 9,
			"title": "Hollow Surge on Main Avenue",
			"type": "COMBAT", "prereq": "ST_BL_01", "location": "LOC_BL_KARAKURA",
			"giver": "Kisuke Urahara (Urahara Shop)", "giver_model": "res://assets/characters/bleach_rigged/scenes/Urahara.tscn", "giver_pos": Vector3(14.0, 0.0, 0.0),
			"bg": "res://art/cutscene_nexus.jpg",
			"desc": "Clear the Hollow pack threatening Karakura Town's commercial boulevard and repel the Menos Grande vanguard.",
			"objectives": [
				{"id": "bl_02_stalkers", "kind": "COMBAT", "label": "Repel Karakura Hollow Stalkers", "pos": Vector3(0.0, 0.0, 16.0), "enemies": ["EN_HOLLOW_STALKER", "EN_HOLLOW_STALKER"]},
				{"id": "bl_02_menos", "kind": "BOSS", "label": "Banish the Menos Grande Gillian", "pos": Vector3(0.0, 0.0, -14.0), "enemies": ["EN_MENOS_GRANDE"]}
			],
			"intro_lines": [
				_line("Kisuke Urahara", "serious", "Oh my! A Gillian-class Menos stepping straight onto Karakura's crosswalks? That's terribly bad for business.", C_URAHARA, "urahara"),
				_line("Ichigo Kurosaki", "angry", "Less joking, Urahara! Zangetsu — let's cut it down before it levels the block!", C_ICHIGO, "ichigo")
			],
			"outro_lines": [
				_line("Kisuke Urahara", "happy", "Splendid swordwork! The townsfolk are safe, though that Menos was definitely pushed through from Hueco Mundo.", C_URAHARA, "urahara")
			],
			"xp": 340, "recruits": [], "next_mission": "ST_BL_03"
		},
		{
			"id": "ST_BL_03", "arc_id": "ARC_BL_SUBSTITUTE", "optional": false, "est_minutes": 8,
			"title": "Calibrating the Senkaimon Gate",
			"type": "PUZZLE", "prereq": "ST_BL_02", "location": "LOC_BL_KARAKURA",
			"giver": "Kisuke Urahara (Urahara Shop)", "giver_model": "res://assets/characters/bleach_rigged/scenes/Urahara.tscn", "giver_pos": Vector3(14.0, 0.0, 0.0),
			"bg": "res://art/cutscene_nexus.jpg",
			"desc": "Collect three Reishi Focusing Crystals around Karakura Park and align Urahara's Senkaimon Gate to reach Soul Society.",
			"objectives": [
				{"id": "bl_03_crys1", "kind": "COLLECT", "label": "Recover Reishi Crystal (River Park)", "pos": Vector3(-38.0, 0.0, 44.0)},
				{"id": "bl_03_crys2", "kind": "COLLECT", "label": "Recover Reishi Crystal (School Gate)", "pos": Vector3(-12.0, 0.0, -34.0)},
				{"id": "bl_03_puzzle", "kind": "PUZZLE", "label": "Align the Senkaimon Gate at Urahara Shop", "pos": Vector3(20.0, 0.0, 14.0),
				 "lines": [_line("Kisuke Urahara", "happy", "Reishi harmonics locked! The Senkaimon to Seireitei is open — and allow me to tag along with Benihime.", C_URAHARA, "urahara")]}
			],
			"intro_lines": [
				_line("Kisuke Urahara", "neutral", "To enter Seireitei without being shredded by the Dangai cleaner, we need three Reishi crystals tuned to my gate.", C_URAHARA, "urahara")
			],
			"outro_lines": [
				_line("Kisuke Urahara", "determined", "Step through the Senkaimon whenever you're ready. Soul Society awaits!", C_URAHARA, "urahara")
			],
			"xp": 320, "recruits": ["CHAR_URAHARA"], "next_mission": "ST_BL_04"
		},

		# ===================== ARC II: SOUL SOCIETY INFILTRATION =====================
		{
			"id": "ST_BL_04", "arc_id": "ARC_BL_SEIREITEI", "optional": false, "est_minutes": 9,
			"title": "Shadows Beyond the White Walls",
			"type": "STEALTH", "prereq": "ST_BL_03", "location": "LOC_BL_SEIREITEI",
			"giver": "Kisuke Urahara (Hakuto Gate)", "giver_model": "res://assets/characters/bleach_rigged/scenes/Urahara.tscn", "giver_pos": Vector3(-6.0, 0.0, 52.0),
			"bg": "res://art/cutscene_konoha.jpg",
			"desc": "Infiltrate Seireitei's white-walled districts by disabling three Spirit Alarm Wards without triggering a full Gotei 13 lockdown.",
			"objectives": [
				{"id": "bl_04_ward1", "kind": "STEALTH", "label": "Disable West District Spirit Ward", "pos": Vector3(-28.0, 0.0, 28.0)},
				{"id": "bl_04_ward2", "kind": "STEALTH", "label": "Disable Central Lantern Relay", "pos": Vector3(0.0, 0.0, 8.0)},
				{"id": "bl_04_guard", "kind": "COMBAT", "label": "Subdue Intercepting Gotei 13 Patrol", "pos": Vector3(-16.0, 0.0, -10.0), "enemies": ["EN_SEIREITEI_GUARD", "EN_SEIREITEI_GUARD"]}
			],
			"intro_lines": [
				_line("Kisuke Urahara", "serious", "Seireitei's barrier is on high alert because of the Nexus fractures. Neutralize the spirit wards quietly first.", C_URAHARA, "urahara"),
				_line("Ichigo Kurosaki", "determined", "Got it — stay off the main lanterns until the wards drop.", C_ICHIGO, "ichigo")
			],
			"outro_lines": [
				_line("Kisuke Urahara", "happy", "Clean infiltration! Now the path to Senzaikyu Tower is wide open.", C_URAHARA, "urahara")
			],
			"xp": 380, "recruits": [], "next_mission": "ST_BL_05"
		},
		{
			"id": "ST_BL_05", "arc_id": "ARC_BL_SEIREITEI", "optional": false, "est_minutes": 9,
			"title": "Rescue at Senzaikyu Tower",
			"type": "ESCORT", "prereq": "ST_BL_04", "location": "LOC_BL_SEIREITEI",
			"giver": "Ichigo Kurosaki (Central Plaza)", "giver_model": "res://assets/characters/bleach_rigged/scenes/Ichigo.tscn", "giver_pos": Vector3(0.0, 0.0, 20.0),
			"bg": "res://art/cutscene_konoha.jpg",
			"desc": "Reach Senzaikyu White Penitence Tower, free the captured 13th Division scout, and escort them safely to Sokyoku Hill Overlook.",
			"objectives": [
				{"id": "bl_05_tower", "kind": "EXPLORE", "label": "Reach Senzaikyu Tower Entrance", "pos": Vector3(-30.0, 0.0, -22.0)},
				{"id": "bl_05_escort", "kind": "ESCORT", "label": "Escort the Scout to Sokyoku Hill Steps", "pos": Vector3(0.0, 0.4, -24.0),
				 "lines": [_line("Ichigo Kurosaki", "serious", "The scout confirmed it — Sosuke Aizen is using the dimensional rifts to feed the Hogyoku from Hueco Mundo!", C_ICHIGO, "ichigo")]}
			],
			"intro_lines": [
				_line("Ichigo Kurosaki", "determined", "A Soul Reaper scout carrying Aizen's coordinates is locked inside Senzaikyu. Let's get them out!", C_ICHIGO, "ichigo")
			],
			"outro_lines": [
				_line("Kisuke Urahara", "worried", "Wait... feel that crushing golden reiatsu from the 11th Division Barracks? Captain Kenpachi Zaraki found us.", C_URAHARA, "urahara")
			],
			"xp": 410, "recruits": [], "next_mission": "ST_BL_06"
		},
		{
			"id": "ST_BL_06", "arc_id": "ARC_BL_SEIREITEI", "optional": false, "est_minutes": 10,
			"title": "The Demon of the 11th Division",
			"type": "BOSS", "prereq": "ST_BL_05", "location": "LOC_BL_SEIREITEI",
			"giver": "Captain Kenpachi Zaraki (11th Div Courtyard)", "giver_model": "res://assets/characters/bleach_rigged/scenes/Kenpachi.tscn", "giver_pos": Vector3(32.0, 0.0, 12.0),
			"bg": "res://art/cutscene_konoha.jpg",
			"desc": "Answer Captain Kenpachi Zaraki's challenge in the 11th Division sparring courtyard and survive his unsealed golden reiatsu!",
			"objectives": [
				{"id": "bl_06_kenpachi", "kind": "BOSS", "label": "Duel Captain Kenpachi Zaraki", "pos": Vector3(32.0, 0.0, 12.0), "enemies": ["EN_KENPACHI_BOSS"]}
			],
			"intro_lines": [
				_line("Kenpachi Zaraki", "happy", "Hahaha! Heard an orange-haired kid and a bunch of outworlders cut through Seireitei! Draw your blades!", C_KENPACHI, "kenpachi"),
				_line("Ichigo Kurosaki", "determined", "His spiritual pressure feels like a mountain... Stand your ground, everyone!", C_ICHIGO, "ichigo")
			],
			"outro_lines": [
				_line("Kenpachi Zaraki", "happy", "Now THAT was a fight! If Aizen's hiding strong Espada in Hueco Mundo, I'm coming with you to cut 'em down!", C_KENPACHI, "kenpachi")
			],
			"xp": 560, "recruits": ["CHAR_KENPACHI"], "next_mission": "ST_BL_07"
		},

		# ===================== ARC III: ARRANCAR / HUECO MUNDO =====================
		{
			"id": "ST_BL_07", "arc_id": "ARC_BL_HUECO", "optional": false, "est_minutes": 8,
			"title": "Footprints in the White Sands",
			"type": "EXPLORATION", "prereq": "ST_BL_06", "location": "LOC_BL_HUECO",
			"giver": "Ichigo Kurosaki (Desert Arrival)", "giver_model": "res://assets/characters/bleach_rigged/scenes/Ichigo.tscn", "giver_pos": Vector3(0.0, 0.0, 44.0),
			"bg": "res://art/cutscene_namek.jpg",
			"desc": "Explore the moonlit sands of Hueco Mundo, examine the shattered quartz ruins, and trace the Espada spiritual trail toward Las Noches.",
			"objectives": [
				{"id": "bl_07_west_ruin", "kind": "EXPLORE", "label": "Survey the West Quartz Forest Rim", "pos": Vector3(-34.0, 0.0, 18.0)},
				{"id": "bl_07_east_ruin", "kind": "INVESTIGATE", "label": "Analyze Espada Cero Scorch Marks", "pos": Vector3(34.0, 0.0, 14.0),
				 "lines": [_line("Kisuke Urahara", "serious", "Fresh cobalt Cero residue — unmistakably the Sixth Espada, Grimmjow Jaegerjaquez.", C_URAHARA, "urahara")]},
				{"id": "bl_07_gate", "kind": "EXPLORE", "label": "Approach the Las Noches Grand Causeway", "pos": Vector3(0.0, 0.2, -22.0)}
			],
			"intro_lines": [
				_line("Ichigo Kurosaki", "serious", "Endless white sand under a frozen crescent moon... so this is Hueco Mundo.", C_ICHIGO, "ichigo")
			],
			"outro_lines": [
				_line("Grimmjow Jaegerjaquez", "angry", "Finally crawled through the desert, Soul Reaper? Break the outer seals if you want to face me!", C_GRIMMJOW, "grimmjow")
			],
			"xp": 420, "recruits": [], "next_mission": "ST_BL_08"
		},
		{
			"id": "ST_BL_08", "arc_id": "ARC_BL_HUECO", "optional": false, "est_minutes": 9,
			"title": "Shattering the Garganta Locks",
			"type": "PUZZLE", "prereq": "ST_BL_07", "location": "LOC_BL_HUECO",
			"giver": "Kisuke Urahara (Las Noches Causeway)", "giver_model": "res://assets/characters/bleach_rigged/scenes/Urahara.tscn", "giver_pos": Vector3(-8.0, 0.2, -16.0),
			"bg": "res://art/cutscene_namek.jpg",
			"desc": "Deactivate two Arrancar Reishi Pylons guarding the Espada Plaza and clear the Hollow guardians.",
			"objectives": [
				{"id": "bl_08_pylon1", "kind": "PUZZLE", "label": "Disrupt North-West Espada Pylon", "pos": Vector3(-16.0, 0.0, -4.0)},
				{"id": "bl_08_pylon2", "kind": "PUZZLE", "label": "Disrupt North-East Espada Pylon", "pos": Vector3(16.0, 0.0, -4.0)},
				{"id": "bl_08_fight", "kind": "COMBAT", "label": "Defeat Las Noches Hollow Vanguard", "pos": Vector3(0.0, 0.14, 12.0), "enemies": ["EN_HOLLOW_STALKER", "EN_MENOS_GRANDE"]}
			],
			"intro_lines": [
				_line("Kisuke Urahara", "determined", "Las Noches' outer dome is locked by twin Espada pylons. Shut both down and we can challenge Grimmjow cleanly.", C_URAHARA, "urahara")
			],
			"outro_lines": [
				_line("Kisuke Urahara", "happy", "Both pylons shattered! The central Espada Duel Plaza is wide open.", C_URAHARA, "urahara")
			],
			"xp": 460, "recruits": [], "next_mission": "ST_BL_09"
		},
		{
			"id": "ST_BL_09", "arc_id": "ARC_BL_HUECO", "optional": false, "est_minutes": 10,
			"title": "King of the Sands: Sexta Espada",
			"type": "BOSS", "prereq": "ST_BL_08", "location": "LOC_BL_HUECO",
			"giver": "Grimmjow Jaegerjaquez (Espada Plaza)", "giver_model": "res://assets/characters/bleach_rigged/scenes/Grimmjow.tscn", "giver_pos": Vector3(0.0, 0.14, 12.0),
			"bg": "res://art/cutscene_namek.jpg",
			"desc": "Face Espada #6 Grimmjow Jaegerjaquez in a fierce multi-phase showdown beneath the dome of Las Noches!",
			"objectives": [
				{"id": "bl_09_grimmjow", "kind": "BOSS", "label": "Defeat Espada #6 Grimmjow Jaegerjaquez", "pos": Vector3(0.0, 0.14, 12.0), "enemies": ["EN_GRIMMJOW_BOSS"]}
			],
			"intro_lines": [
				_line("Grimmjow Jaegerjaquez", "angry", "Don't look down on me, Ichigo Kurosaki! I'm the king of Hueco Mundo — GRIND, PANTERA!!", C_GRIMMJOW, "grimmjow"),
				_line("Ichigo Kurosaki", "determined", "I'm not losing here, Grimmjow! Bankai — Tensa Zangetsu!", C_ICHIGO, "ichigo")
			],
			"outro_lines": [
				_line("Grimmjow Jaegerjaquez", "serious", "Tch... you actually matched Pantera. Fine — if Aizen's tearing up my hunting grounds with his Nexus scheme, I'll carve him up alongside you.", C_GRIMMJOW, "grimmjow")
			],
			"xp": 620, "recruits": ["CHAR_GRIMMJOW"], "next_mission": "ST_BL_10"
		},

		# ===================== ARC IV: INNER WORLD & TRANSCENDENCE =====================
		{
			"id": "ST_BL_10", "arc_id": "ARC_BL_INNER_WORLD", "optional": false, "est_minutes": 8,
			"title": "Skyscrapers Beneath the Rain",
			"type": "INVESTIGATION", "prereq": "ST_BL_09", "location": "LOC_BL_INNER_WORLD",
			"giver": "Ichigo Kurosaki (Mirror Skywalk)", "giver_model": "res://assets/characters/bleach_rigged/scenes/Ichigo.tscn", "giver_pos": Vector3(0.0, 0.0, 42.0),
			"bg": "res://art/cutscene_nexus.jpg",
			"desc": "Explore Ichigo's surreal glass-skyscraper Inner World, inspect the Shattered Clocktower and Crimson Obelisk, and attune with Zangetsu's Rain Spire.",
			"objectives": [
				{"id": "bl_10_clock", "kind": "INVESTIGATE", "label": "Inspect the Shattered Clocktower", "pos": Vector3(-30.0, 0.0, -10.0),
				 "lines": [_line("Ichigo Kurosaki", "worried", "My inner world never flooded with rifts like this before... Aizen's Kyoka Suigetsu is trying to fracture my Bankai from inside.", C_ICHIGO, "ichigo")]},
				{"id": "bl_10_obelisk", "kind": "INVESTIGATE", "label": "Examine the Crimson Hollow Obelisk", "pos": Vector3(30.0, 0.0, -10.0)},
				{"id": "bl_10_spire", "kind": "EXPLORE", "label": "Reach Zangetsu's Rain Spire", "pos": Vector3(0.0, 0.0, -34.0)}
			],
			"intro_lines": [
				_line("Ichigo Kurosaki", "serious", "Welcome to my Inner World. If we want to break Aizen's hypnosis, I have to master the power sleeping inside Zangetsu.", C_ICHIGO, "ichigo")
			],
			"outro_lines": [
				_line("Ichigo Kurosaki", "determined", "There he is... Hollow Zangetsu is waiting at the Mirror Plaza!", C_ICHIGO, "ichigo")
			],
			"xp": 480, "recruits": [], "next_mission": "ST_BL_11"
		},
		{
			"id": "ST_BL_11", "arc_id": "ARC_BL_INNER_WORLD", "optional": false, "est_minutes": 10,
			"title": "The King and His Horse",
			"type": "BOSS", "prereq": "ST_BL_10", "location": "LOC_BL_INNER_WORLD",
			"giver": "Hollow Zangetsu (Mirror Plaza)", "giver_model": "res://assets/characters/bleach_rigged/scenes/Ichigo.tscn", "giver_pos": Vector3(0.0, 0.0, 12.0),
			"bg": "res://art/cutscene_nexus.jpg",
			"desc": "Confront Hollow Zangetsu inside Ichigo's Inner World to harmonize Soul Reaper and Hollow instinct.",
			"objectives": [
				{"id": "bl_11_hollow", "kind": "BOSS", "label": "Overcome Hollow Zangetsu", "pos": Vector3(0.0, 0.0, 12.0), "enemies": ["EN_INNER_HOLLOW"]}
			],
			"intro_lines": [
				_line("Hollow Zangetsu", "angry", "If you hesitate for a single heartbeat, I'll take the crown and shatter this entire sky!", C_ICHIGO, "ichigo"),
				_line("Ichigo Kurosaki", "determined", "You're not an enemy to bury — you're part of my blade! Lend me your strength!", C_ICHIGO, "ichigo")
			],
			"outro_lines": [
				_line("Ichigo Kurosaki", "happy", "The rain stopped... Zangetsu is finally whole. Now let's finish Sosuke Aizen!", C_ICHIGO, "ichigo")
			],
			"xp": 660, "recruits": [], "next_mission": "ST_BL_12"
		},
		{
			"id": "ST_BL_12", "arc_id": "ARC_BL_INNER_WORLD", "optional": false, "est_minutes": 11,
			"title": "Shatter the Illusion: Sosuke Aizen",
			"type": "BOSS", "prereq": "ST_BL_11", "location": "LOC_BL_INNER_WORLD",
			"giver": "Sosuke Aizen (Rain Spire Summit)", "giver_model": "res://assets/characters/bleach_rigged/scenes/Aizen.tscn", "giver_pos": Vector3(0.0, 0.0, -30.0),
			"bg": "res://art/cutscene_nexus.jpg",
			"desc": "Face Sosuke Aizen in the Bleach Crossover Finale and break the Hogyoku's grip on the Shattered Nexus!",
			"objectives": [
				{"id": "bl_12_aizen", "kind": "BOSS", "label": "Defeat Sosuke Aizen (Hogyoku Convergence)", "pos": Vector3(0.0, 0.0, -30.0), "enemies": ["EN_AIZEN_BOSS"]}
			],
			"intro_lines": [
				_line("Sosuke Aizen", "neutral", "Since when were you under the impression that the Nexus dimensions fractured by accident?", C_AIZEN, "aizen"),
				_line("Ichigo Kurosaki", "angry", "Your illusions end right here, Aizen!!", C_ICHIGO, "ichigo"),
				_line("Kisuke Urahara", "determined", "Kido seal primed — strike him with everything you have, Ichigo!", C_URAHARA, "urahara")
			],
			"outro_lines": [
				_line("Sosuke Aizen", "serious", "Fascinating... a crossover bond even the Hogyoku could not predict. Very well — I shall observe your journey from within your ranks.", C_AIZEN, "aizen"),
				_line("Ichigo Kurosaki", "happy", "Karakura, Seireitei, Hueco Mundo — all of them are safe. Thanks for fighting beside me, Nakama!", C_ICHIGO, "ichigo")
			],
			"xp": 920, "recruits": ["CHAR_AIZEN"], "next_mission": ""
		},
	]
