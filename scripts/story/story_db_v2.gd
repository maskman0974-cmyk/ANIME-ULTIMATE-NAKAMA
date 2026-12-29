class_name StoryDBV2
extends RefCounted

# ==============================================================================
# ANIME ULTIMATE NAKAMA — V2.0 STORY CONTENT EXPANSION ("THE FRACTURED SUMMIT")
# 3 New Interconnected Main Story Arcs (16 mandatory missions, ~96 min) +
# 6 Optional Training / Evolution / Secret-Boss Challenges (~34 min) =
# 22 ADDITIONAL Playable Missions (~130 additional minutes on top of V16!).
# ==============================================================================

static func get_v2_arcs() -> Array:
	return [
		{
			"id": "ARC_V2_MARINEFORD",
			"title": "Arc IV: Paramount War of the Fractured Sea",
			"franchise": "One Piece",
			"order": 6,
			"optional": false,
			"summary": "A magma-and-ice Rift erupts across Marineford HQ. Breach Oris Plaza, rescue a captured commander from the Execution Scaffold, and confront the Magma Admiral Rift-Avatar."
		},
		{
			"id": "ARC_V2_VALLEY",
			"title": "Arc V: Echoes of the First Shinobi",
			"franchise": "Naruto",
			"order": 7,
			"optional": false,
			"summary": "Travel to the Valley of the End. Attune the Senju and Uchiha cliff monuments, dismantle Root-Rift seals in stealth, and battle Six-Paths Rift-Madara beneath the twin waterfalls."
		},
		{
			"id": "ARC_V2_WANO",
			"title": "Arc VI: Dawn Over Wano & The Dragon's Summit",
			"franchise": "One Piece / Crossover Climax",
			"order": 8,
			"optional": false,
			"summary": "Rally your evolved party in Wano Country's Flower Capital, march across Vermilion Dragon Bridge, and defeat the Emperor Dragon Kaido-Rift Sovereign at the Onigashima Skull-Gate."
		},
		{
			"id": "ARC_V2_TRAINING",
			"title": "Nexus Mastery Dojo & Evolved Apex Trials",
			"franchise": "Progression & Optional",
			"order": 9,
			"optional": true,
			"summary": "Dedicated Nexus training challenges for rapid party development plus optional high-level boss trials built for permanently evolved characters."
		},
	]

static func get_v2_enemies() -> Dictionary:
	return {
		"EN_MARINE_VICE": {
			"id": "EN_MARINE_VICE", "name": "Marine Vice-Admiral Enforcer", "franchise": "One Piece", "archetype": "ELITE",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Shanks.tscn", "color": Color(0.18, 0.42, 0.88),
			"hp": 520, "atk": 62, "def": 32, "spd": 24, "xp": 260,
			"attacks": [
				{"name": "Six-Powers Crescent", "power": 1.38, "fx": "slash", "color": Color(0.28, 0.78, 1.0), "aoe": true},
				{"name": "Iron Justice Fist", "power": 1.52, "fx": "punch", "color": Color(0.96, 0.78, 0.22), "aoe": false}
			]
		},
		"EN_AKAINU_ECHO": {
			"id": "EN_AKAINU_ECHO", "name": "Magma Admiral Rift-Avatar", "franchise": "One Piece", "archetype": "BOSS",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Whitebeard.tscn", "color": Color(0.96, 0.26, 0.12),
			"hp": 1050, "atk": 76, "def": 38, "spd": 26, "xp": 640,
			"attacks": [
				{"name": "Great Eruption", "power": 1.58, "fx": "beam", "color": Color(1.0, 0.34, 0.10), "aoe": true},
				{"name": "Hell Hound Rift", "power": 1.68, "fx": "punch", "color": Color(0.96, 0.18, 0.12), "aoe": false}
			],
			"phase2": {"threshold": 0.50, "name": "Absolute Magma Overdrive", "atk_mult": 1.34, "color": Color(1.0, 0.22, 0.08),
				"banner": "PHASE 2: MAGMA ADMIRAL IGNITES THE FROZEN BAY!"}
		},
		"EN_ROOT_ANBU": {
			"id": "EN_ROOT_ANBU", "name": "Root-Rift ANBU Assassin", "franchise": "Naruto", "archetype": "FAST",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Itachi.tscn", "color": Color(0.32, 0.34, 0.44),
			"hp": 460, "atk": 60, "def": 24, "spd": 34, "xp": 235,
			"attacks": [{"name": "Shadow Seal Barrage", "power": 1.35, "fx": "clones", "color": Color(0.58, 0.28, 0.92), "aoe": true}]
		},
		"EN_SIXPATHS_MADARA": {
			"id": "EN_SIXPATHS_MADARA", "name": "Six-Paths Rift-Madara", "franchise": "Naruto", "archetype": "BOSS",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Madara.tscn", "color": Color(0.76, 0.22, 0.96),
			"hp": 1180, "atk": 82, "def": 40, "spd": 34, "xp": 740,
			"attacks": [
				{"name": "Limbo Border Jail", "power": 1.56, "fx": "slash", "color": Color(0.68, 0.24, 0.98), "aoe": true},
				{"name": "Light Fang Rift", "power": 1.72, "fx": "beam", "color": Color(0.96, 0.32, 0.98), "aoe": false}
			],
			"phase2": {"threshold": 0.50, "name": "Infinite Tsukuyomi Pulse", "atk_mult": 1.35, "color": Color(0.92, 0.16, 0.42),
				"banner": "PHASE 2: SIX-PATHS MADARA AWAKENS THE CRIMSON MOON!"}
		},
		"EN_BEAST_CAPTAIN": {
			"id": "EN_BEAST_CAPTAIN", "name": "Beast-Rift Samurai Captain", "franchise": "One Piece", "archetype": "ELITE",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Sasuke.tscn", "color": Color(0.84, 0.24, 0.58),
			"hp": 580, "atk": 68, "def": 32, "spd": 28, "xp": 310,
			"attacks": [{"name": "Onigashima Flame Slash", "power": 1.48, "fx": "slash", "color": Color(0.98, 0.44, 0.18), "aoe": true}]
		},
		"EN_KAIDO_RIFT": {
			"id": "EN_KAIDO_RIFT", "name": "Emperor Dragon Kaido-Rift Sovereign", "franchise": "Multiverse", "archetype": "BOSS",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Whitebeard.tscn", "color": Color(0.54, 0.18, 0.92),
			"hp": 1420, "atk": 88, "def": 44, "spd": 32, "xp": 980,
			"attacks": [
				{"name": "Thunder Bagua Rift", "power": 1.66, "fx": "punch", "color": Color(0.76, 0.28, 1.0), "aoe": false},
				{"name": "Bolo Breath Convergence", "power": 1.74, "fx": "beam", "color": Color(1.0, 0.42, 0.14), "aoe": true}
			],
			"phase2": {"threshold": 0.50, "name": "Flame Dragon Torch — Apex Form", "atk_mult": 1.38, "color": Color(1.0, 0.26, 0.18),
				"banner": "FINAL PHASE: KAIDO-RIFT IGNITES FLAME DRAGON TORCH OVER WANO!"}
		},
		"EN_APEX_ECHO": {
			"id": "EN_APEX_ECHO", "name": "Apex Multiverse Guardian", "franchise": "Multiverse", "archetype": "BOSS",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Frieza.tscn", "color": Color(1.0, 0.82, 0.18),
			"hp": 1350, "atk": 86, "def": 42, "spd": 36, "xp": 920,
			"attacks": [
				{"name": "Golden Supernova", "power": 1.72, "fx": "beam", "color": Color(1.0, 0.82, 0.18), "aoe": true},
				{"name": "Dimensional Sever", "power": 1.76, "fx": "slash", "color": Color(0.32, 0.86, 1.0), "aoe": false}
			],
			"phase2": {"threshold": 0.50, "name": "Apex Limit Break", "atk_mult": 1.36, "color": Color(0.96, 0.84, 0.24),
				"banner": "APEX PHASE 2: LIMIT BREAK ACROSS ALL THREE WORLDS!"}
		},
	}

