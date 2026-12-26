class_name StoryDBWorldOverhaul
extends RefCounted

# ==============================================================================
# ANIME ULTIMATE NAKAMA — V21 WORLD QUALITY & PLAYABILITY OVERHAUL MISSIONS
# Ensures ALL 23/23 World Map destinations have genuine playable gameplay
# (exploration, investigation, training & combat) with earned-only recruitment.
# ==============================================================================

const C_OP := Color(0.96, 0.56, 0.16)
const C_NAR := Color(0.98, 0.44, 0.14)
const C_DB := Color(0.98, 0.78, 0.16)

static func _line(speaker: String, expr: String, text: String, col: Color) -> Dictionary:
	return {"speaker": speaker, "expr": expr, "text": text, "color": col}

static func get_overhaul_arcs() -> Array:
	return [
		{
			"id": "ARC_V21_WORLD_EXPEDITIONS",
			"title": "Grand World Expeditions & Island Trials",
			"franchise": "All Worlds",
			"order": 10,
			"optional": true,
			"summary": "Explore newly rebuilt Konoha-scale islands and cities — Sabaody Archipelago, Dressrosa, Mount Paozu, Kame House Island, Alabasta, Arlong Park, Five Kage Summit & Tenkaichi Budokai."
		}
	]

static func get_overhaul_enemies() -> Dictionary:
	return {
		"EN_SAB_PACIFISTA": {
			"id": "EN_SAB_PACIFISTA", "name": "Grove 1 Pacifista Sentinel", "franchise": "One Piece", "archetype": "ELITE",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Whitebeard.tscn", "color": Color(0.32, 0.72, 0.96),
			"hp": 460, "atk": 54, "def": 30, "spd": 20, "xp": 240,
			"attacks": [
				{"name": "Laser Palm Beam", "power": 1.42, "fx": "beam", "color": Color(1.0, 0.86, 0.24), "aoe": true},
				{"name": "Cyborg Smash", "power": 1.38, "fx": "punch", "color": Color(0.45, 0.80, 1.0), "aoe": false}
			]
		},
		"EN_DR_GLADIATOR": {
			"id": "EN_DR_GLADIATOR", "name": "Corrida Colosseum Champion", "franchise": "One Piece", "archetype": "ELITE",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Shanks.tscn", "color": Color(0.88, 0.34, 0.22),
			"hp": 490, "atk": 58, "def": 28, "spd": 25, "xp": 260,
			"attacks": [
				{"name": "Colosseum Breaker", "power": 1.45, "fx": "slash", "color": Color(0.98, 0.62, 0.20), "aoe": true},
				{"name": "Crimson Thrust", "power": 1.40, "fx": "slash", "color": Color(0.96, 0.28, 0.22), "aoe": false}
			]
		},
		"EN_PAOZU_RIVAL": {
			"id": "EN_PAOZU_RIVAL", "name": "Mount Paozu Rift-Challenger", "franchise": "Dragon Ball Z", "archetype": "ELITE",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Vegeta.tscn", "color": Color(0.24, 0.64, 0.96),
			"hp": 450, "atk": 56, "def": 26, "spd": 27, "xp": 250,
			"attacks": [
				{"name": "Mountain Volley", "power": 1.40, "fx": "beam", "color": Color(0.44, 0.78, 1.0), "aoe": true},
				{"name": "Meteor Elbow", "power": 1.36, "fx": "punch", "color": Color(0.98, 0.82, 0.24), "aoe": false}
			]
		},
		"EN_KAME_DISCIPLE": {
			"id": "EN_KAME_DISCIPLE", "name": "Turtle School Sparring Master", "franchise": "Dragon Ball Z", "archetype": "ELITE",
			"model": "res://assets/characters/anu_v10_rigged/scenes/Gohan.tscn", "color": Color(0.96, 0.50, 0.16),
			"hp": 420, "atk": 52, "def": 24, "spd": 26, "xp": 230,
			"attacks": [
				{"name": "Turtle Wave", "power": 1.38, "fx": "beam", "color": Color(0.24, 0.82, 1.0), "aoe": false},
				{"name": "Beach Flurry", "power": 1.32, "fx": "punch", "color": Color(1.0, 0.76, 0.22), "aoe": true}
			]
		},
	}

