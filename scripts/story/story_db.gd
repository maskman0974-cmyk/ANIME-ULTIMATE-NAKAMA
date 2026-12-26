class_name StoryDB
extends RefCounted

# ==============================================================================
# ANIME ULTIMATE NAKAMA — MAJOR STORY EXPANSION DATABASE ("THE SHATTERED NEXUS")
# 4 Interconnected Main Story Arcs (18 missions, ~104 min) + 6 Optional Side
# Quests / Secret Bosses (~32 min) = 24 Playable Missions (~136 min total).
# ==============================================================================

static func get_arcs() -> Array:
	return [
		{
			"id": "ARC_NEXUS_PROLOGUE",
			"title": "Prologue: Fractures in the Sky Citadel",
			"franchise": "Nexus / Naruto",
			"order": 1,
			"optional": false,
			"summary": "Dimensional fissures split The Nexus and spill into Konohagakure. Investigate the anomaly, stabilize the Leaf Anchor, and uncover the Rift Syndicate."
		},
		{
			"id": "ARC_OP_ENIES",
			"title": "Arc I: Siege of Judicial Island",
			"franchise": "One Piece",
			"order": 2,
			"optional": false,
			"summary": "Follow Cipher Pol's trail from Baratie to Enies Lobby. Infiltrate the Courthouse, solve the Drawbridge puzzle, escort a rescued informant, and shatter the Judicial Anchor."
		},
		{
			"id": "ARC_NAR_SUNA",
			"title": "Arc II: Sands of the Crimson Moon",
			"franchise": "Naruto",
			"order": 3,
			"optional": false,
			"summary": "Enter Sunagakure's canyon fortress, align the Kazekage Wind Seals, sabotage Akatsuki Chakra Siphons in stealth, face Itachi's phantom, and defend the Hidden Sand."
		},
		{
			"id": "ARC_DB_CELL",
			"title": "Arc III: Convergence at the Cell Games",
			"franchise": "Dragon Ball Z",
			"order": 4,
			"optional": false,
			"summary": "Rally at Capsule Forward Base on Cell Games Plateau, escort the Gravity Relay engineer, unlock the Three-World Seal, clash with Vegeta, and defeat Omega Perfect Cell."
		},
		{
			"id": "ARC_OPTIONAL",
			"title": "Side Stories, Hidden Lore & Secret Bosses",
			"franchise": "Multiverse Optional",
			"order": 5,
			"optional": true,
			"summary": "Optional exploration caches, ancient desert scrolls, 100x Gravity trials, character rivalries, and hidden post-arc secret bosses."
		},
	]

static func get_expansion_enemies() -> Dictionary:
	return {
		"EN_RIFT_MERC": {
			"id": "EN_RIFT_MERC", "name": "Rift-Syndicate Mercenary", "franchise": "Nexus", "archetype": "MELEE",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Trafalgar_Law.tscn", "color": Color(0.55, 0.25, 0.78),
			"hp": 220, "atk": 32, "def": 14, "spd": 16, "xp": 85,
			"attacks": [{"name": "Rift Slash", "power": 1.15, "fx": "slash", "color": Color(0.68, 0.24, 0.96), "aoe": false}]
		},
		"EN_UCHIHA_SCOUT": {
			"id": "EN_UCHIHA_SCOUT", "name": "Masked Uchiha Rift-Scout", "franchise": "Naruto", "archetype": "ELITE",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Itachi.tscn", "color": Color(0.86, 0.14, 0.20),
			"hp": 360, "atk": 44, "def": 20, "spd": 24, "xp": 160,
			"attacks": [
				{"name": "Crimson Kunai Barrage", "power": 1.25, "fx": "slash", "color": Color(0.92, 0.18, 0.22), "aoe": true},
				{"name": "Phantom Fireball", "power": 1.48, "fx": "beam", "color": Color(1.0, 0.36, 0.12), "aoe": false}
			]
		},
		"EN_CP9_SENTRY": {
			"id": "EN_CP9_SENTRY", "name": "Judicial Marine Sentry", "franchise": "One Piece", "archetype": "DEFENSIVE",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Shanks.tscn", "color": Color(0.16, 0.42, 0.86),
			"hp": 280, "atk": 38, "def": 24, "spd": 15, "xp": 110,
			"attacks": [{"name": "Sea-Prism Baton", "power": 1.20, "fx": "punch", "color": Color(0.24, 0.62, 0.96), "aoe": false}]
		},
		"EN_CP9_ELITE": {
			"id": "EN_CP9_ELITE", "name": "CP9 Iron-Body Enforcer", "franchise": "One Piece", "archetype": "ELITE",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Sanji.tscn", "color": Color(0.18, 0.20, 0.28),
			"hp": 440, "atk": 52, "def": 28, "spd": 26, "xp": 195,
			"attacks": [
				{"name": "Tempest Kick", "power": 1.38, "fx": "slash", "color": Color(0.32, 0.84, 1.0), "aoe": true},
				{"name": "Finger Pistol: Rift", "power": 1.55, "fx": "punch", "color": Color(0.96, 0.44, 0.18), "aoe": false}
			]
		},
		"EN_LUCCI_RIFT": {
			"id": "EN_LUCCI_RIFT", "name": "CP9 Rift-Commander Lucci-Echo", "franchise": "One Piece", "archetype": "BOSS",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Shanks.tscn", "color": Color(0.12, 0.14, 0.20),
			"hp": 720, "atk": 62, "def": 30, "spd": 28, "xp": 380,
			"attacks": [
				{"name": "Shigan Madara", "power": 1.45, "fx": "gatling", "color": Color(0.96, 0.56, 0.18), "aoe": false},
				{"name": "Rankyaku Gaicho", "power": 1.52, "fx": "slash", "color": Color(0.24, 0.82, 1.0), "aoe": true}
			],
			"phase2": {"threshold": 0.50, "name": "Awakened Leopard Rift-Form", "atk_mult": 1.32, "color": Color(0.92, 0.22, 0.34),
				"banner": "PHASE 2: LUCCI-ECHO UNLEASHES AWAKENED ROKUOGAN!"}
		},
		"EN_PUPPET_SENTINEL": {
			"id": "EN_PUPPET_SENTINEL", "name": "Rift-Puppet Sentinel", "franchise": "Naruto", "archetype": "FAST",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Gaara.tscn", "color": Color(0.66, 0.24, 0.32),
			"hp": 310, "atk": 46, "def": 18, "spd": 28, "xp": 135,
			"attacks": [{"name": "Poison Senbon Storm", "power": 1.24, "fx": "gatling", "color": Color(0.76, 0.24, 0.88), "aoe": true}]
		},
		"EN_AKATSUKI_VANGUARD": {
			"id": "EN_AKATSUKI_VANGUARD", "name": "Itachi Genjutsu Phantom", "franchise": "Naruto", "archetype": "ELITE",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Itachi.tscn", "color": Color(0.88, 0.10, 0.16),
			"hp": 540, "atk": 60, "def": 26, "spd": 30, "xp": 260,
			"attacks": [
				{"name": "Crow Genjutsu Bind", "power": 1.35, "fx": "clones", "color": Color(0.88, 0.12, 0.20), "aoe": true},
				{"name": "Amaterasu Echo", "power": 1.62, "fx": "beam", "color": Color(0.24, 0.08, 0.36), "aoe": false}
			]
		},
		"EN_DEIDARA_ECHO": {
			"id": "EN_DEIDARA_ECHO", "name": "Akatsuki Rift-Weaver & Sand-Iron Construct", "franchise": "Naruto", "archetype": "BOSS",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Madara.tscn", "color": Color(0.92, 0.34, 0.14),
			"hp": 840, "atk": 68, "def": 32, "spd": 26, "xp": 440,
			"attacks": [
				{"name": "C3 Clay Rift-Detonation", "power": 1.50, "fx": "beam", "color": Color(1.0, 0.48, 0.14), "aoe": true},
				{"name": "Iron Sand Prism", "power": 1.58, "fx": "slash", "color": Color(0.32, 0.28, 0.42), "aoe": false}
			],
			"phase2": {"threshold": 0.50, "name": "Crimson Moon Sand-Iron Overdrive", "atk_mult": 1.35, "color": Color(0.96, 0.16, 0.24),
				"banner": "PHASE 2: CRIMSON MOON EXTRACTION REACHES CRITICAL MASS!"}
		},
		"EN_BIO_SCOUT": {
			"id": "EN_BIO_SCOUT", "name": "Bio-Android Rift Scout", "franchise": "Dragon Ball Z", "archetype": "RANGED",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Frieza.tscn", "color": Color(0.26, 0.78, 0.42),
			"hp": 360, "atk": 54, "def": 22, "spd": 26, "xp": 155,
			"attacks": [{"name": "Ki Rift Volley", "power": 1.28, "fx": "beam", "color": Color(0.34, 0.96, 0.52), "aoe": true}]
		},
		"EN_CELL_JR_ELITE": {
			"id": "EN_CELL_JR_ELITE", "name": "Elite Bio-Cell Jr.", "franchise": "Dragon Ball Z", "archetype": "ELITE",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Piccolo.tscn", "color": Color(0.20, 0.58, 0.92),
			"hp": 480, "atk": 64, "def": 28, "spd": 32, "xp": 240,
			"attacks": [
				{"name": "Mini-Kamehameha", "power": 1.44, "fx": "beam", "color": Color(0.24, 0.78, 1.0), "aoe": false},
				{"name": "Meteor Swarm", "power": 1.38, "fx": "gatling", "color": Color(0.92, 0.82, 0.24), "aoe": true}
			]
		},
		"EN_VEGETA_RIVAL": {
			"id": "EN_VEGETA_RIVAL", "name": "Vegeta (Rift-Tested Rival)", "franchise": "Dragon Ball Z", "archetype": "BOSS",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Vegeta.tscn", "color": Color(0.24, 0.48, 0.96),
			"hp": 760, "atk": 72, "def": 34, "spd": 34, "xp": 410,
			"attacks": [
				{"name": "Big Bang Barrage", "power": 1.50, "fx": "beam", "color": Color(0.34, 0.72, 1.0), "aoe": true},
				{"name": "Final Flash Test", "power": 1.72, "fx": "beam", "color": Color(1.0, 0.86, 0.18), "aoe": false}
			],
			"phase2": {"threshold": 0.45, "name": "Super Saiyan Pride", "atk_mult": 1.30, "color": Color(1.0, 0.88, 0.22),
				"banner": "PHASE 2: VEGETA IGNITES FULL SUPER SAIYAN PRIDE!"}
		},
		"EN_OMEGA_CELL": {
			"id": "EN_OMEGA_CELL", "name": "Omega Perfect Cell (Rift-Absorbed)", "franchise": "Dragon Ball Z", "archetype": "BOSS",
			"model": "enemy_cell", "color": Color(0.46, 0.92, 0.34),
			"hp": 1150, "atk": 78, "def": 36, "spd": 34, "xp": 750,
			"attacks": [
				{"name": "Haki-Chakra Death Beam", "power": 1.55, "fx": "beam", "color": Color(0.76, 0.22, 0.98), "aoe": false},
				{"name": "Solar Rift Kamehameha", "power": 1.68, "fx": "beam", "color": Color(0.32, 0.96, 0.56), "aoe": true}
			],
			"phase2": {"threshold": 0.55, "name": "Omega Supernova Convergence", "atk_mult": 1.38, "color": Color(0.84, 0.24, 1.0),
				"banner": "FINAL PHASE: OMEGA CELL ABSORBS ALL THREE DIMENSIONAL ANCHORS!"}
		},
		"EN_ADMIRAL_ECHO": {
			"id": "EN_ADMIRAL_ECHO", "name": "Secret Boss: Admiral Rift-Echo", "franchise": "One Piece", "archetype": "BOSS",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Whitebeard.tscn", "color": Color(0.96, 0.76, 0.18),
			"hp": 980, "atk": 76, "def": 38, "spd": 26, "xp": 620,
			"attacks": [
				{"name": "Meteor Justice", "power": 1.62, "fx": "beam", "color": Color(1.0, 0.38, 0.14), "aoe": true},
				{"name": "Absolute Haki Tremor", "power": 1.70, "fx": "punch", "color": Color(0.96, 0.84, 0.22), "aoe": false}
			],
			"phase2": {"threshold": 0.50, "name": "Buster Call Overdrive", "atk_mult": 1.32, "color": Color(1.0, 0.26, 0.18),
				"banner": "SECRET PHASE 2: ADMIRAL RIFT-ECHO CALLS METEOR JUSTICE!"}
		},
		"EN_RIFT_DUO_MADARA": {
			"id": "EN_RIFT_DUO_MADARA", "name": "Secret Boss: Rift-Lord Madara Remnant", "franchise": "Multiverse", "archetype": "BOSS",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Madara.tscn", "color": Color(0.78, 0.16, 0.42),
			"hp": 1120, "atk": 82, "def": 40, "spd": 35, "xp": 780,
			"attacks": [
				{"name": "Tengai Shinsei Rift", "power": 1.68, "fx": "beam", "color": Color(0.92, 0.24, 0.18), "aoe": true},
				{"name": "Susanoo Rift Cleave", "power": 1.76, "fx": "slash", "color": Color(0.46, 0.28, 0.96), "aoe": false}
			],
			"phase2": {"threshold": 0.50, "name": "Eternal Mangekyo Convergence", "atk_mult": 1.35, "color": Color(0.68, 0.18, 0.98),
				"banner": "SECRET PHASE 2: RIFT-LORD MADARA SHATTERS THE SKY!"}
		},
	}