static func _line(speaker: String, expr: String, text: String, col := Color(1.0, 0.88, 0.28), portrait := "") -> Dictionary:
	return {"speaker": speaker, "expr": expr, "text": text, "color": col, "portrait": portrait}

static func get_v2_missions() -> Array:
	var C_OP := Color(0.98, 0.36, 0.28)
	var C_NAR := Color(1.0, 0.64, 0.18)
	var C_DBZ := Color(0.28, 0.72, 1.0)
	var C_BOSS := Color(0.88, 0.26, 0.96)
	var C_NPC := Color(0.42, 0.92, 0.72)

	return [
		# ==================== ARC IV: MARINEFORD HQ (5 MISSIONS, 30 MIN) ====================
		{
			"id": "ST2_MF_01", "arc_id": "ARC_V2_MARINEFORD", "optional": false, "est_minutes": 5, "rec_lv": 10,
			"title": "4.1 Moby Dick War Council", "type": "INVESTIGATE", "prereq": "ST_DB_05", "location": "LOC_OP_MARINEFORD",
			"giver": "Edward Newgate (Frozen Bay)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Whitebeard.tscn", "giver_pos": Vector3(-18.0, 0.2, 56.0),
			"bg": "res://assets/cg/cg_marineford_clash.png",
			"desc": "Meet Whitebeard and Shanks on Marineford's Frozen Bay and inspect 3 Marine Siege Cannons blocking Oris Plaza.",
			"objectives": [
				{"id": "mf_talk_shanks", "kind": "TALK", "label": "Confer with Shanks on the East Ice Sheet", "pos": Vector3(18.0, 0.2, 54.0), "model": "res://assets/characters/anu_v10_rigged/scenes/Shanks.tscn", "npc_name": "Shanks",
				 "dialogue": [
					_line("Shanks", "serious", "A second wave of dimensional fractures just hit Marineford. Even the frozen bay is cracking under magma rifts.", C_OP),
					_line("Monkey D. Luffy", "determined", "Shanks! We're not letting anyone freeze or burn this sea — let's push into Oris Plaza!", C_OP)
				 ]},
				{"id": "mf_can1", "kind": "INSPECT", "label": "Inspect West Siege Cannon", "pos": Vector3(-24.0, 1.6, 26.0), "color": Color(1.0, 0.44, 0.18)},
				{"id": "mf_can2", "kind": "INSPECT", "label": "Inspect Center Siege Cannon", "pos": Vector3(0.0, 1.6, 24.0), "color": Color(1.0, 0.44, 0.18)},
				{"id": "mf_can3", "kind": "INSPECT", "label": "Inspect East Siege Cannon", "pos": Vector3(24.0, 1.6, 26.0), "color": Color(1.0, 0.44, 0.18)},
			],
			"intro_lines": [
				_line("Edward Newgate", "serious", "Gurarara! You defeated Cell, yet a crimson rift opened right above Marineford's Execution Scaffold!", C_OP),
				_line("Vinsmoke Sanji", "worried", "Look at the ice bay — Marine Vice-Admirals have already locked down Oris Plaza!", C_OP)
			],
			"outro_lines": [_line("Edward Newgate", "determined", "Good scouting! Now disable the three Sea-Prism Siege Locks on the plaza walls.", C_OP)],
			"xp": 480, "recruits": [], "next_mission": "ST2_MF_02"
		},
		{
			"id": "ST2_MF_02", "arc_id": "ARC_V2_MARINEFORD", "optional": false, "est_minutes": 6, "rec_lv": 11,
			"title": "4.2 Breach the Ice Wall", "type": "PUZZLE", "prereq": "ST2_MF_01", "location": "LOC_OP_MARINEFORD",
			"giver": "Roronoa Zoro (Oris Plaza)", "giver_model": "hero_zoro", "giver_pos": Vector3(-12.0, 1.6, 20.0),
			"bg": "res://assets/cg/cg_marineford_clash.png",
			"desc": "Shut down 3 Sea-Prism Siege Locks across Oris Plaza and defeat the Marine Vice-Admiral Enforcers guarding the center.",
			"objectives": [
				{"id": "mf_lock1", "kind": "PUZZLE", "label": "Disable West Bastion Siege Lock", "pos": Vector3(-42.0, 1.6, 12.0), "color": Color(0.24, 0.86, 1.0)},
				{"id": "mf_lock2", "kind": "PUZZLE", "label": "Disable East Bastion Siege Lock", "pos": Vector3(42.0, 1.6, 12.0), "color": Color(0.24, 0.86, 1.0)},
				{"id": "mf_lock3", "kind": "PUZZLE", "label": "Disable Central Plaza Lock", "pos": Vector3(0.0, 1.6, 4.0), "color": Color(0.24, 0.86, 1.0)},
				{"id": "mf_vice", "kind": "COMBAT", "label": "Defeat Marine Vice-Admiral Enforcers", "pos": Vector3(0.0, 1.6, 12.0), "enemies": ["EN_MARINE_VICE", "EN_CP9_ELITE"]},
			],
			"intro_lines": [_line("Roronoa Zoro", "determined", "Three Sea-Prism locks are pinning our fleet in the bay. Cut the locks and break their Vice-Admiral line!", C_OP)],
			"outro_lines": [_line("Roronoa Zoro", "happy", "The siege walls are wide open! Keep low — magma sentries are patrolling the Execution Scaffold.", C_OP)],
			"xp": 540, "recruits": [], "next_mission": "ST2_MF_03"
		},
		{
			"id": "ST2_MF_03", "arc_id": "ARC_V2_MARINEFORD", "optional": false, "est_minutes": 6, "rec_lv": 12,
			"title": "4.3 Shadow Over the Scaffold", "type": "STEALTH", "prereq": "ST2_MF_02", "location": "LOC_OP_MARINEFORD",
			"giver": "Trafalgar Law (Siege Barricade)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Trafalgar_Law.tscn", "giver_pos": Vector3(-24.0, 1.6, 4.0),
			"bg": "res://assets/cg/cg_marineford_clash.png",
			"desc": "Slip past patrolling Marine Sentries around the Execution Scaffold and cut 2 Buster Call Relays.",
			"stealth_patrols": [
				{"id": "pat_mf1", "p1": Vector3(-24, 1.6, -4), "p2": Vector3(-24, 1.6, -28), "speed": 3.5, "vision": 8.5, "model": "res://assets/characters/anu_v10_rigged/scenes/Shanks.tscn", "enemies": ["EN_MARINE_VICE", "EN_CP9_SENTRY"]},
				{"id": "pat_mf2", "p1": Vector3(24, 1.6, -28), "p2": Vector3(24, 1.6, -4), "speed": 3.5, "vision": 8.5, "model": "res://assets/characters/anu_v10_rigged/scenes/Shanks.tscn", "enemies": ["EN_MARINE_VICE", "EN_CP9_SENTRY"]},
			],
			"objectives": [
				{"id": "mf_rel1", "kind": "STEALTH", "label": "Cut West Buster Call Relay", "pos": Vector3(-34.0, 1.6, -16.0), "color": Color(0.24, 0.94, 0.68)},
				{"id": "mf_rel2", "kind": "STEALTH", "label": "Cut East Buster Call Relay", "pos": Vector3(34.0, 1.6, -16.0), "color": Color(0.24, 0.94, 0.68)},
				{"id": "mf_scaf", "kind": "EXPLORE", "label": "Climb onto the Execution Scaffold", "pos": Vector3(0.0, 4.4, -16.0), "color": Color(1.0, 0.84, 0.22)},
			],
			"intro_lines": [_line("Trafalgar Law", "serious", "Cut both Buster Call relays before climbing the Execution Scaffold. Stay clear of the red patrol cones.", C_OP)],
			"outro_lines": [_line("Monkey D. Luffy", "determined", "We reached the top of the scaffold! Let's get our captured ally safely back to the Moby Dick!", C_OP)],
			"xp": 580, "recruits": [], "next_mission": "ST2_MF_04"
		},
		{
			"id": "ST2_MF_04", "arc_id": "ARC_V2_MARINEFORD", "optional": false, "est_minutes": 6, "rec_lv": 13,
			"title": "4.4 Rescue at Execution Plaza", "type": "ESCORT", "prereq": "ST2_MF_03", "location": "LOC_OP_MARINEFORD",
			"giver": "Division Commander Scout", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Sanji.tscn", "giver_pos": Vector3(0.0, 4.4, -14.0),
			"bg": "res://assets/cg/cg_marineford_clash.png",
			"desc": "Escort the rescued Division Commander from the Execution Scaffold back to the Frozen Bay landing while breaking Marine ambushes.",
			"escort": {
				"name": "Division Commander", "model": "res://assets/characters/anu_v10_rigged/scenes/Sanji.tscn",
				"start": Vector3(0.0, 4.4, -12.0), "waypoints": [Vector3(0.0, 1.6, 16.0), Vector3(0.0, 0.2, 46.0)]
			},
			"objectives": [
				{"id": "mf_esc_fight", "kind": "COMBAT", "label": "Break the Oris Plaza Marine Intercept", "pos": Vector3(0.0, 1.6, 16.0), "enemies": ["EN_MARINE_VICE", "EN_MARINE_VICE"]},
				{"id": "mf_esc_end", "kind": "ESCORT", "label": "Reach the Frozen Bay Extraction Point", "pos": Vector3(0.0, 0.2, 46.0), "color": Color(0.28, 0.96, 0.62)},
			],
			"intro_lines": [_line("Division Commander", "worried", "Stay beside me across Oris Plaza — if the Marines corner us, we won't reach the ship!", C_NPC, "scout")],
			"outro_lines": [_line("Division Commander", "happy", "Safe at the bay! Now only the Magma Admiral Rift-Avatar at the Marine HQ Pagoda remains!", C_NPC, "scout")],
			"xp": 620, "recruits": [], "next_mission": "ST2_MF_05"
		},
		{
			"id": "ST2_MF_05", "arc_id": "ARC_V2_MARINEFORD", "optional": false, "est_minutes": 7, "rec_lv": 14,
			"title": "4.5 Clash of Admirals & Emperors", "type": "BOSS", "prereq": "ST2_MF_04", "location": "LOC_OP_MARINEFORD",
			"giver": "Magma Admiral Rift-Avatar", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Whitebeard.tscn", "giver_pos": Vector3(0.0, 3.2, -56.0),
			"bg": "res://assets/cg/cg_marineford_clash.png",
			"desc": "Defeat the 2-phase Magma Admiral Rift-Avatar before Marineford's Grand Pagoda. Earns Edward Newgate's allegiance.",
			"objectives": [
				{"id": "mf_boss", "kind": "BOSS", "label": "Defeat Magma Admiral Rift-Avatar", "pos": Vector3(0.0, 3.2, -56.0), "enemies": ["EN_AKAINU_ECHO", "EN_MARINE_VICE"]},
			],
			"intro_lines": [
				_line("Magma Admiral Rift-Avatar", "angry", "Absolute Justice will melt every fractured dimension into ash! Step forward, pirates!", C_BOSS, "lucci"),
				_line("Edward Newgate", "determined", "Gurarara! Show this magma puppet what true nakama look like!", C_OP)
			],
			"outro_lines": [
				_line("Edward Newgate", "happy", "The skies over Marineford are clear! I'm lending my bisento to your party — next, a massive chakra storm calls from the Valley of the End!", C_OP)
			],
			"xp": 780, "recruits": ["CHAR_WHITEBEARD"], "next_mission": "ST2_VL_01"
		},

		# ==================== ARC V: VALLEY OF THE END (5 MISSIONS, 30 MIN) ====================
		{
			"id": "ST2_VL_01", "arc_id": "ARC_V2_VALLEY", "optional": false, "est_minutes": 5, "rec_lv": 15,
			"title": "5.1 Twin Statues of Destiny", "type": "EXPLORE", "prereq": "ST2_MF_05", "location": "LOC_NAR_VALLEY",
			"giver": "Naruto Uzumaki (River Dock)", "giver_model": "hero_naruto", "giver_pos": Vector3(-6.0, 0.2, 54.0),
			"bg": "res://assets/cg/cg_valley_destiny.png",
			"desc": "Cross into the Valley of the End, speak with Sasuke on the central river island, and survey 3 Chakra Echo Stones.",
			"objectives": [
				{"id": "vl_talk_sasuke", "kind": "TALK", "label": "Meet Sasuke on the Central River Island", "pos": Vector3(0.0, 0.4, 12.0), "model": "res://assets/characters/anu_v10_rigged/scenes/Sasuke.tscn", "npc_name": "Sasuke Uchiha",
				 "dialogue": [
					_line("Sasuke Uchiha", "serious", "Hashirama and Madara's statues are resonating with Rift energy. Someone is recreating their final clash to tear open the ninja world.", C_NAR),
					_line("Naruto Uzumaki", "sad", "We fought right here once, Sasuke... This time we're standing side by side to protect it.", C_NAR)
				 ]},
				{"id": "vl_echo1", "kind": "INSPECT", "label": "Inspect South River Echo Stone", "pos": Vector3(-10.0, 0.4, 18.0), "color": Color(0.32, 0.84, 1.0)},
				{"id": "vl_echo2", "kind": "INSPECT", "label": "Inspect Mid-Gorge Echo Stone", "pos": Vector3(0.0, 0.4, -18.0), "color": Color(0.32, 0.84, 1.0)},
				{"id": "vl_echo3", "kind": "INSPECT", "label": "Inspect Waterfall Basin Echo Stone", "pos": Vector3(10.0, 0.4, -44.0), "color": Color(0.32, 0.84, 1.0)},
			],
			"intro_lines": [_line("Naruto Uzumaki", "serious", "The waterfalls at the Valley of the End are glowing with purple chakra. Let's meet Sasuke on the central island!", C_NAR)],
			"outro_lines": [_line("Sasuke Uchiha", "determined", "To break the resonance, we must climb both cliffs and attune the Senju and Uchiha Heritage Seals in order.", C_NAR)],
			"xp": 560, "recruits": [], "next_mission": "ST2_VL_02"
		},
		{
			"id": "ST2_VL_02", "arc_id": "ARC_V2_VALLEY", "optional": false, "est_minutes": 6, "rec_lv": 16,
			"title": "5.2 Trials of Senju & Uchiha", "type": "PUZZLE", "prereq": "ST2_VL_01", "location": "LOC_NAR_VALLEY",
			"giver": "Kakashi Hatake (Bridge Hub)", "giver_model": "hero_kakashi", "giver_pos": Vector3(8.0, 0.4, 12.0),
			"bg": "res://assets/cg/cg_valley_destiny.png",
			"desc": "Climb both West (Hashirama) and East (Madara) cliff terraces to attune the 4 Heritage Seals in exact order I → II → III → IV.",
			"ordered_puzzle": true,
			"objectives": [
				{"id": "vl_s1", "kind": "PUZZLE", "order": 1, "label": "Attune Senju South Seal (I)", "pos": Vector3(-52.0, 2.8, 12.0), "color": Color(0.28, 0.92, 0.46)},
				{"id": "vl_s2", "kind": "PUZZLE", "order": 2, "label": "Attune Uchiha South Seal (II)", "pos": Vector3(52.0, 2.8, 12.0), "color": Color(0.92, 0.22, 0.26)},
				{"id": "vl_s3", "kind": "PUZZLE", "order": 3, "label": "Attune Hashirama North Seal (III)", "pos": Vector3(-52.0, 2.8, -46.0), "color": Color(0.28, 0.92, 0.46)},
				{"id": "vl_s4", "kind": "PUZZLE", "order": 4, "label": "Attune Madara North Seal (IV)", "pos": Vector3(52.0, 2.8, -46.0), "color": Color(0.92, 0.22, 0.26)},
			],
			"intro_lines": [_line("Kakashi Hatake", "serious", "Alternate between Hashirama's West Cliff and Madara's East Cliff — Senju, Uchiha, Senju, Uchiha — to balance the valley's chakra.", C_NAR)],
			"outro_lines": [_line("Kakashi Hatake", "happy", "The heritage seals are balanced! Watch the bridges — Root-Rift ANBU just appeared on patrol.", C_NAR)],
			"xp": 620, "recruits": [], "next_mission": "ST2_VL_03"
		},
		{
			"id": "ST2_VL_03", "arc_id": "ARC_V2_VALLEY", "optional": false, "est_minutes": 6, "rec_lv": 17,
			"title": "5.3 Ambush in the Mist", "type": "STEALTH", "prereq": "ST2_VL_02", "location": "LOC_NAR_VALLEY",
			"giver": "Itachi Uchiha (Cliff Overlook)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Itachi.tscn", "giver_pos": Vector3(-46.0, 2.8, -10.0),
			"bg": "res://assets/cg/cg_valley_destiny.png",
			"desc": "Evade patrolling Root-Rift ANBU on the canyon bridges and disable 2 Forbidden Edo Seals.",
			"stealth_patrols": [
				{"id": "pat_vl1", "p1": Vector3(-48, 2.8, 0), "p2": Vector3(-48, 2.8, -36), "speed": 3.6, "vision": 8.5, "model": "res://assets/characters/anu_v10_rigged/scenes/Itachi.tscn", "enemies": ["EN_ROOT_ANBU", "EN_ROOT_ANBU"]},
				{"id": "pat_vl2", "p1": Vector3(48, 2.8, -36), "p2": Vector3(48, 2.8, 0), "speed": 3.6, "vision": 8.5, "model": "res://assets/characters/anu_v10_rigged/scenes/Itachi.tscn", "enemies": ["EN_ROOT_ANBU", "EN_ROOT_ANBU"]},
			],
			"objectives": [
				{"id": "vl_edo1", "kind": "STEALTH", "label": "Disable West Cliff Edo Seal", "pos": Vector3(-62.0, 2.8, -18.0), "color": Color(0.74, 0.28, 0.98)},
				{"id": "vl_edo2", "kind": "STEALTH", "label": "Disable East Cliff Edo Seal", "pos": Vector3(62.0, 2.8, -18.0), "color": Color(0.74, 0.28, 0.98)},
			],
			"intro_lines": [_line("Itachi Uchiha", "serious", "The real me stands before you now. Slip past the Root-Rift assassins and sever both Edo seals before Madara completes his summoning.", C_NAR)],
			"outro_lines": [_line("Itachi Uchiha", "determined", "Well done. Now face the guardian echo at the central bridge — and prove your resolve.", C_NAR)],
			"xp": 660, "recruits": [], "next_mission": "ST2_VL_04"
		},
		{
			"id": "ST2_VL_04", "arc_id": "ARC_V2_VALLEY", "optional": false, "est_minutes": 6, "rec_lv": 18,
			"title": "5.4 Bonds Across Generations", "type": "RIVAL", "prereq": "ST2_VL_03", "location": "LOC_NAR_VALLEY",
			"giver": "Sasuke Uchiha (Central Bridge)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Sasuke.tscn", "giver_pos": Vector3(0.0, 0.4, -18.0),
			"bg": "res://assets/cg/cg_valley_destiny.png",
			"desc": "Defeat the Root-Rift Elite Vanguard on the central river bridge and make a defining promise with Naruto and Sasuke.",
			"objectives": [
				{"id": "vl_rival", "kind": "COMBAT", "label": "Defeat the Root-Rift Elite Vanguard", "pos": Vector3(0.0, 0.4, -26.0), "enemies": ["EN_ROOT_ANBU", "EN_AKATSUKI_VANGUARD"]},
			],
			"intro_lines": [
				_line("Naruto Uzumaki", "sad", "Seeing these two statues reminds me how close we came to losing each other, Sasuke...", C_NAR),
				_line("Sasuke Uchiha", "determined", "The past stays in the past. Today we fight together — draw your steel!", C_NAR)
			],
			"choice": {
				"prompt": "Beneath the twin waterfalls, what vow do you seal with Team 7?",
				"options": [
					{"label": "Vow to protect every world's bonds together", "flag": "valley_vow_bonds", "reply": _line("Naruto Uzumaki", "happy", "That's the spirit! With bonds like ours, even Six-Paths Madara doesn't stand a chance!", C_NAR)},
					{"label": "Vow to surpass every legend of the past", "flag": "valley_vow_power", "reply": _line("Sasuke Uchiha", "determined", "Agreed. We won't live in Hashirama or Madara's shadow — we'll surpass them.", C_NAR)}
				]
			},
			"outro_lines": [_line("Itachi Uchiha", "serious", "Madara waits at the foot of the twin waterfalls. Let's end this echo once and for all.", C_NAR)],
			"xp": 700, "recruits": [], "next_mission": "ST2_VL_05"
		},
		{
			"id": "ST2_VL_05", "arc_id": "ARC_V2_VALLEY", "optional": false, "est_minutes": 7, "rec_lv": 19,
			"title": "5.5 Six-Paths Convergence", "type": "BOSS", "prereq": "ST2_VL_04", "location": "LOC_NAR_VALLEY",
			"giver": "Six-Paths Rift-Madara", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Madara.tscn", "giver_pos": Vector3(0.0, 0.4, -48.0),
			"bg": "res://assets/cg/cg_valley_destiny.png",
			"desc": "Defeat 2-phase boss Six-Paths Rift-Madara beneath the twin waterfalls. Earns Itachi Uchiha's permanent allegiance.",
			"objectives": [
				{"id": "vl_boss", "kind": "BOSS", "label": "Defeat Six-Paths Rift-Madara", "pos": Vector3(0.0, 0.4, -48.0), "enemies": ["EN_SIXPATHS_MADARA", "EN_ROOT_ANBU"]},
			],
			"intro_lines": [
				_line("Six-Paths Rift-Madara", "angry", "Pirates, Saiyans, Shinobi — dance for me beneath the waterfalls of history!!", C_BOSS, "madara"),
				_line("Itachi Uchiha", "determined", "Your era of endless war ends here, Madara.", C_NAR)
			],
			"outro_lines": [
				_line("Itachi Uchiha", "happy", "The valley is finally at peace. I will walk with your crew to the final summit — in Wano Country.", C_NAR),
				_line("Roronoa Zoro", "determined", "Wano Country! A dragon-sized rift just tore open above Onigashima's Skull-Gate. Set course!", C_OP)
			],
			"xp": 860, "recruits": ["CHAR_ITACHI"], "next_mission": "ST2_WN_01"
		},

		# ==================== ARC VI: WANO COUNTRY (6 MISSIONS, 36 MIN) ====================
		{
			"id": "ST2_WN_01", "arc_id": "ARC_V2_WANO", "optional": false, "est_minutes": 5, "rec_lv": 20,
			"title": "6.1 Sakura Promenade Intrigue", "type": "INVESTIGATE", "prereq": "ST2_VL_05", "location": "LOC_OP_WANO",
			"giver": "Roronoa Zoro (Kuri Torii)", "giver_model": "hero_zoro", "giver_pos": Vector3(-8.0, 0.2, 58.0),
			"bg": "res://assets/cg/cg_wano_dawn.png",
			"desc": "Speak with Son Goku & Trafalgar Law along Wano's crimson Torii Promenade and uncover 3 Beast-Rift Smuggler Marks.",
			"objectives": [
				{"id": "wn_talk_goku", "kind": "TALK", "label": "Meet Son Goku under the Sakura Trees", "pos": Vector3(12.0, 0.2, 54.0), "model": "hero_goku", "npc_name": "Son Goku",
				 "dialogue": [
					_line("Son Goku", "surprised", "Whoa, the ki coming off that giant horned gate to the north is insane! Even stronger than Cell!", C_DBZ),
					_line("Monkey D. Luffy", "determined", "That's the Onigashima Skull-Gate! Let's find the rebel beacons and take the summit back!", C_OP)
				 ]},
				{"id": "wn_mark1", "kind": "INSPECT", "label": "Inspect South Torii Smuggler Mark", "pos": Vector3(-16.0, 0.2, 50.0), "color": Color(0.98, 0.34, 0.42)},
				{"id": "wn_mark2", "kind": "INSPECT", "label": "Inspect Flower Capital Square Mark", "pos": Vector3(0.0, 1.6, 26.0), "color": Color(0.98, 0.34, 0.42)},
				{"id": "wn_mark3", "kind": "INSPECT", "label": "Inspect Dragon Bridge Gate Mark", "pos": Vector3(0.0, 1.6, 6.0), "color": Color(0.98, 0.34, 0.42)},
			],
			"intro_lines": [_line("Roronoa Zoro", "serious", "Welcome to Wano Country. The Flower Capital looks peaceful, but Beast-Rift forces have occupied the Pagoda Summit.", C_OP)],
			"outro_lines": [_line("Trafalgar Law", "determined", "The rebel signal lanterns are hidden on both tea-house terraces. Light all four to rally our allies!", C_OP)],
			"xp": 640, "recruits": [], "next_mission": "ST2_WN_02"
		},
		{
			"id": "ST2_WN_02", "arc_id": "ARC_V2_WANO", "optional": false, "est_minutes": 6, "rec_lv": 21,
			"title": "6.2 Lanterns of the Flower Capital", "type": "PUZZLE", "prereq": "ST2_WN_01", "location": "LOC_OP_WANO",
			"giver": "Nami (Flower Capital)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Nami.tscn", "giver_pos": Vector3(-12.0, 1.6, 22.0),
			"bg": "res://assets/cg/cg_wano_dawn.png",
			"desc": "Climb the West & East Tea-House Watch Terraces and ignite all 4 Samurai Rebellion Beacons.",
			"objectives": [
				{"id": "wn_b1", "kind": "PUZZLE", "label": "Light West Terrace South Beacon", "pos": Vector3(-54.0, 3.6, 30.0), "color": Color(1.0, 0.72, 0.20)},
				{"id": "wn_b2", "kind": "PUZZLE", "label": "Light West Terrace North Beacon", "pos": Vector3(-54.0, 3.6, 14.0), "color": Color(1.0, 0.72, 0.20)},
				{"id": "wn_b3", "kind": "PUZZLE", "label": "Light East Terrace South Beacon", "pos": Vector3(54.0, 3.6, 30.0), "color": Color(1.0, 0.72, 0.20)},
				{"id": "wn_b4", "kind": "PUZZLE", "label": "Light East Terrace North Beacon", "pos": Vector3(54.0, 3.6, 14.0), "color": Color(1.0, 0.72, 0.20)},
			],
			"intro_lines": [_line("Nami", "determined", "Light all four rebellion lanterns on the high wooden terraces so the samurai know the raid has begun!", C_OP)],
			"outro_lines": [_line("Nami", "happy", "All four golden beacons are burning bright across Wano! Now slip past the alley patrols to unlock the bridge gates!", C_OP)],
			"xp": 680, "recruits": [], "next_mission": "ST2_WN_03"
		},
		{
			"id": "ST2_WN_03", "arc_id": "ARC_V2_WANO", "optional": false, "est_minutes": 6, "rec_lv": 22,
			"title": "6.3 Infiltration of the Shogun's Alley", "type": "STEALTH", "prereq": "ST2_WN_02", "location": "LOC_OP_WANO",
			"giver": "Kakashi Hatake (Alley Shadow)", "giver_model": "hero_kakashi", "giver_pos": Vector3(14.0, 1.6, 22.0),
			"bg": "res://assets/cg/cg_wano_dawn.png",
			"desc": "Evade patrolling Oniwabanshu Rift-Ninjas in the Flower Capital and unlock 2 Dragon Bridge Lock Gates.",
			"stealth_patrols": [
				{"id": "pat_wn1", "p1": Vector3(-22, 1.6, 34), "p2": Vector3(-22, 1.6, 10), "speed": 3.8, "vision": 8.5, "model": "res://assets/characters/anu_v10_rigged/scenes/Sasuke.tscn", "enemies": ["EN_BEAST_CAPTAIN", "EN_ROOT_ANBU"]},
				{"id": "pat_wn2", "p1": Vector3(22, 1.6, 10), "p2": Vector3(22, 1.6, 34), "speed": 3.8, "vision": 8.5, "model": "res://assets/characters/anu_v10_rigged/scenes/Sasuke.tscn", "enemies": ["EN_BEAST_CAPTAIN", "EN_ROOT_ANBU"]},
			],
			"objectives": [
				{"id": "wn_gate1", "kind": "STEALTH", "label": "Unlock West Bridge Seal Gate", "pos": Vector3(-18.0, 1.6, 8.0), "color": Color(0.28, 0.94, 0.72)},
				{"id": "wn_gate2", "kind": "STEALTH", "label": "Unlock East Bridge Seal Gate", "pos": Vector3(18.0, 1.6, 8.0), "color": Color(0.28, 0.94, 0.72)},
			],
			"intro_lines": [_line("Kakashi Hatake", "serious", "Oniwabanshu Rift-Ninjas sweep both castle alleys. Unlock both bridge seals quietly.", C_NAR)],
			"outro_lines": [_line("Kakashi Hatake", "happy", "Dragon Bridge is unlocked! Escort the Wano Samurai Captain across to the Pagoda Plaza!", C_NAR)],
			"xp": 720, "recruits": [], "next_mission": "ST2_WN_04"
		},
		{
			"id": "ST2_WN_04", "arc_id": "ARC_V2_WANO", "optional": false, "est_minutes": 6, "rec_lv": 23,
			"title": "6.4 March Across Dragon Bridge", "type": "ESCORT", "prereq": "ST2_WN_03", "location": "LOC_OP_WANO",
			"giver": "Wano Samurai Captain", "giver_model": "hero_zoro", "giver_pos": Vector3(0.0, 2.0, 0.0),
			"bg": "res://assets/cg/cg_wano_dawn.png",
			"desc": "Escort the Wano Samurai Captain across the Vermilion Dragon Bridge while shattering the Beast-Rift elite blockade.",
			"escort": {
				"name": "Wano Samurai Captain", "model": "hero_zoro",
				"start": Vector3(0.0, 2.0, -2.0), "waypoints": [Vector3(0.0, 2.0, -16.0), Vector3(0.0, 3.2, -40.0)]
			},
			"objectives": [
				{"id": "wn_br_fight", "kind": "COMBAT", "label": "Defeat the Dragon Bridge Beast Blockade", "pos": Vector3(0.0, 2.0, -16.0), "enemies": ["EN_BEAST_CAPTAIN", "EN_BEAST_CAPTAIN"]},
				{"id": "wn_br_end", "kind": "ESCORT", "label": "Escort Captain to Shogun's Pagoda Plaza", "pos": Vector3(0.0, 3.2, -40.0), "color": Color(0.28, 0.96, 0.62)},
			],
			"intro_lines": [_line("Wano Samurai Captain", "determined", "March beside me across the Vermilion Dragon Bridge! Wano's dawn lies just ahead!", C_NPC, "scout")],
			"outro_lines": [_line("Wano Samurai Captain", "happy", "We hold the Pagoda Plaza! Steel yourselves — evolved enemies guard the Summit steps!", C_NPC, "scout")],
			"xp": 760, "recruits": [], "next_mission": "ST2_WN_05"
		},
		{
			"id": "ST2_WN_05", "arc_id": "ARC_V2_WANO", "optional": false, "est_minutes": 6, "rec_lv": 24,
			"title": "6.5 Trial of the Evolved Party", "type": "RIVAL", "prereq": "ST2_WN_04", "location": "LOC_OP_WANO",
			"giver": "Golden Frieza Vanguard", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Frieza.tscn", "giver_pos": Vector3(0.0, 3.2, -48.0),
			"bg": "res://assets/cg/cg_nexus_convergence.png",
			"desc": "Overcome the Apex Vanguard guarding the Pagoda Summit before facing the Emperor Dragon Sovereign.",
			"objectives": [
				{"id": "wn_vanguard", "kind": "BOSS", "label": "Defeat the Apex Multiverse Vanguard", "pos": Vector3(0.0, 3.2, -48.0), "enemies": ["EN_APEX_ECHO", "EN_BEAST_CAPTAIN"]},
			],
			"intro_lines": [
				_line("Frieza", "happy", "Ohohoho! Impressed you survived Marineford and the Valley. Let's see if your newly evolved forms can handle true imperial radiance!", C_BOSS),
				_line("Vegeta", "angry", "Out of our way, Frieza! We're taking down the Dragon Sovereign right now!", C_DBZ)
			],
			"outro_lines": [_line("Son Gohan", "determined", "The vanguard is broken! Every hero from all three worlds — step up to the Skull-Gate Summit!", C_DBZ)],
			"xp": 840, "recruits": [], "next_mission": "ST2_WN_06"
		},
		{
			"id": "ST2_WN_06", "arc_id": "ARC_V2_WANO", "optional": false, "est_minutes": 7, "rec_lv": 25,
			"title": "6.6 Sovereign of the Fractured Dimensions", "type": "BOSS", "prereq": "ST2_WN_05", "location": "LOC_OP_WANO",
			"giver": "Emperor Dragon Kaido-Rift", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Whitebeard.tscn", "giver_pos": Vector3(0.0, 3.2, -62.0),
			"bg": "res://assets/cg/cg_party_victory.png",
			"desc": "Defeat the 2-phase crossover Sovereign Emperor Dragon Kaido-Rift at the Onigashima Skull-Gate Summit to restore dawn across all worlds.",
			"objectives": [
				{"id": "wn_final_boss", "kind": "BOSS", "label": "Defeat Emperor Dragon Kaido-Rift Sovereign", "pos": Vector3(0.0, 3.2, -62.0), "enemies": ["EN_KAIDO_RIFT", "EN_BEAST_CAPTAIN"]},
			],
			"intro_lines": [
				_line("Emperor Dragon Kaido-Rift", "angry", "WORORORO!! Pirates, Shinobi, Saiyans — all of your worlds belong to the strongest creature across every dimension!!", C_BOSS, "whitebeard"),
				_line("Monkey D. Luffy", "determined", "I'm gonna surpass you and bring the dawn back to Wano and EVERY world!!", C_OP),
				_line("Naruto Uzumaki", "determined", "Together, our evolved party can't lose! Believe it!!", C_NAR),
				_line("Son Goku", "determined", "Full power — let's finish this together!!", C_DBZ)
			],
			"outro_lines": [
				_line("Monkey D. Luffy", "happy", "WE DID IT!! Look at the sunrise over Wano — every single dimensional fracture is healing!!", C_OP),
				_line("Roronoa Zoro", "happy", "Not a bad adventure. Whenever the next storm hits, our crew will be ready.", C_OP),
				_line("Kakashi Hatake", "happy", "The Nexus Sky Citadel is whole again. Train your full 21-hero roster in the Mastery Dojo and unlock every permanent evolution!", C_NAR)
			],
			"xp": 1400, "recruits": [], "next_mission": ""
		},

		# ==================== V2.0 OPTIONAL TRAINING & EVOLVED BOSS CHALLENGES (6 MISSIONS, 34 MIN) ====================
		{
			"id": "ST2_TRN_01", "arc_id": "ARC_V2_TRAINING", "optional": true, "est_minutes": 5, "rec_lv": 6,
			"title": "Dojo: One Piece Grand Line Spar", "type": "COMBAT", "prereq": "", "location": "LOC_NEXUS",
			"giver": "Zoro (Nexus Training Dojo)", "giver_model": "hero_zoro", "giver_pos": Vector3(-12.0, 0.0, -6.0),
			"bg": "res://assets/cg/cg_evolution_awakening.png",
			"desc": "High-XP Nexus training spar against CP9 & Marine elites — ideal for leveling party & reserve heroes toward evolution milestones!",
			"objectives": [
				{"id": "trn_op1", "kind": "COMBAT", "label": "Clear Grand Line Training Bout", "pos": Vector3(-12.0, 0.0, -6.0), "enemies": ["EN_CP9_ELITE", "EN_MARINE_VICE"]},
			],
			"intro_lines": [_line("Roronoa Zoro", "determined", "Want to awaken your permanent evolutions? Step into the Nexus Dojo and test your steel!", C_OP)],
			"outro_lines": [_line("Roronoa Zoro", "happy", "Solid footwork! Both active and reserve party members earned heavy training XP!", C_OP)],
			"xp": 520, "recruits": [], "next_mission": ""
		},
		{
			"id": "ST2_TRN_02", "arc_id": "ARC_V2_TRAINING", "optional": true, "est_minutes": 5, "rec_lv": 10,
			"title": "Dojo: Shinobi Chakra Gauntlet", "type": "COMBAT", "prereq": "", "location": "LOC_NEXUS",
			"giver": "Kakashi (Nexus Training Dojo)", "giver_model": "hero_kakashi", "giver_pos": Vector3(0.0, 0.0, -16.0),
			"bg": "res://assets/cg/cg_evolution_awakening.png",
			"desc": "High-XP Nexus shinobi combat drill against Root-Rift ANBU & Akatsuki phantoms to accelerate party leveling.",
			"objectives": [
				{"id": "trn_nar1", "kind": "COMBAT", "label": "Clear Shinobi Chakra Drill", "pos": Vector3(0.0, 0.0, -16.0), "enemies": ["EN_ROOT_ANBU", "EN_AKATSUKI_VANGUARD"]},
			],
			"intro_lines": [_line("Kakashi Hatake", "serious", "Teamwork wins wars. Survive this shinobi gauntlet to power up your entire roster.", C_NAR)],
			"outro_lines": [_line("Kakashi Hatake", "happy", "Impressive coordination! Check your Party screen to see who is close to their next Evolution milestone.", C_NAR)],
			"xp": 640, "recruits": [], "next_mission": ""
		},
		{
			"id": "ST2_TRN_03", "arc_id": "ARC_V2_TRAINING", "optional": true, "est_minutes": 5, "rec_lv": 14,
			"title": "Dojo: Saiyan Hyperbolic Spar", "type": "COMBAT", "prereq": "", "location": "LOC_NEXUS",
			"giver": "Goku (Nexus Training Dojo)", "giver_model": "hero_goku", "giver_pos": Vector3(12.0, 0.0, -6.0),
			"bg": "res://assets/cg/cg_evolution_awakening.png",
			"desc": "Intense Saiyan high-XP training match against Elite Bio-Cell Juniors & Vegeta's sparring echo.",
			"objectives": [
				{"id": "trn_db1", "kind": "COMBAT", "label": "Win the Saiyan Hyperbolic Match", "pos": Vector3(12.0, 0.0, -6.0), "enemies": ["EN_CELL_JR_ELITE", "EN_VEGETA_RIVAL"]},
			],
			"intro_lines": [_line("Son Goku", "happy", "Haha, ready for some serious Hyperbolic training? Let's push past our limits!", C_DBZ)],
			"outro_lines": [_line("Son Goku", "happy", "Awesome fight! Everybody in the party just got way stronger!", C_DBZ)],
			"xp": 780, "recruits": [], "next_mission": ""
		},
		{
			"id": "ST2_OPT_01", "arc_id": "ARC_V2_TRAINING", "optional": true, "est_minutes": 5, "rec_lv": 12,
			"title": "Side: Marineford Sunken Armory", "type": "EXPLORE", "prereq": "ST2_MF_01", "location": "LOC_OP_MARINEFORD",
			"giver": "Nami (Moby Dick Dock)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Nami.tscn", "giver_pos": Vector3(-28.0, 0.2, 54.0),
			"bg": "res://assets/cg/cg_marineford_clash.png",
			"desc": "Search Marineford's Frozen Bay & Bastion corners for 3 forgotten Marine Armory Supply Caches.",
			"objectives": [
				{"id": "mf_arm1", "kind": "INSPECT", "label": "Recover West Ice Bay Cache", "pos": Vector3(-48.0, 0.2, 46.0), "color": Color(1.0, 0.84, 0.22)},
				{"id": "mf_arm2", "kind": "INSPECT", "label": "Recover East Ice Bay Cache", "pos": Vector3(48.0, 0.2, 46.0), "color": Color(1.0, 0.84, 0.22)},
				{"id": "mf_arm3", "kind": "INSPECT", "label": "Recover Pagoda East Relic", "pos": Vector3(36.0, 3.2, -56.0), "color": Color(1.0, 0.84, 0.22)},
			],
			"intro_lines": [_line("Nami", "happy", "Three Marine armory caches washed onto the ice! Let's grab them before they sink!", C_OP)],
			"outro_lines": [_line("Nami", "happy", "All three recovered — huge XP boost for the whole roster!", C_OP)],
			"xp": 560, "recruits": [], "next_mission": ""
		},
		{
			"id": "ST2_OPT_02", "arc_id": "ARC_V2_TRAINING", "optional": true, "est_minutes": 7, "rec_lv": 20,
			"title": "Apex Trial: Eternal Hokage Echo", "type": "BOSS", "prereq": "ST2_VL_05", "location": "LOC_NAR_VALLEY",
			"giver": "Eternal Echo (Hashirama Cliff)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Madara.tscn", "giver_pos": Vector3(-54.0, 2.8, -28.0),
			"bg": "res://assets/cg/cg_valley_destiny.png",
			"desc": "High-difficulty optional boss designed for permanently evolved characters atop Hashirama's Cliff.",
			"objectives": [
				{"id": "vl_apex", "kind": "BOSS", "label": "Defeat Eternal Six-Paths Echo", "pos": Vector3(-54.0, 2.8, -28.0), "enemies": ["EN_SIXPATHS_MADARA", "EN_APEX_ECHO"]},
			],
			"intro_lines": [_line("Six-Paths Rift-Madara", "serious", "Bring your evolved forms to Hashirama's Cliff and show me true transcendence!", C_BOSS, "madara")],
			"outro_lines": [_line("Naruto Uzumaki", "happy", "We beat the Eternal Echo! Our evolved powers really paid off!", C_NAR)],
			"xp": 1100, "recruits": [], "next_mission": ""
		},
		{
			"id": "ST2_OPT_03", "arc_id": "ARC_V2_TRAINING", "optional": true, "est_minutes": 7, "rec_lv": 25,
			"title": "Apex Trial: Multiverse Summit Gauntlet", "type": "BOSS", "prereq": "ST2_WN_06", "location": "LOC_OP_WANO",
			"giver": "Apex Sovereign (Onigashima Horn)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Frieza.tscn", "giver_pos": Vector3(24.0, 3.2, -56.0),
			"bg": "res://assets/cg/cg_nexus_convergence.png",
			"desc": "Ultimate V2.0 optional challenge at Wano Summit for fully evolved Lv 25+ parties.",
			"objectives": [
				{"id": "wn_apex", "kind": "BOSS", "label": "Defeat the Multiverse Apex Duo", "pos": Vector3(24.0, 3.2, -56.0), "enemies": ["EN_KAIDO_RIFT", "EN_APEX_ECHO"]},
			],
			"intro_lines": [_line("Apex Multiverse Guardian", "angry", "Only a fully evolved 5-hero squad can endure the Multiverse Summit Gauntlet!", C_BOSS, "frieza")],
			"outro_lines": [_line("Monkey D. Luffy", "happy", "SHISHISHI!! We conquered the ultimate Multiverse Summit!!", C_OP)],
			"xp": 1500, "recruits": [], "next_mission": ""
		},
	]

static func get_v2_estimated_minutes() -> Dictionary:
	var main_m := 0
	var opt_m := 0
	for m in get_v2_missions():
		if bool(m.get("optional", false)): opt_m += int(m.get("est_minutes", 5))
		else: main_m += int(m.get("est_minutes", 5))
	return {"main": main_m, "optional": opt_m, "total": main_m + opt_m}