static func get_overhaul_missions() -> Array:
	return [
		{
			"id": "WO_SABAODY_01", "arc_id": "ARC_V21_WORLD_EXPEDITIONS", "optional": true, "est_minutes": 7, "rec_lv": 7,
			"title": "Coating Run at Grove 13", "type": "EXPLORE", "prereq": "", "location": "LOC_OP_SABAODY",
			"giver": "Trafalgar Law (Grove 13)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Trafalgar_Law.tscn", "giver_pos": Vector3(6.0, 0.25, 50.0),
			"bg": "",
			"desc": "Explore Sabaody's Yarukiman Mangroves, inspect Shakky's Bar and the Coating Dock, and repel the Pacifista Sentinel at Grove 1.",
			"objectives": [
				{"id": "wo_sab_bar", "kind": "INSPECT", "label": "Inspect Shakky's Rip-Off Bar", "pos": Vector3(14.0, 0.25, 44.0), "color": Color(0.98, 0.74, 0.24)},
				{"id": "wo_sab_dock", "kind": "INSPECT", "label": "Collect Resin Sample at Coating Dock", "pos": Vector3(-14.0, 0.25, 42.0), "color": Color(0.42, 0.88, 0.98)},
				{"id": "wo_sab_fight", "kind": "COMBAT", "label": "Defeat Grove 1 Pacifista Sentinel", "pos": Vector3(0.0, 1.6, -42.0), "enemies": ["EN_SAB_PACIFISTA", "EN_CP9_SENTRY"]},
			],
			"intro_lines": [
				_line("Trafalgar Law", "serious", "The Yarukiman mangroves are buzzing with Marine signals. Check Shakky's Bar and the Coating Dock, then clear Grove 1.", C_OP)
			],
			"outro_lines": [
				_line("Monkey D. Luffy", "happy", "Awesome! The coating bubbles are safe and Grove 1 is wide open!", C_OP)
			],
			"xp": 420, "recruits": [], "next_mission": ""
		},
		{
			"id": "WO_DRESSROSA_01", "arc_id": "ARC_V21_WORLD_EXPEDITIONS", "optional": true, "est_minutes": 8, "rec_lv": 9,
			"title": "Gladiators of Corrida Colosseum", "type": "COMBAT", "prereq": "", "location": "LOC_OP_DRESSROSA",
			"giver": "Roronoa Zoro (Harbor Promenade)", "giver_model": "hero_zoro", "giver_pos": Vector3(6.0, 0.25, 52.0),
			"bg": "",
			"desc": "Walk Acacia's terracotta streets to Fountain Plaza, survey Sunflower Hill, and defeat the Colosseum Champions inside Corrida Colosseum.",
			"objectives": [
				{"id": "wo_dr_plaza", "kind": "EXPLORE", "label": "Reach Acacia Fountain Plaza", "pos": Vector3(0.0, 0.25, 20.0), "color": Color(0.98, 0.76, 0.24)},
				{"id": "wo_dr_hill", "kind": "INSPECT", "label": "Survey Sunflower Hill Overlook", "pos": Vector3(46.0, 2.4, -38.0), "color": Color(0.96, 0.82, 0.18)},
				{"id": "wo_dr_arena", "kind": "COMBAT", "label": "Win in Corrida Colosseum Ring", "pos": Vector3(0.0, 1.8, -46.0), "enemies": ["EN_DR_GLADIATOR", "EN_DR_GLADIATOR"]},
			],
			"intro_lines": [
				_line("Roronoa Zoro", "determined", "This city's Colosseum is drawing fighters from every dimension. Let's check Sunflower Hill and step into the ring!", C_OP)
			],
			"outro_lines": [
				_line("Roronoa Zoro", "happy", "Not bad. The Corrida Colosseum crowd won't forget that bout anytime soon.", C_OP)
			],
			"xp": 480, "recruits": [], "next_mission": ""
		},
		{
			"id": "WO_PAOZU_01", "arc_id": "ARC_V21_WORLD_EXPEDITIONS", "optional": true, "est_minutes": 7, "rec_lv": 6,
			"title": "Mount Paozu Heritage Trial", "type": "EXPLORE", "prereq": "", "location": "LOC_DB_PAOZU",
			"giver": "Son Goku (Paozu Yard)", "giver_model": "hero_goku", "giver_pos": Vector3(-8.0, 0.25, 44.0),
			"bg": "",
			"desc": "Cross the wooden mountain bridge, train in the Pine Clearing, pay respects at Grandpa Gohan's Shrine, and spar a Rift-Challenger.",
			"objectives": [
				{"id": "wo_pao_bridge", "kind": "EXPLORE", "label": "Cross the Paozu River Bridge", "pos": Vector3(0.0, 0.8, 12.0), "color": Color(0.32, 0.86, 0.42)},
				{"id": "wo_pao_yard", "kind": "INSPECT", "label": "Test the Pine Training Boulders", "pos": Vector3(-36.0, 0.25, -22.0), "color": Color(0.98, 0.78, 0.20)},
				{"id": "wo_pao_shrine", "kind": "COMBAT", "label": "Spar at Grandpa Gohan's Shrine", "pos": Vector3(0.0, 2.5, -52.0), "enemies": ["EN_PAOZU_RIVAL"]},
			],
			"intro_lines": [
				_line("Son Goku", "happy", "Welcome to Mount Paozu! Cross the wooden bridge to my old training woods and meet me up at Grandpa Gohan's Shrine!", C_DB)
			],
			"outro_lines": [
				_line("Son Goku", "happy", "Haha, that was a great mountain workout! Come back anytime you want to train.", C_DB)
			],
			"xp": 400, "recruits": [], "next_mission": ""
		},
		{
			"id": "WO_KAME_01", "arc_id": "ARC_V21_WORLD_EXPEDITIONS", "optional": true, "est_minutes": 6, "rec_lv": 5,
			"title": "Turtle School Island Training", "type": "EXPLORE", "prereq": "", "location": "LOC_DB_KAME",
			"giver": "Son Gohan (Kame House Porch)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Gohan.tscn", "giver_pos": Vector3(6.0, 0.25, 14.0),
			"bg": "",
			"desc": "Inspect Kame House, cross the east boardwalk to the Coastal Beacon, and complete a Turtle School sparring match on the West Sandbar.",
			"objectives": [
				{"id": "wo_kame_porch", "kind": "INSPECT", "label": "Check Master Roshi's Training Board", "pos": Vector3(0.0, 0.8, 2.0), "color": Color(0.96, 0.54, 0.62)},
				{"id": "wo_kame_pier", "kind": "EXPLORE", "label": "Run to the East Beacon Pier", "pos": Vector3(54.0, 0.35, 10.0), "color": Color(0.24, 0.82, 0.98)},
				{"id": "wo_kame_spar", "kind": "COMBAT", "label": "Spar on the West Sandbar Ring", "pos": Vector3(-58.0, 0.25, 4.0), "enemies": ["EN_KAME_DISCIPLE"]},
			],
			"intro_lines": [
				_line("Son Gohan", "happy", "Master Roshi expanded the boardwalks between all three islets! Let's run the full Turtle School circuit!", C_DB)
			],
			"outro_lines": [
				_line("Son Gohan", "determined", "That beach circuit really sharpens your footwork. Great job!", C_DB)
			],
			"xp": 380, "recruits": [], "next_mission": ""
		},
		{
			"id": "WO_KAGE_01", "arc_id": "ARC_V21_WORLD_EXPEDITIONS", "optional": true, "est_minutes": 6, "rec_lv": 8,
			"title": "Five Kage Summit Rift Defense", "type": "COMBAT", "prereq": "", "location": "LOC_NAR_KAGE",
			"giver": "Gaara (Summit Hall)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Gaara.tscn", "giver_pos": Vector3(0.0, 0.25, 10.0),
			"bg": "",
			"desc": "Secure the Five Kage Summit banners and defeat the rogue Rift Shinobi attempting to disrupt the alliance.",
			"objectives": [
				{"id": "wo_kage_seal", "kind": "INSPECT", "label": "Reinforce the Summit Alliance Seal", "pos": Vector3(-8.0, 0.25, -4.0), "color": Color(0.96, 0.56, 0.22)},
				{"id": "wo_kage_fight", "kind": "COMBAT", "label": "Repel Rogue Rift Shinobi", "pos": Vector3(8.0, 0.25, -6.0), "enemies": ["EN_UCHIHA_SCOUT", "EN_UCHIHA_SCOUT"]},
			],
			"intro_lines": [
				_line("Gaara", "serious", "Intruders have slipped into the Five Kage Summit hall. Reinforce the seal and drive them back.", C_NAR)
			],
			"outro_lines": [
				_line("Gaara", "determined", "The Five Kage Summit remains secure. The Hidden Villages stand with you.", C_NAR)
			],
			"xp": 430, "recruits": [], "next_mission": ""
		},
		{
			"id": "WO_TOURNAMENT_01", "arc_id": "ARC_V21_WORLD_EXPEDITIONS", "optional": true, "est_minutes": 6, "rec_lv": 7,
			"title": "Tenkaichi Budokai Exhibition", "type": "COMBAT", "prereq": "", "location": "LOC_DB_TOURNAMENT",
			"giver": "Vegeta (Tournament Gate)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Vegeta.tscn", "giver_pos": Vector3(0.0, 0.25, 12.0),
			"bg": "",
			"desc": "Step onto the World Martial Arts Arena tiles and prove your party's strength in a sanctioned exhibition bout.",
			"objectives": [
				{"id": "wo_tourn_ring", "kind": "EXPLORE", "label": "Enter the Tenkaichi Arena Ring", "pos": Vector3(0.0, 0.25, 0.0), "color": Color(0.98, 0.80, 0.20)},
				{"id": "wo_tourn_bout", "kind": "COMBAT", "label": "Win the Exhibition Gauntlet", "pos": Vector3(0.0, 0.25, -6.0), "enemies": ["EN_KAME_DISCIPLE", "EN_PAOZU_RIVAL"]},
			],
			"intro_lines": [
				_line("Vegeta", "determined", "If you call yourselves warriors, prove it on the Tenkaichi Budokai ring!", C_DB)
			],
			"outro_lines": [
				_line("Vegeta", "serious", "Hmph. Acceptable form. Keep pushing your limits.", C_DB)
			],
			"xp": 440, "recruits": [], "next_mission": ""
		},
		{
			"id": "WO_ALABASTA_01", "arc_id": "ARC_V21_WORLD_EXPEDITIONS", "optional": true, "est_minutes": 6, "rec_lv": 5,
			"title": "Alubarna Boulevard Patrol", "type": "EXPLORE", "prereq": "", "location": "LOC_OP_ALABASTA",
			"giver": "Nami (Alubarna Square)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Nami.tscn", "giver_pos": Vector3(0.0, 0.25, 14.0),
			"bg": "",
			"desc": "Patrol Alabasta's open market boulevards, inspect the bazaar stalls, and clear out lingering Rift raiders.",
			"objectives": [
				{"id": "wo_ala_bazaar", "kind": "INSPECT", "label": "Inspect Alubarna Bazaar Stalls", "pos": Vector3(-6.0, 0.25, 8.0), "color": Color(0.96, 0.72, 0.26)},
				{"id": "wo_ala_fight", "kind": "COMBAT", "label": "Clear Boulevard Rift Raiders", "pos": Vector3(0.0, 0.25, -8.0), "enemies": ["EN_CP9_SENTRY", "EN_UCHIHA_SCOUT"]},
			],
			"intro_lines": [
				_line("Nami", "happy", "The boulevards through Alubarna are wide open now! Let's check the bazaar stalls and make sure the streets stay safe.", C_OP)
			],
			"outro_lines": [
				_line("Nami", "happy", "Alabasta's merchants can breathe easy again!", C_OP)
			],
			"xp": 360, "recruits": [], "next_mission": ""
		},
		{
			"id": "WO_ARLONG_01", "arc_id": "ARC_V21_WORLD_EXPEDITIONS", "optional": true, "est_minutes": 6, "rec_lv": 4,
			"title": "Conomi Bay Perimeter Sweep", "type": "COMBAT", "prereq": "", "location": "LOC_OP_ARLONG",
			"giver": "Vinsmoke Sanji (Arlong Courtyard)", "giver_model": "res://assets/characters/anu_v10_rigged/scenes/Sanji.tscn", "giver_pos": Vector3(0.0, 0.25, 16.0),
			"bg": "",
			"desc": "Inspect the restored Arlong Park courtyard plaza and clear out the Sawtooth Rift raiders along the bay.",
			"objectives": [
				{"id": "wo_arl_plaza", "kind": "EXPLORE", "label": "Inspect the Central Stone Plaza", "pos": Vector3(0.0, 0.25, 8.0), "color": Color(0.32, 0.76, 0.96)},
				{"id": "wo_arl_fight", "kind": "COMBAT", "label": "Defeat Sawtooth Rift Raiders", "pos": Vector3(0.0, 0.25, -4.0), "enemies": ["EN_CP9_SENTRY", "EN_CP9_SENTRY"]},
			],
			"intro_lines": [
				_line("Vinsmoke Sanji", "serious", "Some Rift raiders tried to reclaim Arlong Park's courtyard. Let's sweep the plaza and kick them off Cocoyashi!", C_OP)
			],
			"outro_lines": [
				_line("Vinsmoke Sanji", "happy", "Courtyard cleared! Cocoyashi Village is safe once again.", C_OP)
			],
			"xp": 340, "recruits": [], "next_mission": ""
		},
	]