static func _line(speaker: String, expr: String, text: String, col := Color(1.0, 0.88, 0.28), portrait := "") -> Dictionary:
	return {
		"speaker": speaker,
		"expr": expr,
		"text": text,
		"color": col,
		"portrait": portrait
	}

static func get_missions() -> Array:
	var C_OP := Color(0.98, 0.36, 0.28)
	var C_NAR := Color(1.0, 0.64, 0.18)
	var C_DBZ := Color(0.28, 0.72, 1.0)
	var C_BOSS := Color(0.88, 0.26, 0.96)
	var C_NPC := Color(0.42, 0.92, 0.72)

	return [
		# ==================== PROLOGUE ARC (3 MISSIONS, 16 MIN) ====================
		{
			"id": "ST_PRO_01", "arc_id": "ARC_NEXUS_PROLOGUE", "optional": false, "est_minutes": 5,
			"title": "P1. Whispers of the Shattered Rift",
			"type": "INVESTIGATE", "prereq": "", "location": "LOC_NEXUS",
			"giver": "Kakashi (Nexus Watch)", "giver_model": "hero_kakashi", "giver_pos": Vector3(6.0, 0.0, 8.0),
			"bg": "res://art/cutscene_nexus.jpg",
			"desc": "Dimensional cracks are fracturing The Nexus. Interview 2 witnesses and inspect 3 Rift Fissures across the Sky Citadel.",
			"objectives": [
				{"id": "talk_zoro", "kind": "TALK", "label": "Ask Roronoa Zoro about the sea-side tremor", "pos": Vector3(-11.0, 0.0, 4.0), "model": "hero_zoro", "npc_name": "Roronoa Zoro",
				 "dialogue": [
					_line("Roronoa Zoro", "serious", "My blades haven't stopped humming since dawn. Something from the Grand Line just collided with this citadel.", C_OP),
					_line("Monkey D. Luffy", "surprised", "Whoa, even your swords can feel it?! Let's check those glowing cracks!", C_OP)
				 ]},
				{"id": "talk_vegeta", "kind": "TALK", "label": "Speak with Vegeta near the DBZ Gateway", "pos": Vector3(13.0, 0.0, -6.0), "model": "res://assets/characters/anu_v10_rigged/scenes/Vegeta.tscn", "npc_name": "Vegeta",
				 "dialogue": [
					_line("Vegeta", "angry", "Tch. Amateur energy siphons. Someone is bleeding ki, chakra, and whatever you pirates call Haki straight out of the gateways!", C_DBZ),
					_line("Kakashi Hatake", "serious", "Then this isn't natural decay — it's an organized heist across all three worlds.", C_NAR)
				 ]},
				{"id": "clue_1", "kind": "INSPECT", "label": "Inspect West Courtyard Rift Fissure", "pos": Vector3(-14.0, 0.0, -10.0), "color": Color(0.76, 0.24, 0.98)},
				{"id": "clue_2", "kind": "INSPECT", "label": "Inspect Central Plaza Rift Fissure", "pos": Vector3(0.0, 0.0, -12.0), "color": Color(0.76, 0.24, 0.98)},
				{"id": "clue_3", "kind": "INSPECT", "label": "Inspect East Archway Rift Fissure", "pos": Vector3(15.0, 0.0, 8.0), "color": Color(0.76, 0.24, 0.98)},
			],
			"optional_obj": {"id": "opt_pro1", "kind": "INSPECT", "label": "Bonus: Recover Encrypted Syndicate Shard", "pos": Vector3(-16.0, 0.0, 14.0), "xp_bonus": 90},
			"intro_lines": [
				_line("Kakashi Hatake", "worried", "Good timing. The Nexus Sky Citadel just shook hard enough to knock books off my shelf — and that rarely happens.", C_NAR),
				_line("Monkey D. Luffy", "determined", "If someone's breaking the gateways to our worlds, we'll find 'em and send 'em flying!", C_OP),
				_line("Kakashi Hatake", "serious", "Hold on. First, gather reports from Zoro and Vegeta, and inspect the three Rift Fissures pulsing across the plaza.", C_NAR)
			],
			"choice": {
				"prompt": "Kakashi asks which threat signature to analyze first:",
				"options": [
					{"label": "Track the Cipher Pol Haki trace", "flag": "pro_focus_op", "reply": _line("Kakashi Hatake", "determined", "Smart call. World Government tech mixed with rift energy is bad news. First, stabilize Konoha's anchor.", C_NAR)},
					{"label": "Trace the crimson Sharingan chakra", "flag": "pro_focus_nar", "reply": _line("Kakashi Hatake", "serious", "Agreed — that crimson chakra feels unmistakably like Akatsuki work. Let's head to Konoha immediately.", C_NAR)},
					{"label": "Scan the bio-android ki spike", "flag": "pro_focus_dbz", "reply": _line("Vegeta", "determined", "Hmph! At least someone here recognizes real power. Stabilize Konoha first, then we hunt the bio-android.", C_DBZ)}
				]
			},
			"outro_lines": [
				_line("Kakashi Hatake", "serious", "The fissures trace directly to three Dimensional Anchors. Konoha's anchor is already destabilizing — head to the Hidden Leaf!", C_NAR)
			],
			"xp": 180, "recruits": [], "next_mission": "ST_PRO_02"
		},
		{
			"id": "ST_PRO_02", "arc_id": "ARC_NEXUS_PROLOGUE", "optional": false, "est_minutes": 5,
			"title": "P2. The Hidden Leaf Resonance",
			"type": "PUZZLE", "prereq": "ST_PRO_01", "location": "LOC_NAR_KONOHA",
			"giver": "Sakura (Konoha Gate)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Sakura.tscn", "giver_pos": Vector3(6.0, 0.0, 12.0),
			"bg": "res://art/cutscene_konoha.jpg",
			"desc": "Explore Konoha's streets and central stairs to activate 3 Uchiha-Senju Resonance Seals in order (I → II → III).",
			"ordered_puzzle": true,
			"objectives": [
				{"id": "seal_1", "kind": "PUZZLE", "order": 1, "label": "Activate Seal I (Upper Terrace)", "pos": Vector3(-12.0, 0.77, 10.0), "color": Color(0.24, 0.86, 1.0)},
				{"id": "seal_2", "kind": "PUZZLE", "order": 2, "label": "Activate Seal II (Lower Market Square)", "pos": Vector3(12.0, 0.0, -8.0), "color": Color(0.24, 0.86, 1.0)},
				{"id": "seal_3", "kind": "PUZZLE", "order": 3, "label": "Activate Seal III (Hokage Plaza)", "pos": Vector3(-6.0, 0.0, -22.0), "color": Color(0.24, 0.86, 1.0)},
			],
			"optional_obj": {"id": "opt_pro2", "kind": "INSPECT", "label": "Bonus: Inspect Hidden ANBU Scroll", "pos": Vector3(20.0, 0.0, 6.0), "xp_bonus": 100},
			"intro_lines": [
				_line("Sakura Haruno", "worried", "Thank goodness you're here! Strange purple distortion waves are rolling down the central stairs into the village!", C_NAR),
				_line("Naruto Uzumaki", "determined", "Leave it to us, Sakura! We'll fire up all three Resonance Seals in order — believe it!", C_NAR)
			],
			"outro_lines": [
				_line("Sakura Haruno", "happy", "The distortion barrier stabilized! Wait — look down the main avenue! Masked mercenaries just warped in!", C_NAR)
			],
			"xp": 210, "recruits": [], "next_mission": "ST_PRO_03"
		},
		{
			"id": "ST_PRO_03", "arc_id": "ARC_NEXUS_PROLOGUE", "optional": false, "est_minutes": 6,
			"title": "P3. Ambush at Hokage Plaza",
			"type": "RIVAL", "prereq": "ST_PRO_02", "location": "LOC_NAR_KONOHA",
			"giver": "Naruto (Hokage Plaza)", "giver_model": "hero_naruto", "giver_pos": Vector3(0.0, 0.0, -14.0),
			"bg": "res://art/cutscene_konoha.jpg",
			"desc": "Defend Hokage Plaza against Rift-Syndicate mercenaries and drive back the Masked Uchiha Rift-Scout.",
			"objectives": [
				{"id": "def_wave1", "kind": "COMBAT", "label": "Repel Rift-Syndicate Vanguard", "pos": Vector3(-8.0, 0.0, -14.0), "enemies": ["EN_RIFT_MERC", "EN_RIFT_MERC"]},
				{"id": "rival_scout", "kind": "BOSS", "label": "Confront Masked Uchiha Rift-Scout", "pos": Vector3(8.0, 0.0, -18.0), "enemies": ["EN_UCHIHA_SCOUT", "EN_RIFT_MERC"]},
			],
			"intro_lines": [
				_line("Masked Uchiha Scout", "angry", "Impressive. You stabilized the Leaf Anchor before our siphon finished. No matter — Judicial Island already burns in our grasp.", C_BOSS, "itachi"),
				_line("Naruto Uzumaki", "angry", "You're not touching Konoha or any other world! Everybody, protect the plaza!", C_NAR)
			],
			"outro_lines": [
				_line("Masked Uchiha Scout", "serious", "Hmph... you fight well. Let's see if you survive CP9's fortress at Enies Lobby!", C_BOSS, "itachi"),
				_line("Monkey D. Luffy", "determined", "Enies Lobby?! Sanji and Nami will know how to break in — let's meet them at Baratie!", C_OP)
			],
			"xp": 280, "recruits": [], "next_mission": "ST_OP_01"
		},

		# ==================== ARC 1: ONE PIECE — ENIES LOBBY (5 MISSIONS, 30 MIN) ====================
		{
			"id": "ST_OP_01", "arc_id": "ARC_OP_ENIES", "optional": false, "est_minutes": 5,
			"title": "1.1 Cipher Pol's Trail",
			"type": "INVESTIGATE", "prereq": "ST_PRO_03", "location": "LOC_OP_BARATIE",
			"giver": "Vinsmoke Sanji (Baratie Deck)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Sanji.tscn", "giver_pos": Vector3(0.0, 4.8, 0.0),
			"bg": "res://art/cutscene_arlong.jpg",
			"desc": "Board Baratie's Main Dining Deck to brief Sanji & Nami, then inspect 2 intercepted Cipher Pol Sea-Train manifests.",
			"objectives": [
				{"id": "talk_nami_b", "kind": "TALK", "label": "Review Sea-Train charts with Nami", "pos": Vector3(-5.0, 4.8, -2.0), "model": "res://assets/characters/anu_v10_rigged/scenes/Nami.tscn", "npc_name": "Nami",
				 "dialogue": [
					_line("Nami", "serious", "The Sea-Train Puffing Tom just left for Enies Lobby carrying a glowing purple Rift Core. And they've doubled Marine patrols.", C_OP),
					_line("Vinsmoke Sanji", "determined", "Then we board the Sea-Train pier quietly, disable their alarms, and crash their party.", C_OP)
				 ]},
				{"id": "manifest_1", "kind": "INSPECT", "label": "Inspect Port-Side Manifest Crate", "pos": Vector3(5.0, 4.8, 2.0), "color": Color(1.0, 0.78, 0.20)},
				{"id": "manifest_2", "kind": "INSPECT", "label": "Inspect Boarding Pier Signal Log", "pos": Vector3(0.0, 1.35, 13.0), "color": Color(1.0, 0.78, 0.20)},
			],
			"intro_lines": [
				_line("Vinsmoke Sanji", "serious", "Good, you made it aboard! A Cipher Pol courier dropped a Rift manifest right off our pier.", C_OP),
				_line("Nami", "worried", "Check the crates and my charts — we need the exact patrol schedule before we sail to Enies Lobby.", C_OP)
			],
			"outro_lines": [
				_line("Nami", "determined", "Route locked! Fast-travel or sail to Enies Lobby — our drop point is the Sea-Train Pier!", C_OP)
			],
			"xp": 240, "recruits": [], "next_mission": "ST_OP_02"
		},
		{
			"id": "ST_OP_02", "arc_id": "ARC_OP_ENIES", "optional": false, "est_minutes": 6,
			"title": "1.2 Shadows Beneath the Courthouse",
			"type": "STEALTH", "prereq": "ST_OP_01", "location": "LOC_OP_ENIES",
			"giver": "Trafalgar Law (Sea-Train Pier)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Trafalgar_Law.tscn", "giver_pos": Vector3(6.0, 0.2, 58.0),
			"bg": "res://art/cutscene_arlong.jpg",
			"desc": "Slip past patrolling Marine Sentries in Enies Lobby's Courthouse District and disable 2 Sea-Prism Alarm Relays.",
			"stealth_patrols": [
				{"id": "pat_e1", "p1": Vector3(-16, 3.2, 12), "p2": Vector3(-16, 3.2, -6), "speed": 3.2, "vision": 8.5, "model": "res://assets/characters/anu_v10_rigged/scenes/Shanks.tscn", "enemies": ["EN_CP9_SENTRY", "EN_CP9_SENTRY"]},
				{"id": "pat_e2", "p1": Vector3(16, 3.2, -6), "p2": Vector3(16, 3.2, 12), "speed": 3.2, "vision": 8.5, "model": "res://assets/characters/anu_v10_rigged/scenes/Shanks.tscn", "enemies": ["EN_CP9_SENTRY", "EN_CP9_SENTRY"]},
			],
			"objectives": [
				{"id": "alarm_w", "kind": "STEALTH", "label": "Disable West Courtyard Sea-Prism Relay", "pos": Vector3(-24.0, 3.2, 4.0), "color": Color(0.24, 0.94, 0.68)},
				{"id": "alarm_e", "kind": "STEALTH", "label": "Disable East Courtyard Sea-Prism Relay", "pos": Vector3(24.0, 3.2, 4.0), "color": Color(0.24, 0.94, 0.68)},
				{"id": "reach_fountain", "kind": "EXPLORE", "label": "Rendezvous behind the Central Fountain", "pos": Vector3(0.0, 3.2, -4.0), "color": Color(0.28, 0.86, 1.0)},
			],
			"optional_obj": {"id": "opt_op2", "kind": "INSPECT", "label": "Bonus: Steal CP9 Cipher Keycard", "pos": Vector3(-26.0, 1.6, 32.0), "xp_bonus": 120},
			"intro_lines": [
				_line("Trafalgar Law", "serious", "Listen carefully. Marine Sentries sweep both courthouse alleys. Stay out of their red vision cones — if they spot you, you'll have to fight your way clear.", C_OP),
				_line("Monkey D. Luffy", "happy", "Sneaking, huh?! Okay, I'll try really hard not to yell!", C_OP),
				_line("Trafalgar Law", "worried", "That does not reassure me. Kill both Sea-Prism relays and meet behind the fountain.", C_OP)
			],
			"outro_lines": [
				_line("Trafalgar Law", "determined", "Alarms are dead. Now we can lower the Bridge of Hesitation and pull our informant out of custody.", C_OP)
			],
			"xp": 300, "recruits": [], "next_mission": "ST_OP_03"
		},
		{
			"id": "ST_OP_03", "arc_id": "ARC_OP_ENIES", "optional": false, "est_minutes": 6,
			"title": "1.3 Keys to the Bridge of Hesitation",
			"type": "PUZZLE", "prereq": "ST_OP_02", "location": "LOC_OP_ENIES",
			"giver": "Roronoa Zoro (Courthouse Plaza)", "giver_model": "hero_zoro", "giver_pos": Vector3(-6.0, 3.2, 12.0),
			"bg": "res://art/cutscene_arlong.jpg",
			"desc": "Climb both Courthouse wing platforms to throw the 2 Drawbridge Levers, defeat the Jailer Squad, and free the Heart Informant.",
			"objectives": [
				{"id": "lever_w", "kind": "PUZZLE", "label": "Pull West Wing Drawbridge Lever", "pos": Vector3(-26.0, 5.2, -6.0), "color": Color(1.0, 0.82, 0.22)},
				{"id": "lever_e", "kind": "PUZZLE", "label": "Pull East Wing Drawbridge Lever", "pos": Vector3(26.0, 5.2, -6.0), "color": Color(1.0, 0.82, 0.22)},
				{"id": "jail_fight", "kind": "COMBAT", "label": "Defeat the Courthouse Jailer Squad", "pos": Vector3(0.0, 3.2, -10.0), "enemies": ["EN_CP9_SENTRY", "EN_CP9_ELITE"]},
			],
			"intro_lines": [
				_line("Roronoa Zoro", "serious", "The Bridge of Hesitation is locked by twin levers on the West and East Courthouse terraces. Let's flip both and cut the informant loose.", C_OP),
				_line("Heart Informant", "worried", "Over here! They've got a CP9 Enforcer guarding the bridgehead!", C_NPC, "scout")
			],
			"outro_lines": [
				_line("Heart Informant", "happy", "You actually pulled it off! Quick — the Tower of Law holds the Judicial Rift Anchor, and I know the override code!", C_NPC, "scout")
			],
			"xp": 340, "recruits": [], "next_mission": "ST_OP_04"
		},
		{
			"id": "ST_OP_04", "arc_id": "ARC_OP_ENIES", "optional": false, "est_minutes": 6,
			"title": "1.4 Crossing the Bridge of Hesitation",
			"type": "ESCORT", "prereq": "ST_OP_03", "location": "LOC_OP_ENIES",
			"giver": "Heart Informant (Bridgehead)", "giver_model": "hero_luffy", "giver_pos": Vector3(0.0, 3.2, -13.0),
			"bg": "res://art/cutscene_arlong.jpg",
			"desc": "Escort the Heart Informant across the 34-meter Bridge of Hesitation and break through the CP9 Elite blockade.",
			"escort": {
				"name": "Heart Informant",
				"model": "res://assets/characters/anu_v10_rigged/scenes/Trafalgar_Law.tscn",
				"start": Vector3(0.0, 3.2, -14.0),
				"waypoints": [Vector3(0.0, 3.2, -28.0), Vector3(0.0, 4.4, -52.0)]
			},
			"objectives": [
				{"id": "escort_mid", "kind": "COMBAT", "label": "Break the CP9 Mid-Bridge Blockade", "pos": Vector3(0.0, 3.2, -29.0), "enemies": ["EN_CP9_ELITE", "EN_CP9_SENTRY"]},
				{"id": "escort_end", "kind": "ESCORT", "label": "Escort Informant safely to Tower of Law Steps", "pos": Vector3(0.0, 4.4, -52.0), "color": Color(0.28, 0.96, 0.62)},
			],
			"intro_lines": [
				_line("Heart Informant", "determined", "Stay close to me on the bridge! If CP9 stops me before the Tower steps, we'll lose the anchor override!", C_NPC, "scout"),
				_line("Monkey D. Luffy", "determined", "Don't worry — nobody's laying a finger on you while we're here!", C_OP)
			],
			"outro_lines": [
				_line("Heart Informant", "happy", "We made it to the Tower Plaza! Look up — the Rift-Commander himself is waiting by the spire!", C_NPC, "scout")
			],
			"xp": 380, "recruits": [], "next_mission": "ST_OP_05"
		},
		{
			"id": "ST_OP_05", "arc_id": "ARC_OP_ENIES", "optional": false, "est_minutes": 7,
			"title": "1.5 Showdown at the Tower of Law",
			"type": "BOSS", "prereq": "ST_OP_04", "location": "LOC_OP_ENIES",
			"giver": "CP9 Rift-Commander Lucci-Echo", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Shanks.tscn", "giver_pos": Vector3(0.0, 4.4, -64.0),
			"bg": "res://art/cutscene_arlong.jpg",
			"desc": "Defeat the multi-phase boss CP9 Rift-Commander Lucci-Echo at the Tower of Law Plaza and shatter the Judicial Rift Anchor.",
			"objectives": [
				{"id": "boss_lucci", "kind": "BOSS", "label": "Defeat CP9 Rift-Commander Lucci-Echo", "pos": Vector3(0.0, 4.4, -64.0), "enemies": ["EN_LUCCI_RIFT", "EN_CP9_ELITE"]},
				{"id": "shatter_op", "kind": "INSPECT", "label": "Shatter the Judicial Rift Anchor Crystal", "pos": Vector3(0.0, 4.4, -70.0), "color": Color(1.0, 0.42, 0.18)},
			],
			"intro_lines": [
				_line("CP9 Rift-Commander Lucci-Echo", "serious", "Dark Justice welcomes intruders. With the Syndicate's Rift Anchor, no pirate or shinobi leaves Judicial Island alive.", C_BOSS, "lucci"),
				_line("Monkey D. Luffy", "angry", "I don't care how strong your Rokushiki is! Give our worlds back!!", C_OP),
				_line("Roronoa Zoro", "determined", "Stay sharp, Luffy — his power spikes when he's cornered. All hands ready!", C_OP)
			],
			"outro_lines": [
				_line("CP9 Rift-Commander Lucci-Echo", "worried", "Impossible... the Judicial Anchor is shattered. Yet the crimson sandstorm in Sunagakure has already begun...", C_BOSS, "lucci"),
				_line("Trafalgar Law", "serious", "Sunagakure — the Hidden Sand. I've pulled the coordinates from their relay. Let's move before Akatsuki drains the second anchor.", C_OP)
			],
			"xp": 520, "recruits": [], "next_mission": "ST_NAR_01"
		},

		# ==================== ARC 2: NARUTO — SUNAGAKURE (5 MISSIONS, 30 MIN) ====================
		{
			"id": "ST_NAR_01", "arc_id": "ARC_NAR_SUNA", "optional": false, "est_minutes": 5,
			"title": "2.1 The Silent Canyon",
			"type": "INVESTIGATE", "prereq": "ST_OP_05", "location": "LOC_NAR_SUNA",
			"giver": "Gaara (Canyon Gate)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Gaara.tscn", "giver_pos": Vector3(6.0, 0.2, 52.0),
			"bg": "res://art/cutscene_konoha.jpg",
			"desc": "Investigate Sunagakure's Windmill Market & Kazekage Plaza: interview 2 Sand Scouts and collect 3 Crimson Akatsuki Clues.",
			"objectives": [
				{"id": "suna_talk1", "kind": "TALK", "label": "Question West Market Sand Scout", "pos": Vector3(-16.0, 0.2, 40.0), "model": "hero_kakashi", "npc_name": "Sand Market Scout",
				 "dialogue": [
					_line("Sand Market Scout", "worried", "Black cloaks with red clouds slipped past the Wind-Catcher Towers last night. The canyon winds stopped completely!", C_NPC, "scout"),
					_line("Gaara", "serious", "They sealed the Kazekage Wind Totems to mask their chakra extraction in the northern gorge.", C_NAR)
				 ]},
				{"id": "suna_talk2", "kind": "TALK", "label": "Speak with Sakura at Kazekage Plaza", "pos": Vector3(-6.0, 2.0, 4.0), "model": "res://assets/characters/anu_v10_rigged/scenes/Sakura.tscn", "npc_name": "Sakura Haruno",
				 "dialogue": [
					_line("Sakura Haruno", "serious", "I found explosive clay residue near the Kazekage Residence steps. Their Rift-Weaver is preparing a massive detonation.", C_NAR),
					_line("Naruto Uzumaki", "angry", "Not on our watch! Let's grab the last clues and unlock the Sand Gourd Shrine!", C_NAR)
				 ]},
				{"id": "suna_clue1", "kind": "INSPECT", "label": "Inspect Crimson Feather (East Market)", "pos": Vector3(16.0, 0.2, 34.0), "color": Color(0.92, 0.16, 0.22)},
				{"id": "suna_clue2", "kind": "INSPECT", "label": "Inspect Explosive Clay Fragment (Plaza)", "pos": Vector3(6.0, 2.0, -8.0), "color": Color(0.92, 0.16, 0.22)},
				{"id": "suna_clue3", "kind": "INSPECT", "label": "Inspect Gorge Barrier Seal", "pos": Vector3(0.0, 0.2, -28.0), "color": Color(0.92, 0.16, 0.22)},
			],
			"intro_lines": [
				_line("Gaara", "serious", "Welcome to Sunagakure. My village is under quiet siege — Akatsuki Rift-Weavers have locked off the northern gorge.", C_NAR),
				_line("Naruto Uzumaki", "determined", "Gaara! We just smashed their Judicial Island anchor — we've got your back here too!", C_NAR)
			],
			"outro_lines": [
				_line("Gaara", "determined", "The barrier is keyed to the four Wind-Chakra Totems at the Sand Gourd Shrine on our western terrace. Let's realign them.", C_NAR)
			],
			"xp": 320, "recruits": [], "next_mission": "ST_NAR_02"
		},
		{
			"id": "ST_NAR_02", "arc_id": "ARC_NAR_SUNA", "optional": false, "est_minutes": 6,
			"title": "2.2 Wind Seals of the Kazekage",
			"type": "PUZZLE", "prereq": "ST_NAR_01", "location": "LOC_NAR_SUNA",
			"giver": "Gaara (Shrine Approach)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Gaara.tscn", "giver_pos": Vector3(-24.0, 0.2, -6.0),
			"bg": "res://art/cutscene_konoha.jpg",
			"desc": "Climb to the Sand Gourd Shrine and align all 4 Wind-Chakra Totems in sequence while repelling Rift-Puppet Sentinels.",
			"ordered_puzzle": true,
			"objectives": [
				{"id": "totem_1", "kind": "PUZZLE", "order": 1, "label": "Align SW Wind Totem (I)", "pos": Vector3(-56.0, 1.6, 4.0), "color": Color(0.24, 0.92, 0.78)},
				{"id": "totem_2", "kind": "PUZZLE", "order": 2, "label": "Align NW Wind Totem (II)", "pos": Vector3(-56.0, 1.6, -16.0), "color": Color(0.24, 0.92, 0.78)},
				{"id": "totem_3", "kind": "PUZZLE", "order": 3, "label": "Align NE Wind Totem (III)", "pos": Vector3(-36.0, 1.6, -16.0), "color": Color(0.24, 0.92, 0.78)},
				{"id": "totem_4", "kind": "PUZZLE", "order": 4, "label": "Align SE Wind Totem (IV)", "pos": Vector3(-36.0, 1.6, 4.0), "color": Color(0.24, 0.92, 0.78)},
				{"id": "shrine_ambush", "kind": "COMBAT", "label": "Clear Rift-Puppet Ambush at Shrine", "pos": Vector3(-42.0, 1.6, -6.0), "enemies": ["EN_PUPPET_SENTINEL", "EN_PUPPET_SENTINEL"]},
			],
			"intro_lines": [
				_line("Gaara", "serious", "Channel your chakra into the four golden totems in clockwise order around the Gourd Obelisk. Beware — Akatsuki puppets guard the shrine.", C_NAR)
			],
			"outro_lines": [
				_line("Gaara", "happy", "The canyon winds return! The seal blocking Akatsuki Gorge has shattered — proceed silently into the canyon.", C_NAR)
			],
			"xp": 360, "recruits": [], "next_mission": "ST_NAR_03"
		},
		{
			"id": "ST_NAR_03", "arc_id": "ARC_NAR_SUNA", "optional": false, "est_minutes": 6,
			"title": "2.3 Infiltration of Akatsuki Gorge",
			"type": "STEALTH", "prereq": "ST_NAR_02", "location": "LOC_NAR_SUNA",
			"giver": "Kakashi (Gorge Entrance)", "giver_model": "hero_kakashi", "giver_pos": Vector3(6.0, 0.2, -29.0),
			"bg": "res://art/cutscene_konoha.jpg",
			"desc": "Slip past patrolling Rift-Puppet Sentinels inside Akatsuki Gorge and sabotage 3 Chakra Siphon Pylons.",
			"stealth_patrols": [
				{"id": "pat_s1", "p1": Vector3(-10, 0.2, -38), "p2": Vector3(10, 0.2, -38), "speed": 3.4, "vision": 8.5, "model": "res://assets/characters/anu_v10_rigged/scenes/Gaara.tscn", "enemies": ["EN_PUPPET_SENTINEL", "EN_RIFT_MERC"]},
				{"id": "pat_s2", "p1": Vector3(10, 0.2, -54), "p2": Vector3(-10, 0.2, -54), "speed": 3.6, "vision": 8.5, "model": "res://assets/characters/anu_v10_rigged/scenes/Gaara.tscn", "enemies": ["EN_PUPPET_SENTINEL", "EN_PUPPET_SENTINEL"]},
			],
			"objectives": [
				{"id": "siphon_1", "kind": "STEALTH", "label": "Sabotage West Gorge Siphon Pylon", "pos": Vector3(-18.0, 0.2, -46.0), "color": Color(0.96, 0.28, 0.24)},
				{"id": "siphon_2", "kind": "STEALTH", "label": "Sabotage East Gorge Siphon Pylon", "pos": Vector3(18.0, 0.2, -46.0), "color": Color(0.96, 0.28, 0.24)},
				{"id": "siphon_3", "kind": "STEALTH", "label": "Sabotage North Canyon Relay", "pos": Vector3(0.0, 0.2, -58.0), "color": Color(0.96, 0.28, 0.24)},
			],
			"intro_lines": [
				_line("Kakashi Hatake", "serious", "Use the canyon boulders as cover. Cut all three Chakra Siphons before the extraction ritual hits critical mass.", C_NAR),
				_line("Sasuke Uchiha", "determined", "Stay sharp. I can feel my brother's genjutsu echoing deeper in the gorge...", C_NAR)
			],
			"outro_lines": [
				_line("Sasuke Uchiha", "angry", "All three siphons are down — and there he is. Itachi!!", C_NAR)
			],
			"xp": 390, "recruits": [], "next_mission": "ST_NAR_04"
		},
		{
			"id": "ST_NAR_04", "arc_id": "ARC_NAR_SUNA", "optional": false, "est_minutes": 6,
			"title": "2.4 Crimson Eyes in the Dust",
			"type": "RIVAL", "prereq": "ST_NAR_03", "location": "LOC_NAR_SUNA",
			"giver": "Itachi Genjutsu Phantom", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Itachi.tscn", "giver_pos": Vector3(0.0, 0.2, -62.0),
			"bg": "res://art/cutscene_konoha.jpg",
			"desc": "Confront Itachi's Genjutsu Phantom in the canyon amphitheater and decide how to answer his cryptic warning.",
			"objectives": [
				{"id": "rival_itachi", "kind": "BOSS", "label": "Shatter Itachi's Genjutsu Phantom", "pos": Vector3(0.0, 0.2, -62.0), "enemies": ["EN_AKATSUKI_VANGUARD", "EN_PUPPET_SENTINEL"]},
			],
			"intro_lines": [
				_line("Itachi Uchiha", "serious", "So the dimensional wanderers reached the gorge. Show me whether your bond is strong enough to endure what waits beyond the sand.", C_BOSS),
				_line("Sasuke Uchiha", "angry", "Enough riddles! A phantom or not, I'll cut straight through your illusion!", C_NAR)
			],
			"choice": {
				"prompt": "As the illusion dissolves, Itachi's voice lingers. How do you respond?",
				"options": [
					{"label": "Trust his warning about the true mastermind", "flag": "suna_trusted_itachi", "reply": _line("Itachi Uchiha", "neutral", "Wise. The Syndicate's architect wears a green shell on a distant plateau. Do not underestimate him.", C_NAR)},
					{"label": "Swear to crush every Syndicate faction alike", "flag": "suna_defied_itachi", "reply": _line("Sasuke Uchiha", "determined", "Good. Whether illusion or ally, we end this on our own terms.", C_NAR)}
				]
			},
			"outro_lines": [
				_line("Naruto Uzumaki", "determined", "The phantom's gone — now only the Rift-Weaver at the northern spire stands between us and saving Sunagakure!", C_NAR)
			],
			"xp": 430, "recruits": [], "next_mission": "ST_NAR_05"
		},
		{
			"id": "ST_NAR_05", "arc_id": "ARC_NAR_SUNA", "optional": false, "est_minutes": 7,
			"title": "2.5 Kazekage's Stand",
			"type": "BOSS", "prereq": "ST_NAR_04", "location": "LOC_NAR_SUNA",
			"giver": "Akatsuki Rift-Weaver", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Madara.tscn", "giver_pos": Vector3(0.0, 0.5, -69.0),
			"bg": "res://art/cutscene_konoha.jpg",
			"desc": "Defeat the multi-phase Akatsuki Rift-Weaver & Sand-Iron Construct and destroy the Crimson Anchor. Earns Gaara's allegiance.",
			"objectives": [
				{"id": "boss_suna", "kind": "BOSS", "label": "Defeat Akatsuki Rift-Weaver & Construct", "pos": Vector3(0.0, 0.5, -69.0), "enemies": ["EN_DEIDARA_ECHO", "EN_PUPPET_SENTINEL"]},
				{"id": "shatter_nar", "kind": "INSPECT", "label": "Destroy the Crimson Moon Rift Anchor", "pos": Vector3(0.0, 0.5, -72.0), "color": Color(0.96, 0.18, 0.24)},
			],
			"intro_lines": [
				_line("Akatsuki Rift-Weaver", "angry", "Art is an explosion — and ripping three dimensions apart is my masterpiece!!", C_BOSS, "madara"),
				_line("Gaara", "determined", "As Kazekage, I will not let my village fall. Fight beside me — let's end this!", C_NAR)
			],
			"outro_lines": [
				_line("Gaara", "happy", "The Crimson Anchor is dust. Sunagakure owes you a debt I will repay in person — I am joining your party!", C_NAR),
				_line("Kakashi Hatake", "serious", "Only one anchor remains: the energy spike Vegeta detected on the Cell Games Plateau. Head to Capsule Forward Base!", C_NAR)
			],
			"xp": 580, "recruits": ["CHAR_GAARA"], "next_mission": "ST_DB_01"
		},

		# ==================== ARC 3: DRAGON BALL Z — CELL GAMES PLATEAU (5 MISSIONS, 28 MIN) ====================
		{
			"id": "ST_DB_01", "arc_id": "ARC_DB_CELL", "optional": false, "est_minutes": 5,
			"title": "3.1 Capsule Forward Base",
			"type": "EXPLORE", "prereq": "ST_NAR_05", "location": "LOC_DB_CELL_ARENA",
			"giver": "Son Gohan (Capsule Base)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Gohan.tscn", "giver_pos": Vector3(-5.0, 0.4, 56.0),
			"bg": "res://art/cutscene_westcity.jpg",
			"desc": "Brief with Gohan and Future Trunks at Capsule Forward Base, then survey 3 Energy-Distortion Beacons across the plateau.",
			"objectives": [
				{"id": "db_talk_trunks", "kind": "TALK", "label": "Check tactical scanner with Future Trunks", "pos": Vector3(8.0, 0.4, 56.0), "model": "res://assets/characters/anu_v10_rigged/scenes/Future_Trunks.tscn", "npc_name": "Future Trunks",
				 "dialogue": [
					_line("Future Trunks", "worried", "Cell didn't just rebuild his tournament ring — he wired it to the Nexus fissures. Every minute we wait, he absorbs more Haki and Chakra.", C_DBZ),
					_line("Son Gohan", "determined", "We've got a Gravity Relay in the western crater that can jam his barrier. Survey the beacons so we can calibrate it!", C_DBZ)
				 ]},
				{"id": "beacon_1", "kind": "INSPECT", "label": "Survey South Canyon Beacon", "pos": Vector3(0.0, 0.2, 34.0), "color": Color(0.24, 0.84, 1.0)},
				{"id": "beacon_2", "kind": "INSPECT", "label": "Survey West Crater Rim Beacon", "pos": Vector3(-24.0, 0.2, 18.0), "color": Color(0.24, 0.84, 1.0)},
				{"id": "beacon_3", "kind": "INSPECT", "label": "Survey East Ridge Approach Beacon", "pos": Vector3(24.0, 0.2, 16.0), "color": Color(0.24, 0.84, 1.0)},
			],
			"intro_lines": [
				_line("Son Gohan", "determined", "You made it! Two anchors down — now Perfect Cell is hoarding the final rift energy right in the center of the Cell Games Ring.", C_DBZ),
				_line("Son Goku", "happy", "Haha, I can feel his ki from here! Let's check in with Trunks and scan those three beacons first.", C_DBZ)
			],
			"outro_lines": [
				_line("Future Trunks", "serious", "Calibration complete! Now escort our Capsule Shield Technician safely to the Gravity Training Crater.", C_DBZ)
			],
			"xp": 380, "recruits": [], "next_mission": "ST_DB_02"
		},
		{
			"id": "ST_DB_02", "arc_id": "ARC_DB_CELL", "optional": false, "est_minutes": 6,
			"title": "3.2 Defend the Gravity Relay",
			"type": "ESCORT", "prereq": "ST_DB_01", "location": "LOC_DB_CELL_ARENA",
			"giver": "Capsule Shield Technician", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Android_18.tscn", "giver_pos": Vector3(-12.0, 0.4, 52.0),
			"bg": "res://art/cutscene_westcity.jpg",
			"desc": "Escort the Capsule Corp Technician from Forward Base to the Gravity Training Crater while fending off Bio-Android Scouts.",
			"escort": {
				"name": "Capsule Technician",
				"model": "res://assets/characters/anu_v10_rigged/scenes/Android_18.tscn",
				"start": Vector3(-14.0, 0.2, 48.0),
				"waypoints": [Vector3(-24.0, 0.2, 34.0), Vector3(-34.0, 0.4, 24.0)]
			},
			"objectives": [
				{"id": "bio_ambush", "kind": "COMBAT", "label": "Repel Bio-Android Scout Ambush", "pos": Vector3(-24.0, 0.2, 34.0), "enemies": ["EN_BIO_SCOUT", "EN_BIO_SCOUT"]},
				{"id": "crater_arrive", "kind": "ESCORT", "label": "Protect Technician to the Gravity Relay", "pos": Vector3(-34.0, 0.4, 24.0), "color": Color(0.28, 0.96, 0.62)},
			],
			"intro_lines": [
				_line("Capsule Technician", "worried", "I'm carrying the Rift Jammer core — stay right beside me until we link it to the Gravity Relay in the crater!", C_NPC, "scout"),
				_line("Piccolo", "serious", "Bio-Android scouts are closing in from the western mesas. Keep moving and cover the flank!", C_DBZ)
			],
			"outro_lines": [
				_line("Capsule Technician", "happy", "Gravity Relay online! The jammer just revealed three Ancient Rift Monoliths hidden in the northwest ruins!", C_NPC, "scout")
			],
			"xp": 420, "recruits": [], "next_mission": "ST_DB_03"
		},
		{
			"id": "ST_DB_03", "arc_id": "ARC_DB_CELL", "optional": false, "est_minutes": 6,
			"title": "3.3 The Three-World Seal",
			"type": "PUZZLE", "prereq": "ST_DB_02", "location": "LOC_DB_CELL_ARENA",
			"giver": "Piccolo (Rift Shrine Steps)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Piccolo.tscn", "giver_pos": Vector3(-34.0, 0.2, -24.0),
			"bg": "res://art/cutscene_westcity.jpg",
			"desc": "Unlock the 3 Ancient Rift Monoliths (Haki, Chakra, Ki) in the northwest ruins and defeat the Elite Bio-Cell Jr. guardians.",
			"ordered_puzzle": true,
			"objectives": [
				{"id": "mono_1", "kind": "PUZZLE", "order": 1, "label": "Attune Haki Monolith (West)", "pos": Vector3(-50.0, 1.6, -52.0), "color": Color(0.98, 0.36, 0.24)},
				{"id": "mono_2", "kind": "PUZZLE", "order": 2, "label": "Attune Chakra Monolith (Center)", "pos": Vector3(-40.0, 1.6, -54.0), "color": Color(1.0, 0.68, 0.18)},
				{"id": "mono_3", "kind": "PUZZLE", "order": 3, "label": "Attune Ki Monolith (East)", "pos": Vector3(-30.0, 1.6, -52.0), "color": Color(0.24, 0.78, 1.0)},
				{"id": "cell_jr_guard", "kind": "COMBAT", "label": "Defeat the Elite Bio-Cell Jr. Guardians", "pos": Vector3(-40.0, 1.6, -42.0), "enemies": ["EN_CELL_JR_ELITE", "EN_CELL_JR_ELITE"]},
			],
			"intro_lines": [
				_line("Piccolo", "serious", "Cell locked the tournament ring behind a triple-world barrier. Attune the Haki, Chakra, and Ki monoliths in order — and watch out for his Cell Juniors.", C_DBZ)
			],
			"outro_lines": [
				_line("Piccolo", "determined", "The barrier around the Cell Games Ring just collapsed! Before we face Cell, Vegeta is waiting for you up on the Lookout Overlook.", C_DBZ)
			],
			"xp": 460, "recruits": [], "next_mission": "ST_DB_04"
		},
		{
			"id": "ST_DB_04", "arc_id": "ARC_DB_CELL", "optional": false, "est_minutes": 5,
			"title": "3.4 Pride of the Saiyans",
			"type": "RIVAL", "prereq": "ST_DB_03", "location": "LOC_DB_CELL_ARENA",
			"giver": "Vegeta (Lookout Overlook)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Vegeta.tscn", "giver_pos": Vector3(46.0, 3.3, 16.0),
			"bg": "res://art/cutscene_westcity.jpg",
			"desc": "Climb to the Lookout Overlook Mesa and face Vegeta in an all-out rival test before the final showdown against Omega Cell.",
			"objectives": [
				{"id": "rival_vegeta", "kind": "BOSS", "label": "Prove your strength against Vegeta", "pos": Vector3(46.0, 3.3, 16.0), "enemies": ["EN_VEGETA_RIVAL"]},
			],
			"intro_lines": [
				_line("Vegeta", "angry", "Don't think you're stepping into that ring without proving you can survive a real warrior's pressure! Show me everything you've learned across all three worlds!", C_DBZ),
				_line("Son Goku", "determined", "Vegeta's serious! Let's give him a fight worthy of the Saiyan Prince!", C_DBZ)
			],
			"outro_lines": [
				_line("Vegeta", "determined", "Hmph... not bad at all. Fine — I'll fight alongside your crew. Now let's erase Perfect Cell from every dimension!", C_DBZ)
			],
			"xp": 540, "recruits": ["CHAR_VEGETA"], "next_mission": "ST_DB_05"
		},
		{
			"id": "ST_DB_05", "arc_id": "ARC_DB_CELL", "optional": false, "est_minutes": 6,
			"title": "3.5 The Shattered Nexus Finale",
			"type": "BOSS", "prereq": "ST_DB_04", "location": "LOC_DB_CELL_ARENA",
			"giver": "Omega Perfect Cell (Cell Games Ring)", "giver_model": "enemy_cell", "giver_pos": Vector3(0.0, 1.6, -44.0),
			"bg": "res://art/cutscene_westcity.jpg",
			"desc": "Step onto the white-tiled Cell Games Ring and defeat Omega Perfect Cell (Rift-Absorbed) to restore all three anime worlds.",
			"objectives": [
				{"id": "boss_omega_cell", "kind": "BOSS", "label": "Defeat Omega Perfect Cell (Rift-Absorbed)", "pos": Vector3(0.0, 1.6, -44.0), "enemies": ["EN_OMEGA_CELL", "EN_CELL_JR_ELITE"]},
			],
			"intro_lines": [
				_line("Omega Perfect Cell", "happy", "Marvelous! Pirate Haki, Shinobi Chakra, and Saiyan Ki all delivered right to my ring. Behold true multidimensional perfection!", C_BOSS, "cell"),
				_line("Monkey D. Luffy", "determined", "You're just a big green bully! Pirates, Ninja, Saiyans — let's hit him together!!", C_OP),
				_line("Naruto Uzumaki", "determined", "Our bonds cross every world! Let's finish this, everyone!", C_NAR),
				_line("Son Goku", "determined", "All right! Full power — here we go!!", C_DBZ)
			],
			"outro_lines": [
				_line("Omega Perfect Cell", "surprised", "IMPOSSIBLE!! Even with all three anchors... your combined power broke through my perfection!!", C_BOSS, "cell"),
				_line("Kakashi Hatake", "happy", "The Nexus Sky Citadel is stabilizing! All three dimensional gateways are clear and shining again.", C_NAR),
				_line("Monkey D. Luffy", "happy", "SHISHISHI!! That was the greatest adventure yet! Hey — I heard there are still secret vaults and crazy strong bosses hiding out there. Let's keep exploring!", C_OP)
			],
			"xp": 950, "recruits": [], "next_mission": ""
		},

		# ==================== OPTIONAL SIDE STORIES & SECRET BOSSES (6 MISSIONS, 32 MIN) ====================
		{
			"id": "ST_OPT_01", "arc_id": "ARC_OPTIONAL", "optional": true, "est_minutes": 5,
			"title": "Side: Secret of the Sea-Train Vault",
			"type": "EXPLORE", "prereq": "ST_OP_01", "location": "LOC_OP_ENIES",
			"giver": "Nami (East Dock Smugglers' Path)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Nami.tscn", "giver_pos": Vector3(24.0, 0.2, 58.0),
			"bg": "res://art/cutscene_arlong.jpg",
			"desc": "Explore the hidden east smugglers' walkway in Enies Lobby to recover 3 Cipher Pol Treasury Caches.",
			"objectives": [
				{"id": "opt_en1", "kind": "INSPECT", "label": "Open Dockside Smuggler Cache I", "pos": Vector3(38.0, 0.1, 56.0), "color": Color(1.0, 0.86, 0.22)},
				{"id": "opt_en2", "kind": "INSPECT", "label": "Open East Pier Cache II", "pos": Vector3(46.0, 0.1, 44.0), "color": Color(1.0, 0.86, 0.22)},
				{"id": "opt_en3", "kind": "INSPECT", "label": "Open Hidden Watchtower Cache III", "pos": Vector3(46.0, 0.1, 26.0), "color": Color(1.0, 0.86, 0.22)},
			],
			"intro_lines": [_line("Nami", "happy", "I spotted a secret wooden walkway behind the east dock! Grab all three Cipher Pol caches before the Marines notice!", C_OP)],
			"outro_lines": [_line("Nami", "happy", "Jackpot! That's enough treasure and battle data to power up the whole crew!", C_OP)],
			"xp": 320, "recruits": [], "next_mission": ""
		},
		{
			"id": "ST_OPT_02", "arc_id": "ARC_OPTIONAL", "optional": true, "est_minutes": 5,
			"title": "Side: Lost Scrolls of the First Kazekage",
			"type": "EXPLORE", "prereq": "ST_NAR_01", "location": "LOC_NAR_SUNA",
			"giver": "Sand Historian (East Terrace)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Gaara.tscn", "giver_pos": Vector3(36.0, 0.2, 42.0),
			"bg": "res://art/cutscene_konoha.jpg",
			"desc": "Climb Sunagakure's elevated sandstone ledges to recover 4 ancient Kazekage Lore Tablets.",
			"objectives": [
				{"id": "opt_su1", "kind": "INSPECT", "label": "Recover South Ledge Tablet", "pos": Vector3(54.0, 3.6, 32.0), "color": Color(0.96, 0.78, 0.26)},
				{"id": "opt_su2", "kind": "INSPECT", "label": "Recover Center Ledge Tablet", "pos": Vector3(54.0, 3.6, 18.0), "color": Color(0.96, 0.78, 0.26)},
				{"id": "opt_su3", "kind": "INSPECT", "label": "Recover North Ledge Tablet", "pos": Vector3(54.0, 3.6, 6.0), "color": Color(0.96, 0.78, 0.26)},
				{"id": "opt_su4", "kind": "INSPECT", "label": "Recover Kazekage Plaza Relic", "pos": Vector3(2.0, 2.0, -14.0), "color": Color(0.96, 0.78, 0.26)},
			],
			"intro_lines": [_line("Gaara", "serious", "Four ancient tablets of the First Kazekage were scattered along our eastern canyon terraces. Recover them to preserve Suna's history.", C_NAR)],
			"outro_lines": [_line("Gaara", "happy", "All four tablets restored. The village elders send their gratitude — and ancient training scrolls.", C_NAR)],
			"xp": 350, "recruits": [], "next_mission": ""
		},
		{
			"id": "ST_OPT_03", "arc_id": "ARC_OPTIONAL", "optional": true, "est_minutes": 5,
			"title": "Side: 100x Gravity Sparring Trial",
			"type": "COMBAT", "prereq": "ST_DB_01", "location": "LOC_DB_CELL_ARENA",
			"giver": "Son Goku (Gravity Crater)", "giver_model": "hero_goku", "giver_pos": Vector3(-30.0, 0.4, 24.0),
			"bg": "res://art/cutscene_westcity.jpg",
			"desc": "Survive two high-intensity Bio-Android combat waves inside the 100x Gravity Training Crater.",
			"objectives": [
				{"id": "grav_w1", "kind": "COMBAT", "label": "Clear 100x Gravity Wave I", "pos": Vector3(-38.0, 0.4, 16.0), "enemies": ["EN_BIO_SCOUT", "EN_CELL_JR_ELITE"]},
				{"id": "grav_w2", "kind": "COMBAT", "label": "Clear 100x Gravity Wave II", "pos": Vector3(-44.0, 0.4, 28.0), "enemies": ["EN_CELL_JR_ELITE", "EN_CELL_JR_ELITE"]},
			],
			"intro_lines": [_line("Son Goku", "happy", "Hey, this Gravity Relay makes an awesome training ring! Wanna test our limits against two waves?", C_DBZ)],
			"outro_lines": [_line("Son Goku", "happy", "Whoa, we're getting way stronger! That'll definitely help against Cell!", C_DBZ)],
			"xp": 420, "recruits": [], "next_mission": ""
		},
		{
			"id": "ST_OPT_04", "arc_id": "ARC_OPTIONAL", "optional": true, "est_minutes": 5,
			"title": "Side: Rivalry on Hokage Rock",
			"type": "RIVAL", "prereq": "ST_PRO_03", "location": "LOC_NAR_KONOHA",
			"giver": "Sasuke (Konoha Training Yard)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Sasuke.tscn", "giver_pos": Vector3(-14.0, 0.0, -10.0),
			"bg": "res://art/cutscene_konoha.jpg",
			"desc": "Accept Sasuke and Kakashi's optional shinobi rivalry challenge in Konoha.",
			"objectives": [
				{"id": "konoha_rival", "kind": "BOSS", "label": "Win the Team 7 Rivalry Spar", "pos": Vector3(-14.0, 0.0, -10.0), "enemies": ["EN_UCHIHA_SCOUT", "EN_AKATSUKI_VANGUARD"]},
			],
			"intro_lines": [
				_line("Sasuke Uchiha", "determined", "Before we cross another dimension, show me you haven't gone soft, Naruto.", C_NAR),
				_line("Naruto Uzumaki", "happy", "Bring it on, Sasuke! I've been waiting for a rematch!", C_NAR)
			],
			"outro_lines": [_line("Sasuke Uchiha", "neutral", "Hmph... you really have gotten faster. Don't fall behind in the battles ahead.", C_NAR)],
			"xp": 380, "recruits": [], "next_mission": ""
		},
		{
			"id": "ST_OPT_05", "arc_id": "ARC_OPTIONAL", "optional": true, "est_minutes": 6,
			"title": "Secret Boss: Admiral Rift-Echo",
			"type": "BOSS", "prereq": "ST_OP_05", "location": "LOC_OP_ENIES",
			"giver": "Admiral Rift-Echo (Tower Overlook)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Whitebeard.tscn", "giver_pos": Vector3(20.0, 4.4, -64.0),
			"bg": "res://art/cutscene_arlong.jpg",
			"desc": "Challenge the hidden high-level Admiral Rift-Echo anomaly lingering on the east edge of the Tower of Law Plaza.",
			"objectives": [
				{"id": "sec_admiral", "kind": "BOSS", "label": "Defeat Secret Boss: Admiral Rift-Echo", "pos": Vector3(20.0, 4.4, -64.0), "enemies": ["EN_ADMIRAL_ECHO"]},
			],
			"intro_lines": [
				_line("Admiral Rift-Echo", "serious", "A shattered anchor leaves an echo of Absolute Justice. Step forward if your crew dares face a Marine Admiral's wrath.", C_BOSS, "whitebeard"),
				_line("Roronoa Zoro", "determined", "A secret boss hiding on Judicial Island? Let's test our blades!", C_OP)
			],
			"outro_lines": [_line("Monkey D. Luffy", "happy", "WE BEAT AN ADMIRAL ECHO!! Nobody can stop this crew now!", C_OP)],
			"xp": 680, "recruits": [], "next_mission": ""
		},
		{
			"id": "ST_OPT_06", "arc_id": "ARC_OPTIONAL", "optional": true, "est_minutes": 6,
			"title": "Secret Boss: Rift-Lord Madara & Frieza Remnant",
			"type": "BOSS", "prereq": "ST_DB_05", "location": "LOC_DB_CELL_ARENA",
			"giver": "Rift-Lord Madara Remnant (Rift Shrine)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Madara.tscn", "giver_pos": Vector3(-40.0, 1.6, -48.0),
			"bg": "res://art/cutscene_nexus.jpg",
			"desc": "Post-story ultimate optional crossover showdown at the Ancient Rift Shrine against Madara & Frieza's dimensional remnants.",
			"objectives": [
				{"id": "sec_madara", "kind": "BOSS", "label": "Defeat Rift-Lord Madara & Frieza Remnant", "pos": Vector3(-40.0, 1.6, -48.0), "enemies": ["EN_RIFT_DUO_MADARA", "EN_BIO_SCOUT"]},
			],
			"intro_lines": [
				_line("Madara Uchiha", "angry", "You dismantled Cell's pitiful arena — now dance with a true legend of war!", C_BOSS),
				_line("Frieza", "happy", "Ohohoho! Allow me to lend my golden malice to this encore!", C_BOSS)
			],
			"outro_lines": [
				_line("Madara Uchiha", "serious", "Magnificent... the multiverse is in worthy hands.", C_NAR),
				_line("Son Goku", "happy", "Whew! Now THAT was the ultimate secret boss fight!", C_DBZ)
			],
			"xp": 980, "recruits": [], "next_mission": ""
		},
	]

static func get_mission_by_id(mid: String) -> Dictionary:
	for m in get_missions():
		if m["id"] == mid:
			return m
	return {}

static func get_total_estimated_minutes() -> Dictionary:
	var main_min := 0
	var opt_min := 0
	for m in get_missions():
		if bool(m.get("optional", false)):
			opt_min += int(m.get("est_minutes", 5))
		else:
			main_min += int(m.get("est_minutes", 5))
	return {"main": main_min, "optional": opt_min, "total": main_min + opt_min}
