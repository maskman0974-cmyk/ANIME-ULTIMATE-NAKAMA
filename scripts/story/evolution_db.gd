class_name EvolutionDB
extends RefCounted

# ==============================================================================
# ANIME ULTIMATE NAKAMA — PERMANENT CHARACTER EVOLUTION DATABASE (ALL 21 HEROES)
# Strictly separate from temporary in-battle transformations!
# Permanent evolutions unlock outside battle at individual level milestones,
# permanently swap the character to a visually distinct evolved 3D scene
# (assets/characters/evolved/<id>_evo.tscn), grant permanent stat & passive
# upgrades, and persist across map transitions, party switches, and Save v2.
# ==============================================================================

static func get_evolutions() -> Dictionary:
	return {
		"CHAR_LUFFY": {
			"char_id": "CHAR_LUFFY", "req_lv": 12,
			"base_form": "East Blue Captain", "evolved_form": "Emperor of the Sea (Onigashima Coat)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_LUFFY_evo.tscn",
			"bonus_hp": 70, "bonus_atk": 14, "bonus_def": 8, "bonus_spd": 4,
			"passive": "Conqueror's Resolve (+12% crit & permanent Onigashima Captain's Coat)",
			"visual_desc": "Dons the black-and-gold Onigashima Emperor's Coat with glowing Conqueror's Haki crown ring.",
			"narrative": "After shattering the Judicial Anchor and rallying heroes from three worlds, Luffy steps into the mantle of a true Emperor.",
			"accent": Color(0.95, 0.20, 0.22), "style": "emperor_coat"
		},
		"CHAR_ZORO": {
			"char_id": "CHAR_ZORO", "req_lv": 14,
			"base_form": "Pirate Hunter", "evolved_form": "King of Hell (Enma Awakened)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_ZORO_evo.tscn",
			"bonus_hp": 65, "bonus_atk": 18, "bonus_def": 7, "bonus_spd": 4,
			"passive": "Enma Mastery (+15% sword damage & permanent emerald Conqueror flame crest)",
			"visual_desc": "Black battle bandana, dark emerald Conqueror Haki rings, and blazing purple-green Enma aura plumes.",
			"narrative": "Taming Enma's ravenous Haki in Wano awakens Zoro's permanent King of Hell stance.",
			"accent": Color(0.18, 0.88, 0.42), "style": "king_of_hell"
		},
		"CHAR_SANJI": {
			"char_id": "CHAR_SANJI", "req_lv": 15,
			"base_form": "Black Leg", "evolved_form": "Ifrit Jambe (Awakened Exoskeleton)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_SANJI_evo.tscn",
			"bonus_hp": 60, "bonus_atk": 15, "bonus_def": 10, "bonus_spd": 7,
			"passive": "Germa Exoskeleton (+10 DEF, +7 SPD & permanent blue-white Ifrit leg flames)",
			"visual_desc": "Crimson-lined Stealth Cape and blazing blue-white Ifrit Jambe flame rings around his boots.",
			"narrative": "Pushing past human limits against CP9 and Marineford's elite ignites Sanji's hotter blue flame.",
			"accent": Color(0.26, 0.72, 1.0), "style": "ifrit_jambe"
		},
		"CHAR_NAMI": {
			"char_id": "CHAR_NAMI", "req_lv": 13,
			"base_form": "Cat Burglar Navigator", "evolved_form": "Zeus-Bound Weather Empress",
			"evolved_scene": "res://assets/characters/evolved/CHAR_NAMI_evo.tscn",
			"bonus_hp": 50, "bonus_atk": 16, "bonus_def": 6, "bonus_spd": 6,
			"passive": "Zeus Companion (+15% lightning AOE & floating thundercloud companion)",
			"visual_desc": "Floating golden-white Zeus thundercloud hovering beside her shoulder and golden Sorcery Clima-Tact glow.",
			"narrative": "Mastering the Rift storms binds a loyal Zeus stormcloud permanently to Nami's Clima-Tact.",
			"accent": Color(1.0, 0.84, 0.22), "style": "zeus_cloud"
		},
		"CHAR_SHANKS": {
			"char_id": "CHAR_SHANKS", "req_lv": 22,
			"base_form": "Red-Haired Captain", "evolved_form": "Red-Hair Yonko (Haki Sovereign)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_SHANKS_evo.tscn",
			"bonus_hp": 85, "bonus_atk": 20, "bonus_def": 10, "bonus_spd": 6,
			"passive": "Observation Killer (Ignores enemy guard mitigation partially + crimson Haki cloak)",
			"visual_desc": "Reinforced crimson-trimmed Yonko cloak shoulders and crackling red-black Conqueror's Haki halo.",
			"narrative": "Stepping onto Marineford's plaza to end the Paramount Rift unleashes Shanks' full Yonko presence.",
			"accent": Color(0.86, 0.14, 0.18), "style": "emperor_coat"
		},
		"CHAR_WHITEBEARD": {
			"char_id": "CHAR_WHITEBEARD", "req_lv": 24,
			"base_form": "Strongest Man", "evolved_form": "Prime Newgate (Quake Sovereign)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_WHITEBEARD_evo.tscn",
			"bonus_hp": 110, "bonus_atk": 22, "bonus_def": 14, "bonus_spd": 3,
			"passive": "World-Shaker (+110 HP & permanent Gura-Gura tremor orbs around shoulders)",
			"visual_desc": "Twin glowing white Gura-Gura seismic spheres orbiting his shoulders and gilded Emperor pauldrons.",
			"narrative": "Standing defiant before the Marineford Scaffold restores Newgate's legendary prime aura.",
			"accent": Color(0.92, 0.94, 1.0), "style": "quake_orbs"
		},
		"CHAR_LAW": {
			"char_id": "CHAR_LAW", "req_lv": 18,
			"base_form": "Surgeon of Death", "evolved_form": "Awakened K-ROOM Tactician",
			"evolved_scene": "res://assets/characters/evolved/CHAR_LAW_evo.tscn",
			"bonus_hp": 65, "bonus_atk": 17, "bonus_def": 8, "bonus_spd": 6,
			"passive": "Ope-Ope Awakening (Permanent spatial K-ROOM ring around blade & cloak)",
			"visual_desc": "Translucent cyan K-ROOM spatial halo hovering behind his back and gilded Heart shoulder mantle.",
			"narrative": "Slicing through Enies Lobby's Sea-Prism barriers unlocks Law's permanent Devil Fruit Awakening.",
			"accent": Color(0.24, 0.88, 0.98), "style": "kroom_ring"
		},
		"CHAR_NARUTO": {
			"char_id": "CHAR_NARUTO", "req_lv": 14,
			"base_form": "Konoha Genin", "evolved_form": "Seventh Hokage (Six-Paths Cloak)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_NARUTO_evo.tscn",
			"bonus_hp": 80, "bonus_atk": 16, "bonus_def": 9, "bonus_spd": 6,
			"passive": "Six-Paths Bonds (Permanent Hokage flame-hem cape & 6 Truth-Seeking Orbs)",
			"visual_desc": "White-and-flame Hokage Mantle and an arc of 6 black-gold Truth-Seeking Orbs floating behind his shoulders.",
			"narrative": "Uniting shinobi, pirates, and Saiyans at the Valley of the End awakens Naruto's Hokage mantle.",
			"accent": Color(1.0, 0.62, 0.14), "style": "hokage_orbs"
		},
		"CHAR_KAKASHI": {
			"char_id": "CHAR_KAKASHI", "req_lv": 17,
			"base_form": "Copy Ninja", "evolved_form": "Sixth Hokage (Double Mangekyo)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_KAKASHI_evo.tscn",
			"bonus_hp": 70, "bonus_atk": 17, "bonus_def": 9, "bonus_spd": 7,
			"passive": "Kamui Tactician (Permanent cyan Susanoo ribcage crest & Hokage shoulder cape)",
			"visual_desc": "Sixth Hokage mantle over flak vest and luminous cyan Susanoo chakra ribcage arcs.",
			"narrative": "Leading the Nexus Watch through three fractured dimensions elevates Kakashi to Sixth Hokage stature.",
			"accent": Color(0.32, 0.86, 1.0), "style": "susanoo_crest"
		},
		"CHAR_SASUKE": {
			"char_id": "CHAR_SASUKE", "req_lv": 16,
			"base_form": "Avenger", "evolved_form": "Shadow Hokage (Rinnegan Cloak)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_SASUKE_evo.tscn",
			"bonus_hp": 70, "bonus_atk": 19, "bonus_def": 8, "bonus_spd": 7,
			"passive": "Amenotejikara (+19 ATK & permanent violet Rinnegan Susanoo shoulder crest)",
			"visual_desc": "Dark Shadow-Hokage traveler cloak with glowing violet Rinnegan-Susanoo chakra arcs.",
			"narrative": "Making peace with Itachi's phantom and clashing at the Valley of the End forges Sasuke's Shadow Hokage resolve.",
			"accent": Color(0.62, 0.28, 0.96), "style": "susanoo_crest"
		},
		"CHAR_SAKURA": {
			"char_id": "CHAR_SAKURA", "req_lv": 15,
			"base_form": "Medical Kunoichi", "evolved_form": "Byakugo Master (Hundred Healings)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_SAKURA_evo.tscn",
			"bonus_hp": 75, "bonus_atk": 16, "bonus_def": 10, "bonus_spd": 5,
			"passive": "Strength of a Hundred (Permanent diamond forehead seal & pink chakra gauntlets)",
			"visual_desc": "Glowing violet Byakugo diamond crest on forehead, cherry-blossom chakra gauntlet rings, and medical sash.",
			"narrative": "Protecting wounded allies across Konoha and Sunagakure unlocks Sakura's permanent Byakugo Seal.",
			"accent": Color(0.98, 0.44, 0.68), "style": "byakugo_seal"
		},
		"CHAR_ITACHI": {
			"char_id": "CHAR_ITACHI", "req_lv": 20,
			"base_form": "Akatsuki Prodigy", "evolved_form": "Crimson Susanoo Guardian",
			"evolved_scene": "res://assets/characters/evolved/CHAR_ITACHI_evo.tscn",
			"bonus_hp": 75, "bonus_atk": 20, "bonus_def": 11, "bonus_spd": 6,
			"passive": "Yata & Totsuka Aegis (Permanent crimson-orange Susanoo mantle & crow halo)",
			"visual_desc": "Blazing vermilion Susanoo armor crest framing his Akatsuki cloak and orbiting obsidian crow talismans.",
			"narrative": "Breaking free of the Rift Syndicate's genjutsu lets Itachi fight openly as a crimson guardian.",
			"accent": Color(0.96, 0.24, 0.16), "style": "susanoo_crest"
		},
		"CHAR_GAARA": {
			"char_id": "CHAR_GAARA", "req_lv": 18,
			"base_form": "Sand Shinobi", "evolved_form": "Fifth Kazekage (Golden Sand Crown)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_GAARA_evo.tscn",
			"bonus_hp": 85, "bonus_atk": 16, "bonus_def": 14, "bonus_spd": 4,
			"passive": "Absolute Gold-Sand Shield (+14 DEF & orbiting golden sand rings)",
			"visual_desc": "Kazekage ceremonial crimson mantle and twin shimmering golden-sand barrier rings orbiting his gourd.",
			"narrative": "Defending Sunagakure from the Crimson Moon ritual permanently elevates Gaara's sand mastery.",
			"accent": Color(0.94, 0.78, 0.26), "style": "quake_orbs"
		},
		"CHAR_MADARA": {
			"char_id": "CHAR_MADARA", "req_lv": 26,
			"base_form": "Uchiha Warlord", "evolved_form": "Six-Paths Sage Madara",
			"evolved_scene": "res://assets/characters/evolved/CHAR_MADARA_evo.tscn",
			"bonus_hp": 100, "bonus_atk": 24, "bonus_def": 13, "bonus_spd": 6,
			"passive": "Limbo Sovereignty (White-gold Six-Paths cloak & 6 Truth-Seeking Orbs)",
			"visual_desc": "Luminous white-silver Six-Paths mantle and 6 hovering black Truth-Seeking Orbs behind his armor.",
			"narrative": "Mastering the Rift energy at the Valley of the End unlocks Madara's transcendent Six-Paths form.",
			"accent": Color(0.76, 0.34, 0.98), "style": "hokage_orbs"
		},
		"CHAR_GOKU": {
			"char_id": "CHAR_GOKU", "req_lv": 16,
			"base_form": "Earth's Saiyan", "evolved_form": "Autonomous Ultra Instinct (Silver Sign)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_GOKU_evo.tscn",
			"bonus_hp": 85, "bonus_atk": 20, "bonus_def": 10, "bonus_spd": 9,
			"passive": "Autonomous Reflex (+9 SPD, +20 ATK & permanent silver-blue UI halo/hair glow)",
			"visual_desc": "Silver-white spiked hair crown overlay and serene translucent silver-cyan Ultra Instinct energy ring.",
			"narrative": "Transcending his limits against Omega Cell and the Wano Summit awakens Goku's permanent Ultra Instinct calm.",
			"accent": Color(0.78, 0.90, 1.0), "style": "silver_saiyan"
		},
		"CHAR_VEGETA": {
			"char_id": "CHAR_VEGETA", "req_lv": 18,
			"base_form": "Saiyan Prince", "evolved_form": "Royal Saiyan Sovereign (Ultra Ego)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_VEGETA_evo.tscn",
			"bonus_hp": 80, "bonus_atk": 22, "bonus_def": 11, "bonus_spd": 7,
			"passive": "Destroyer's Pride (+22 ATK & permanent royal crimson-violet Saiyan cape/crown)",
			"visual_desc": "Royal Saiyan crimson cape draped over his battle armor, violet Destroyer ki hair crown, and golden pauldron trim.",
			"narrative": "Refusing to yield to any dimension's tyrant awakens Vegeta's permanent Royal Sovereign form.",
			"accent": Color(0.72, 0.24, 0.98), "style": "emperor_coat"
		},
		"CHAR_GOHAN": {
			"char_id": "CHAR_GOHAN", "req_lv": 20,
			"base_form": "Potential Unleashed", "evolved_form": "Beast Gohan (Crimson Lightning)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_GOHAN_evo.tscn",
			"bonus_hp": 85, "bonus_atk": 23, "bonus_def": 10, "bonus_spd": 8,
			"passive": "Beast Awakening (+23 ATK & tall silver-spiked Beast hair with crimson lightning)",
			"visual_desc": "Towering silver-white spiked Beast hair crest and crackling crimson-violet bio-lightning ring.",
			"narrative": "Standing against Omega Cell on the Cell Games Ring permanently unleashes Gohan's Beast form.",
			"accent": Color(0.96, 0.22, 0.36), "style": "silver_saiyan"
		},
		"CHAR_PICCOLO": {
			"char_id": "CHAR_PICCOLO", "req_lv": 19,
			"base_form": "Namekian Sage", "evolved_form": "Orange Piccolo (Awakened Giant)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_PICCOLO_evo.tscn",
			"bonus_hp": 105, "bonus_atk": 19, "bonus_def": 15, "bonus_spd": 4,
			"passive": "Shenron's Extra Gift (+105 HP, +15 DEF & permanent golden-orange Namekian crest)",
			"visual_desc": "Broadened golden-orange armored shoulder crests, glowing amber Namekian aura ring, and crimson belt emblem.",
			"narrative": "Channeling Namek's ancient resonance permanently unlocks Piccolo's towering Orange Awakening.",
			"accent": Color(1.0, 0.56, 0.12), "style": "orange_piccolo"
		},
		"CHAR_FRIEZA": {
			"char_id": "CHAR_FRIEZA", "req_lv": 22,
			"base_form": "Final Form Emperor", "evolved_form": "Golden Frieza (Emperor Reforged)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_FRIEZA_evo.tscn",
			"bonus_hp": 80, "bonus_atk": 22, "bonus_def": 10, "bonus_spd": 8,
			"passive": "Imperial Gold Radiance (Full gleaming metallic gold bio-armor & royal purple gems)",
			"visual_desc": "Gleaming metallic gold bio-armor material overhaul (also solving pale flat-light readability!) + golden halo.",
			"narrative": "Refusing to be outshone by Cell or Madara, Frieza locks in his gleaming Golden Evolution.",
			"accent": Color(1.0, 0.82, 0.16), "style": "golden_frieza"
		},
		"CHAR_TRUNKS": {
			"char_id": "CHAR_TRUNKS", "req_lv": 17,
			"base_form": "Time Traveler", "evolved_form": "Sword of Hope (SSJ Rage)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_TRUNKS_evo.tscn",
			"bonus_hp": 72, "bonus_atk": 19, "bonus_def": 9, "bonus_spd": 7,
			"passive": "Hope of Tomorrow (Radiant blue-gold Spirit Sword aura & golden hair crest)",
			"visual_desc": "Golden-spiked Saiyan Rage hair crown and luminous cyan-gold Spirit-Sword energy sheath.",
			"narrative": "Protecting the timeline across Marineford and Cell Plateau awakens Trunks' Sword of Hope.",
			"accent": Color(0.28, 0.84, 1.0), "style": "silver_saiyan"
		},
		"CHAR_A18": {
			"char_id": "CHAR_A18", "req_lv": 16,
			"base_form": "Red Ribbon Cyborg", "evolved_form": "Infinite Energy Striker (ToP)",
			"evolved_scene": "res://assets/characters/evolved/CHAR_A18_evo.tscn",
			"bonus_hp": 70, "bonus_atk": 17, "bonus_def": 10, "bonus_spd": 8,
			"passive": "Perpetual Reactor (Cyan infinite-energy wrist gauntlets & shoulder halo)",
			"visual_desc": "Sleek crimson-and-white Tournament striker mantle and glowing cyan infinite-reactor energy rings.",
			"narrative": "Overclocking her infinite energy reactor alongside the Nexus party upgrades Android 18 permanently.",
			"accent": Color(0.22, 0.86, 1.0), "style": "kroom_ring"
		},
	}

static func get_evolution_for(cid: String) -> Dictionary:
	return get_evolutions().get(cid, {})
