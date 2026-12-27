class_name GameDB
extends RefCounted

# ==============================================================================
# CENTRAL STATIC DATABASE (SINGLE SOURCE OF TRUTH)
# All UI screens (Party, Combat, Nakama-Dex, World Map, Quests) read from here.
# ==============================================================================

static func get_attacks() -> Dictionary:
	return {
		# --- ONE PIECE ---
		"ATK_GUM_PISTOL":  {"id": "ATK_GUM_PISTOL",  "name": "Gum-Gum Pistol",       "sp": 0,  "power": 1.20, "target": "SINGLE", "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.12, "unlock_lv": 1,  "desc": "Stretched rubber punch with crisp knockback."},
		"ATK_GUM_GATLING": {"id": "ATK_GUM_GATLING", "name": "Gum-Gum Gatling",      "sp": 24, "power": 1.55, "target": "AOE",    "anim": "attack", "fx": "gatling",   "sfx": "hit",   "crit": 0.14, "unlock_lv": 1,  "desc": "High-speed flurry of fists hitting all foes."},
		"ATK_RED_HAWK":    {"id": "ATK_RED_HAWK",    "name": "Gear 2: Red Hawk",     "sp": 48, "power": 2.40, "target": "SINGLE", "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.22, "unlock_lv": 1,  "desc": "Blazing Gear 2 ignition strike with explosive fire impact."},
		"ATK_BAJRANG":     {"id": "ATK_BAJRANG",     "name": "Gear 5: Bajrang Gun",  "sp": 68, "power": 3.10, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.28, "unlock_lv": 10, "desc": "Colossal Haki-coated fist from the heavens."},

		"ATK_ONI_GIRI":    {"id": "ATK_ONI_GIRI",    "name": "Oni Giri",             "sp": 0,  "power": 1.28, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.18, "unlock_lv": 1,  "desc": "Signature Three-Sword cross slash."},
		"ATK_3000_WORLDS": {"id": "ATK_3000_WORLDS", "name": "Three Thousand Worlds","sp": 30, "power": 2.05, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.24, "unlock_lv": 1,  "desc": "Whirling Santoryu secret technique."},
		"ATK_TATSUMAKI":   {"id": "ATK_TATSUMAKI",   "name": "Dragon Twister",       "sp": 28, "power": 1.60, "target": "AOE",    "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.15, "unlock_lv": 1,  "desc": "Rising dragon vortex slicing all enemies."},
		"ATK_ASHURA":      {"id": "ATK_ASHURA",      "name": "Ashura: Ichibugin",    "sp": 58, "power": 2.75, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.30, "unlock_lv": 10, "desc": "Nine-Sword illusion finisher."},

		"ATK_DIABLE":      {"id": "ATK_DIABLE",      "name": "Diable Jambe: Concassé", "sp": 34, "power": 2.05, "target": "SINGLE", "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.22, "unlock_lv": 1,  "desc": "Superheated blazing spinning heel drop from mid-air."},
		"ATK_SANJI_MOUTON":{"id": "ATK_SANJI_MOUTON","name": "Mouton Shot",            "sp": 0,  "power": 1.22, "target": "SINGLE", "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.16, "unlock_lv": 1,  "desc": "Black Leg rapid-fire spinning kick combination."},
		"ATK_SANJI_PARTY": {"id": "ATK_SANJI_PARTY", "name": "Party Table Kick Course","sp": 22, "power": 1.58, "target": "AOE",    "anim": "attack", "fx": "gatling",   "sfx": "hit",   "crit": 0.16, "unlock_lv": 1,  "desc": "Handstand whirlwind kick sweeping every foe."},
		"ATK_IFRIT_BOEUF": {"id": "ATK_IFRIT_BOEUF", "name": "Ifrit Jambe: Boeuf Burst","sp": 56,"power": 2.75, "target": "SINGLE", "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.28, "unlock_lv": 5,  "desc": "Blue-white plasma flame kick shattering defenses."},

		"ATK_NAMI_GUST":   {"id": "ATK_NAMI_GUST",   "name": "Gust Sword",             "sp": 0,  "power": 1.18, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.14, "unlock_lv": 1,  "desc": "Clima-Tact pressurized wind jet strike."},
		"ATK_NAMI_CYCLONE":{"id": "ATK_NAMI_CYCLONE","name": "Cyclone Tempo",          "sp": 22, "power": 1.56, "target": "AOE",    "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.15, "unlock_lv": 1,  "desc": "Whirling Clima-Tact gale tossing all enemies."},
		"ATK_CLIMA_BOLT":  {"id": "ATK_CLIMA_BOLT",  "name": "Thunderbolt Tempo",      "sp": 30, "power": 1.85, "target": "AOE",    "anim": "attack", "fx": "lightning", "sfx": "zap",   "crit": 0.18, "unlock_lv": 1,  "desc": "Storm cloud lightning strike across all enemies."},
		"ATK_ZEUS_TEMP":   {"id": "ATK_ZEUS_TEMP",   "name": "Zeus Breeze Tempo",      "sp": 54, "power": 2.55, "target": "AOE",    "anim": "attack", "fx": "lightning", "sfx": "zap",   "crit": 0.24, "unlock_lv": 1,  "desc": "Massive thunderbolt discharge from Zeus."},

		"ATK_SHANKS_GRYPHON":{"id":"ATK_SHANKS_GRYPHON","name":"Gryphon Cleave",       "sp": 0,  "power": 1.32, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.20, "unlock_lv": 1,  "desc": "Haki-infused saber slash with Gryphon."},
		"ATK_SHANKS_HAKI": {"id": "ATK_SHANKS_HAKI", "name": "Conqueror's Haki Burst", "sp": 28, "power": 1.85, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.20, "unlock_lv": 1,  "desc": "Crimson Haoshoku shockwave overwhelming all foes."},
		"ATK_SHANKS_CRIMSON":{"id":"ATK_SHANKS_CRIMSON","name":"Red Hair Flash",       "sp": 40, "power": 2.35, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.26, "unlock_lv": 1,  "desc": "Instantaneous Emperor dash-through cleave."},
		"ATK_DIVINE_DEP":  {"id": "ATK_DIVINE_DEP",  "name": "Divine Departure",       "sp": 58, "power": 2.90, "target": "AOE",    "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.28, "unlock_lv": 1,  "desc": "Conqueror's Haki shockwave slash."},

		"ATK_WB_NAGINATA": {"id": "ATK_WB_NAGINATA", "name": "Murakumogiri Sweep",     "sp": 0,  "power": 1.34, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.16, "unlock_lv": 1,  "desc": "Colossal supreme-grade bisento cleave."},
		"ATK_WB_AIRCRACK": {"id": "ATK_WB_AIRCRACK", "name": "Air-Crack Quake Punch",  "sp": 28, "power": 1.95, "target": "SINGLE", "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.20, "unlock_lv": 1,  "desc": "Tremor-Tremor fist shattering the atmosphere."},
		"ATK_WB_HELM":     {"id": "ATK_WB_HELM",     "name": "Helm Splitter Quake",    "sp": 42, "power": 2.35, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.20, "unlock_lv": 1,  "desc": "Downward bisento slam unleashing ground tremors."},
		"ATK_GURA_QUAKE":  {"id": "ATK_GURA_QUAKE",  "name": "Seaquake Shatter",       "sp": 58, "power": 2.90, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.22, "unlock_lv": 1,  "desc": "Cracks the air itself with Tremor-Tremor shockwaves."},

		"ATK_LAW_AMPUTATE":{"id": "ATK_LAW_AMPUTATE","name": "Kikoku: Amputate",       "sp": 0,  "power": 1.26, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.18, "unlock_lv": 1,  "desc": "Precision Ope-Ope spatial nodachi slice."},
		"ATK_LAW_SHAMBLES":{"id": "ATK_LAW_SHAMBLES","name": "ROOM: Tact & Shambles",  "sp": 26, "power": 1.75, "target": "AOE",    "anim": "attack", "fx": "chidori",   "sfx": "zap",   "crit": 0.18, "unlock_lv": 1,  "desc": "Spatial ROOM swap dropping boulders onto enemies."},
		"ATK_LAW_INJECTION":{"id":"ATK_LAW_INJECTION","name":"Injection Shot",         "sp": 36, "power": 2.15, "target": "SINGLE", "anim": "attack", "fx": "chidori",   "sfx": "zap",   "crit": 0.24, "unlock_lv": 1,  "desc": "Focused Ope-Ope lunge piercing straight through guards."},
		"ATK_ROOM_SHAM":   {"id": "ATK_ROOM_SHAM",   "name": "ROOM: Gamma Knife",      "sp": 52, "power": 2.65, "target": "SINGLE", "anim": "attack", "fx": "chidori",   "sfx": "zap",   "crit": 0.26, "unlock_lv": 1,  "desc": "Surgical Ope-Ope energy blade."},

		# --- NARUTO ---
		"ATK_TAIJUTSU":    {"id": "ATK_TAIJUTSU",    "name": "Uzumaki Barrage",        "sp": 0,  "power": 1.18, "target": "SINGLE", "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.12, "unlock_lv": 1,  "desc": "Acrobatic Konoha taijutsu combo."},
		"ATK_CLONES":      {"id": "ATK_CLONES",      "name": "Shadow Clone Jutsu",     "sp": 26, "power": 1.72, "target": "AOE",    "anim": "attack", "fx": "clones",    "sfx": "hit",   "crit": 0.16, "unlock_lv": 1,  "desc": "Summons 6 3D shadow clones to rush the enemy."},
		"ATK_RASENGAN":    {"id": "ATK_RASENGAN",    "name": "Rasengan",               "sp": 34, "power": 2.15, "target": "SINGLE", "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.20, "unlock_lv": 1,  "desc": "Spinning chakra sphere slamming into the target."},
		"ATK_RASENSHUR":   {"id": "ATK_RASENSHUR",   "name": "Wind: Rasenshuriken",    "sp": 56, "power": 2.75, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.26, "unlock_lv": 10, "desc": "S-rank Wind Style chakra shuriken vortex."},

		"ATK_KUNAI":       {"id": "ATK_KUNAI",       "name": "Kunai Flurry",           "sp": 0,  "power": 1.22, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.15, "unlock_lv": 1,  "desc": "Rapid tactical kunai strike."},
		"ATK_CHIDORI":     {"id": "ATK_CHIDORI",     "name": "Chidori",                "sp": 28, "power": 1.95, "target": "SINGLE", "anim": "attack", "fx": "chidori",   "sfx": "zap",   "crit": 0.22, "unlock_lv": 1,  "desc": "High-speed lightning thrust with thousand-bird crackle."},
		"ATK_RAIKIRI":     {"id": "ATK_RAIKIRI",     "name": "Lightning Blade",        "sp": 42, "power": 2.35, "target": "SINGLE", "anim": "attack", "fx": "chidori",   "sfx": "zap",   "crit": 0.26, "unlock_lv": 1,  "desc": "Perfected S-rank Raikiri piercing defenses."},
		"ATK_KAMUI":       {"id": "ATK_KAMUI",       "name": "Kamui Vortex",           "sp": 56, "power": 2.65, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.22, "unlock_lv": 10, "desc": "Mangekyo Sharingan space-time distortion."},

		"ATK_KUSANAGI":    {"id": "ATK_KUSANAGI",    "name": "Kusanagi Slash",         "sp": 0,  "power": 1.25, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.16, "unlock_lv": 1,  "desc": "Sharingan-guided blade combo."},
		"ATK_INDRA_ARROW": {"id": "ATK_INDRA_ARROW", "name": "Susanoo Indra Arrow",    "sp": 58, "power": 2.72, "target": "SINGLE", "anim": "attack", "fx": "lightning", "sfx": "zap",   "crit": 0.28, "unlock_lv": 1,  "desc": "Lightning arrow loosed from Susanoo."},

		"ATK_SAKURA_PALM": {"id": "ATK_SAKURA_PALM", "name": "Chakra Palm Strike",     "sp": 0,  "power": 1.22, "target": "SINGLE", "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.15, "unlock_lv": 1,  "desc": "Focused chakra-enhanced kunoichi strike."},
		"ATK_CHERRY_SMASH":{"id": "ATK_CHERRY_SMASH","name": "Cherry Blossom Impact",  "sp": 24, "power": 1.85, "target": "AOE",    "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.18, "unlock_lv": 1,  "desc": "Chakra-enhanced ground-shattering punch."},
		"ATK_SAKURA_CRATER":{"id":"ATK_SAKURA_CRATER","name":"Heavenly Kick of Pain",  "sp": 36, "power": 2.20, "target": "AOE",    "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.20, "unlock_lv": 1,  "desc": "Crushing aerial heel drop cracking the battlefield."},
		"ATK_SAKURA_BYAKUGO":{"id":"ATK_SAKURA_BYAKUGO","name":"Hundred Healings Smash","sp":52, "power": 2.65, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.24, "unlock_lv": 1,  "desc": "Byakugo seal unleashed in a pink chakra shockwave."},

		"ATK_ITACHI_CROW": {"id": "ATK_ITACHI_CROW", "name": "Crow Shuriken Barrage",  "sp": 0,  "power": 1.26, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.18, "unlock_lv": 1,  "desc": "Uchiha shuriken weave masked by phantom crows."},
		"ATK_ITACHI_FIRE": {"id": "ATK_ITACHI_FIRE", "name": "Fire Style: Great Fireball","sp":26,"power":1.80, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.18, "unlock_lv": 1,  "desc": "Blazing Uchiha fireball scorching the enemy line."},
		"ATK_ITACHI_TSUKU":{"id": "ATK_ITACHI_TSUKU","name": "Tsukuyomi",              "sp": 42, "power": 2.35, "target": "SINGLE", "anim": "attack", "fx": "chidori",   "sfx": "zap",   "crit": 0.26, "unlock_lv": 1,  "desc": "Crimson Mangekyo genjutsu shattering the target's mind."},
		"ATK_AMATERASU":   {"id": "ATK_AMATERASU",   "name": "Amaterasu Flames",       "sp": 54, "power": 2.70, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.24, "unlock_lv": 1,  "desc": "Inextinguishable black Mangekyo flames."},

		"ATK_GAARA_SHUR":  {"id": "ATK_GAARA_SHUR",  "name": "Sand Shuriken",          "sp": 0,  "power": 1.20, "target": "SINGLE", "anim": "attack", "fx": "gatling",   "sfx": "hit",   "crit": 0.14, "unlock_lv": 1,  "desc": "Compressed desert sand blades hurled at high speed."},
		"ATK_GAARA_WAVE":  {"id": "ATK_GAARA_WAVE",  "name": "Desert Wave",            "sp": 24, "power": 1.72, "target": "AOE",    "anim": "attack", "fx": "gatling",   "sfx": "hit",   "crit": 0.15, "unlock_lv": 1,  "desc": "Surging wall of Sunagakure sand sweeping all foes."},
		"ATK_SAND_COFFIN": {"id": "ATK_SAND_COFFIN", "name": "Sand Burial",            "sp": 36, "power": 2.15, "target": "AOE",    "anim": "attack", "fx": "gatling",   "sfx": "hit",   "crit": 0.18, "unlock_lv": 1,  "desc": "Crushing desert sand tsunami."},
		"ATK_GAARA_SPEAR": {"id": "ATK_GAARA_SPEAR", "name": "Shukaku Sand Spear",     "sp": 54, "power": 2.65, "target": "SINGLE", "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.24, "unlock_lv": 1,  "desc": "Hyper-compressed sand lance piercing any defense."},

		"ATK_MADARA_GUNBAI":{"id":"ATK_MADARA_GUNBAI","name":"Gunbai War Fan Strike",  "sp": 0,  "power": 1.32, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.18, "unlock_lv": 1,  "desc": "Heavy Uchiha war-fan counter shockwave."},
		"ATK_MADARA_FLAME":{"id": "ATK_MADARA_FLAME","name": "Majestic Destroyer Flame","sp":30, "power": 2.05, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.20, "unlock_lv": 1,  "desc": "Colossal ocean of Uchiha Fire Release."},
		"ATK_MADARA_SUSAN":{"id": "ATK_MADARA_SUSAN","name": "Susanoo: Yasaka Blades", "sp": 46, "power": 2.50, "target": "AOE",    "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.24, "unlock_lv": 1,  "desc": "Perfect Susanoo twin-blade shockwave cleave."},
		"ATK_METEOR_DROP": {"id": "ATK_METEOR_DROP", "name": "Tengai Shinsei",         "sp": 64, "power": 2.95, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.26, "unlock_lv": 1,  "desc": "Summons a colossal meteor from the sky."},

		# --- DRAGON BALL Z ---
		"ATK_METEOR":      {"id": "ATK_METEOR",      "name": "Meteor Smash",           "sp": 0,  "power": 1.25, "target": "SINGLE", "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.14, "unlock_lv": 1,  "desc": "High-speed Saiyan martial arts rush."},
		"ATK_KAIOKEN":     {"id": "ATK_KAIOKEN",     "name": "Kaioken Assault",        "sp": 24, "power": 1.85, "target": "SINGLE", "anim": "attack", "fx": "gatling",   "sfx": "hit",   "crit": 0.22, "unlock_lv": 1,  "desc": "Crimson Kaioken burst combo."},
		"ATK_KAMEHAMEHA":  {"id": "ATK_KAMEHAMEHA",  "name": "Kamehameha",             "sp": 34, "power": 2.25, "target": "SINGLE", "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.22, "unlock_lv": 1,  "desc": "Iconic Turtle School blue Ki energy beam!"},
		"ATK_SPIRIT_BOMB": {"id": "ATK_SPIRIT_BOMB", "name": "Super Spirit Bomb",      "sp": 62, "power": 2.95, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.28, "unlock_lv": 10, "desc": "Gathers energy from all worlds into a mega-sphere!"},

		"ATK_VEG_PRIDE":   {"id": "ATK_VEG_PRIDE",   "name": "Saiyan Pride Combo",     "sp": 0,  "power": 1.28, "target": "SINGLE", "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.16, "unlock_lv": 1,  "desc": "Relentless royal Saiyan knee-and-elbow rush."},
		"ATK_GALICK_GUN":  {"id": "ATK_GALICK_GUN",  "name": "Galick Gun",             "sp": 30, "power": 2.10, "target": "SINGLE", "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.20, "unlock_lv": 1,  "desc": "Royal Saiyan purple energy wave."},
		"ATK_VEG_BIGBANG": {"id": "ATK_VEG_BIGBANG", "name": "Big Bang Attack",        "sp": 42, "power": 2.40, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.24, "unlock_lv": 1,  "desc": "Condenses azure Ki into an explosive palm sphere."},
		"ATK_FINAL_FLASH": {"id": "ATK_FINAL_FLASH", "name": "Final Flash",            "sp": 60, "power": 2.85, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.28, "unlock_lv": 1,  "desc": "Blinding golden beam of pure Saiyan pride."},

		"ATK_GOHAN_RUSH":  {"id": "ATK_GOHAN_RUSH",  "name": "Potential Unleashed Rush","sp": 0, "power": 1.26, "target": "SINGLE", "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.16, "unlock_lv": 1,  "desc": "Fierce hybrid Saiyan blitz combo."},
		"ATK_GOHAN_MASENKO":{"id":"ATK_GOHAN_MASENKO","name":"Masenko",                "sp": 26, "power": 1.90, "target": "SINGLE", "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.20, "unlock_lv": 1,  "desc": "Golden forehead Ki wave taught by Piccolo."},
		"ATK_MASENKO":     {"id": "ATK_MASENKO",     "name": "Father-Son Kamehameha",  "sp": 56, "power": 2.75, "target": "SINGLE", "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.26, "unlock_lv": 1,  "desc": "Unleashed hidden potential energy wave."},

		"ATK_PIC_MYSTIC":  {"id": "ATK_PIC_MYSTIC",  "name": "Namekian Mystic Strike", "sp": 0,  "power": 1.24, "target": "SINGLE", "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.15, "unlock_lv": 1,  "desc": "Extended-range Namekian martial arts strike."},
		"ATK_PIC_HELLZONE":{"id": "ATK_PIC_HELLZONE","name": "Hellzone Grenade",       "sp": 28, "power": 1.85, "target": "AOE",    "anim": "attack", "fx": "gatling",   "sfx": "beam",  "crit": 0.18, "unlock_lv": 1,  "desc": "Converging sphere of hovering golden Ki orbs."},
		"ATK_PIC_LIGHTGREN":{"id":"ATK_PIC_LIGHTGREN","name":"Light Grenade",          "sp": 40, "power": 2.25, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.22, "unlock_lv": 1,  "desc": "Concentrated Namekian golden-green Ki explosion."},
		"ATK_SPEC_BEAM":   {"id": "ATK_SPEC_BEAM",   "name": "Special Beam Cannon",    "sp": 52, "power": 2.65, "target": "SINGLE", "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.28, "unlock_lv": 1,  "desc": "Spiral piercing beam focusing all Ki at two fingers."},

		"ATK_FRI_TAIL":    {"id": "ATK_FRI_TAIL",    "name": "Emperor Tail Whip",      "sp": 0,  "power": 1.28, "target": "SINGLE", "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.16, "unlock_lv": 1,  "desc": "Cruel high-speed tail lash and strike rush."},
		"ATK_DEATH_BEAM":  {"id": "ATK_DEATH_BEAM",  "name": "Emperor Death Beam",     "sp": 28, "power": 1.95, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.24, "unlock_lv": 1,  "desc": "Rapid crimson-violet energy rays."},
		"ATK_FRI_SAUCER":  {"id": "ATK_FRI_SAUCER",  "name": "Death Saucer",           "sp": 40, "power": 2.35, "target": "AOE",    "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.24, "unlock_lv": 1,  "desc": "Twin homing crimson-violet energy discs."},
		"ATK_FRI_SUPERNOVA":{"id":"ATK_FRI_SUPERNOVA","name":"Supernova Death Ball",   "sp": 60, "power": 2.85, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.28, "unlock_lv": 1,  "desc": "Planet-shattering crimson star dropped from above."},

		"ATK_TRK_SHINING": {"id": "ATK_TRK_SHINING", "name": "Shining Sword Slash",    "sp": 0,  "power": 1.28, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.18, "unlock_lv": 1,  "desc": "Blinding Future Sword multi-slash combo."},
		"ATK_TRK_BUSTER":  {"id": "ATK_TRK_BUSTER",  "name": "Finish Buster",          "sp": 26, "power": 1.85, "target": "SINGLE", "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.20, "unlock_lv": 1,  "desc": "Overhead golden Ki sphere hurled at high velocity."},
		"ATK_BURNING_ATK": {"id": "ATK_BURNING_ATK", "name": "Burning Attack",         "sp": 36, "power": 2.20, "target": "AOE",    "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.22, "unlock_lv": 1,  "desc": "Sword slash into rapid Ki blast sphere."},
		"ATK_TRK_HEATDOME":{"id": "ATK_TRK_HEATDOME","name": "Heat Dome Attack",       "sp": 56, "power": 2.75, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.26, "unlock_lv": 1,  "desc": "Towering golden Super Saiyan dome eruption."},

		"ATK_A18_COMBO":   {"id": "ATK_A18_COMBO",   "name": "Infinite Reactor Combo", "sp": 0,  "power": 1.24, "target": "SINGLE", "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.16, "unlock_lv": 1,  "desc": "Relentless infinite-energy kick and elbow rush."},
		"ATK_POWER_BLITZ": {"id": "ATK_POWER_BLITZ", "name": "Infinity Power Blitz",   "sp": 26, "power": 1.85, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.18, "unlock_lv": 1,  "desc": "Infinite-reactor cyan energy barrage."},
		"ATK_A18_SADISTIC":{"id": "ATK_A18_SADISTIC","name": "Sadistic Dance",         "sp": 38, "power": 2.25, "target": "SINGLE", "anim": "attack", "fx": "gatling",   "sfx": "hit",   "crit": 0.22, "unlock_lv": 1,  "desc": "Acrobatic high-speed android martial assault."},
		"ATK_A18_ACCEL":   {"id": "ATK_A18_ACCEL",   "name": "Accel Dance Barrage",    "sp": 54, "power": 2.65, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.24, "unlock_lv": 1,  "desc": "Full-output infinite-energy storm volley."},

		# --- BLEACH SIGNATURE ATTACKS (25: 5 PLAYABLE HEROES x 4 CORE + 5 TRANSFORM BONUS) ---
		"ATK_ZANGETSU_CLEAVE":  {"id": "ATK_ZANGETSU_CLEAVE",  "name": "Zangetsu Heavy Cleave",   "sp": 0,  "power": 1.28, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.18, "unlock_lv": 1,  "desc": "Fierce two-handed slash with the massive Zangetsu blade."},
		"ATK_GETSUGA_TENSHO":   {"id": "ATK_GETSUGA_TENSHO",   "name": "Getsuga Tensho",          "sp": 28, "power": 2.00, "target": "SINGLE", "anim": "attack", "fx": "beam",      "sfx": "slash", "crit": 0.22, "unlock_lv": 1,  "desc": "Compressed crescent wave of azure spiritual energy."},
		"ATK_BANKAI_FLASH":     {"id": "ATK_BANKAI_FLASH",     "name": "Tensa Zangetsu Flash",    "sp": 40, "power": 2.35, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.26, "unlock_lv": 1,  "desc": "Blinding flash-step multi-slash of hyper-compressed Bankai speed."},
		"ATK_BLACK_GETSUGA":    {"id": "ATK_BLACK_GETSUGA",    "name": "Black Getsuga Tensho",    "sp": 58, "power": 2.85, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.28, "unlock_lv": 1,  "desc": "Jet-black crimson-rimmed crescent devouring all foes."},
		"ATK_MUGETSU":          {"id": "ATK_MUGETSU",          "name": "Final Getsuga: Mugetsu",  "sp": 65, "power": 3.20, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.34, "unlock_lv": 1,  "desc": "Pitch-black veil of transcendent reiatsu severing the sky."},

		"ATK_KYOKA_SLASH":      {"id": "ATK_KYOKA_SLASH",      "name": "Kyoka Suigetsu Cut",      "sp": 0,  "power": 1.26, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.20, "unlock_lv": 1,  "desc": "Effortless blade strike from an impossible illusory angle."},
		"ATK_SHATTER_ILLUSION": {"id": "ATK_SHATTER_ILLUSION", "name": "Shatter, Kyoka Suigetsu", "sp": 28, "power": 1.95, "target": "AOE",    "anim": "attack", "fx": "zap",       "sfx": "slash", "crit": 0.24, "unlock_lv": 1,  "desc": "Complete Hypnosis shatters every foe's senses in unison."},
		"ATK_RAIKOHU":          {"id": "ATK_RAIKOHU",          "name": "Hado #63: Raikoho",       "sp": 42, "power": 2.35, "target": "SINGLE", "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.22, "unlock_lv": 1,  "desc": "Massive pillar of incandescent golden-violet Kido lightning."},
		"ATK_KUROHITSUGI":      {"id": "ATK_KUROHITSUGI",      "name": "Hado #90: Kurohitsugi",   "sp": 60, "power": 2.90, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.28, "unlock_lv": 1,  "desc": "Gravity-warping Black Coffin of torrential spiritual spears."},
		"ATK_FRAGOR":           {"id": "ATK_FRAGOR",           "name": "Hogyoku Fragor",          "sp": 65, "power": 3.15, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.32, "unlock_lv": 1,  "desc": "Transcendent violet sphere detonation unleashed by the Hogyoku."},

		"ATK_PANTERA_CLAW":     {"id": "ATK_PANTERA_CLAW",     "name": "Pantera Savage Slash",    "sp": 0,  "power": 1.28, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.18, "unlock_lv": 1,  "desc": "Ferocious Espada #6 rush tearing through enemy guards."},
		"ATK_CERO_BARRAGE":     {"id": "ATK_CERO_BARRAGE",     "name": "Azure Cero Volley",       "sp": 26, "power": 1.90, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.20, "unlock_lv": 1,  "desc": "Rapid-fire cobalt Hollow energy blasts from both palms."},
		"ATK_GARRA_PANTERA":    {"id": "ATK_GARRA_PANTERA",    "name": "Garra de la Pantera",     "sp": 40, "power": 2.35, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.24, "unlock_lv": 1,  "desc": "Explosive supersonic dart-claws fired in a feral spin."},
		"ATK_GRAN_REY_CERO":    {"id": "ATK_GRAN_REY_CERO",    "name": "Gran Rey Cero",           "sp": 58, "power": 2.85, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.28, "unlock_lv": 1,  "desc": "Space-distorting royal blue Cero forbidden beneath Las Noches."},
		"ATK_DESGARRON":        {"id": "ATK_DESGARRON",        "name": "Desgarron",               "sp": 62, "power": 3.10, "target": "AOE",    "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.32, "unlock_lv": 1,  "desc": "Ten colossal glowing azure energy claws rending the battlefield."},

		"ATK_NAKE_BENIHIME":       {"id": "ATK_NAKE_BENIHIME",       "name": "Awaken, Benihime",        "sp": 0,  "power": 1.24, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.18, "unlock_lv": 1,  "desc": "Crisp crimson cane-sword slash fired with tactical precision."},
		"ATK_CHIGASUMI_SHIELD":    {"id": "ATK_CHIGASUMI_SHIELD",    "name": "Chigasumi no Tate",       "sp": 24, "power": 1.85, "target": "SINGLE", "anim": "attack", "fx": "zap",       "sfx": "slash", "crit": 0.20, "unlock_lv": 1,  "desc": "Crimson hexagonal blood-mist barrier counter-wave."},
		"ATK_KAMISORI_BENIHIME":   {"id": "ATK_KAMISORI_BENIHIME",   "name": "Kamisori Benihime",       "sp": 38, "power": 2.30, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.24, "unlock_lv": 1,  "desc": "Razor-thin crimson energy arc slicing cleanly through armor."},
		"ATK_SHIBARI_BENIHIME":    {"id": "ATK_SHIBARI_BENIHIME",    "name": "Shibari & Hiasobi",       "sp": 56, "power": 2.75, "target": "AOE",    "anim": "attack", "fx": "beam",      "sfx": "beam",  "crit": 0.26, "unlock_lv": 1,  "desc": "Crimson energy net binding all foes before detonating fire orbs."},
		"ATK_BENIHIME_RECONSTRUCT":{"id": "ATK_BENIHIME_RECONSTRUCT","name": "Kannonbiraki Benihime",   "sp": 62, "power": 3.05, "target": "AOE",    "anim": "attack", "fx": "zap",       "sfx": "beam",  "crit": 0.30, "unlock_lv": 1,  "desc": "Bankai restructuring field tearing open every enemy defense."},

		"ATK_ZARAKI_CLEAVE":    {"id": "ATK_ZARAKI_CLEAVE",    "name": "Zaraki Brutal Cleave",    "sp": 0,  "power": 1.32, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.20, "unlock_lv": 1,  "desc": "Overwhelming one-handed swing with a jagged battle-worn blade."},
		"ATK_BATTLE_FRENZY":    {"id": "ATK_BATTLE_FRENZY",    "name": "11th Division Frenzy",    "sp": 26, "power": 1.95, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.22, "unlock_lv": 1,  "desc": "Relentless whirlwind of raw sword force and bloodlust."},
		"ATK_REIATSU_CRUSH":    {"id": "ATK_REIATSU_CRUSH",    "name": "Golden Reiatsu Crush",    "sp": 40, "power": 2.40, "target": "AOE",    "anim": "attack", "fx": "punch",     "sfx": "hit",   "crit": 0.24, "unlock_lv": 1,  "desc": "Crushing golden skull spiritual pressure shattering the ground."},
		"ATK_KENDO_TWO_HAND":   {"id": "ATK_KENDO_TWO_HAND",   "name": "Ryodan (Two-Hand Kendo)", "sp": 56, "power": 2.95, "target": "SINGLE", "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.30, "unlock_lv": 1,  "desc": "Devastating two-handed downward stroke splitting stone and steel."},
		"ATK_NOZARASHI_CLEAVE": {"id": "ATK_NOZARASHI_CLEAVE", "name": "Drink, Nozarashi!",       "sp": 64, "power": 3.25, "target": "AOE",    "anim": "attack", "fx": "slash",     "sfx": "slash", "crit": 0.34, "unlock_lv": 1,  "desc": "Colossal cleaver release capable of splitting meteors in half."}
	}

static func get_characters() -> Array:
	# Complete 21-character roster (7 One Piece, 7 Naruto, 7 Dragon Ball Z)
	# Priority 5 (Luffy, Zoro, Naruto, Kakashi, Goku) + Nami/Sasuke/Vegeta/A18/Itachi/Frieza use dedicated GLB models.
	# Remaining characters are clearly marked has_custom_model=false (integration-ready styled placeholders).
	return [
		# ==================== ONE PIECE (7) ====================
		{
			"id": "CHAR_LUFFY", "name": "Monkey D. Luffy", "title": "Future Pirate King", "franchise": "One Piece",
			"role": "Striker", "element": "Gomu / Haki", "model": "hero_luffy", "has_custom_model": true, "priority": true,
			"base_hp": 220, "base_atk": 34, "base_def": 16, "base_spd": 88,
			"growth_hp": 14.0, "growth_atk": 2.6, "growth_def": 1.3, "growth_spd": 1.1,
			"color": Color(0.95, 0.20, 0.22),
			"attacks": ["ATK_GUM_PISTOL", "ATK_GUM_GATLING", "ATK_RED_HAWK", "ATK_BAJRANG"],
			"transforms": [
				{"id": "TF_GEAR2", "name": "Gear 2", "unlock_lv": 1, "sp_cost": 35, "atk_mult": 1.32, "spd_mult": 1.30, "aura": Color(1.0, 0.34, 0.18), "bonus_atk": "ATK_RED_HAWK"},
				{"id": "TF_GEAR5", "name": "Gear 5 (Nika)", "unlock_lv": 10, "sp_cost": 55, "atk_mult": 1.55, "spd_mult": 1.45, "aura": Color(1.0, 0.96, 0.85), "bonus_atk": "ATK_BAJRANG"}
			],
			"bio": "Captain of the Straw Hat Pirates who ate the Gomu Gomu no Mi. Fiercely loyal to his nakama across every dimension.",
			"recruit_hint": "Starter Captain (Recruited from start)"
		},
		{
			"id": "CHAR_ZORO", "name": "Roronoa Zoro", "title": "Pirate Hunter (Santoryu)", "franchise": "One Piece",
			"role": "Swordsman", "element": "Steel / Wind", "model": "hero_zoro", "has_custom_model": true, "priority": true,
			"base_hp": 235, "base_atk": 40, "base_def": 18, "base_spd": 84,
			"growth_hp": 15.0, "growth_atk": 3.0, "growth_def": 1.4, "growth_spd": 1.0,
			"color": Color(0.14, 0.78, 0.36),
			"attacks": ["ATK_ONI_GIRI", "ATK_TATSUMAKI", "ATK_3000_WORLDS", "ATK_ASHURA"],
			"transforms": [
				{"id": "TF_ASHURA", "name": "Nine-Sword Ashura", "unlock_lv": 1, "sp_cost": 40, "atk_mult": 1.40, "spd_mult": 1.22, "aura": Color(0.24, 0.96, 0.48), "bonus_atk": "ATK_ASHURA"}
			],
			"bio": "Master of Three-Sword Style and first mate of the Straw Hats. Vows to become the world's greatest swordsman.",
			"recruit_hint": "Complete 'East Blue: Buggy's Raid' in Arlong Park"
		},
		{
			"id": "CHAR_SANJI", "name": "Vinsmoke Sanji", "title": "Black Leg Cook", "franchise": "One Piece",
			"role": "Speedster", "element": "Fire", "model": "res://assets/characters/anu_v10_rigged/scenes/Sanji.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 205, "base_atk": 37, "base_def": 16, "base_spd": 96,
			"growth_hp": 13.0, "growth_atk": 2.7, "growth_def": 1.2, "growth_spd": 1.4,
			"color": Color(0.98, 0.78, 0.16),
			"attacks": ["ATK_SANJI_MOUTON", "ATK_SANJI_PARTY", "ATK_DIABLE", "ATK_IFRIT_BOEUF"],
			"transforms": [
				{"id": "TF_IFRIT", "name": "Ifrit Jambe", "unlock_lv": 5, "sp_cost": 40, "atk_mult": 1.38, "spd_mult": 1.35, "aura": Color(0.32, 0.72, 1.0), "bonus_atk": "ATK_IFRIT_BOEUF"}
			],
			"bio": "Straw Hat chef searching for the All Blue. Fights exclusively with blazing kicks to protect his hands for cooking.",
			"recruit_hint": "Complete the Ichiraku Ramen / Cooking Challenge in Konoha"
		},
		{
			"id": "CHAR_NAMI", "name": "Nami", "title": "Cat Burglar & Navigator", "franchise": "One Piece",
			"role": "Tactician", "element": "Lightning", "model": "res://assets/characters/anu_v10_rigged/scenes/Nami.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 185, "base_atk": 33, "base_def": 14, "base_spd": 92,
			"growth_hp": 11.5, "growth_atk": 2.5, "growth_def": 1.1, "growth_spd": 1.3,
			"color": Color(0.98, 0.56, 0.14),
			"attacks": ["ATK_NAMI_GUST", "ATK_NAMI_CYCLONE", "ATK_CLIMA_BOLT", "ATK_ZEUS_TEMP"],
			"transforms": [],
			"bio": "Brilliant navigator who commands storms and lightning through her Clima-Tact.",
			"recruit_hint": "Defeat Arlong in Arlong Park Climax"
		},
		{
			"id": "CHAR_SHANKS", "name": "Red-Haired Shanks", "title": "Emperor of the Sea", "franchise": "One Piece",
			"role": "Emperor", "element": "Conqueror Haki", "model": "res://assets/characters/anu_v10_rigged/scenes/Shanks.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 265, "base_atk": 46, "base_def": 21, "base_spd": 94,
			"growth_hp": 16.0, "growth_atk": 3.2, "growth_def": 1.6, "growth_spd": 1.3,
			"color": Color(0.84, 0.14, 0.18),
			"attacks": ["ATK_SHANKS_GRYPHON", "ATK_SHANKS_HAKI", "ATK_SHANKS_CRIMSON", "ATK_DIVINE_DEP"],
			"transforms": [],
			"bio": "Captain of the Red Hair Pirates and the Yonko who entrusted his straw hat to Luffy.",
			"recruit_hint": "Complete the Nexus Crossover Finale"
		},
		{
			"id": "CHAR_WHITEBEARD", "name": "Edward Newgate (Whitebeard)", "title": "Strongest Man in the World", "franchise": "One Piece",
			"role": "Juggernaut", "element": "Quake", "model": "res://assets/characters/anu_v10_rigged/scenes/Whitebeard.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 310, "base_atk": 48, "base_def": 24, "base_spd": 72,
			"growth_hp": 19.0, "growth_atk": 3.3, "growth_def": 1.8, "growth_spd": 0.8,
			"color": Color(0.88, 0.90, 0.96),
			"attacks": ["ATK_WB_NAGINATA", "ATK_WB_AIRCRACK", "ATK_WB_HELM", "ATK_GURA_QUAKE"],
			"transforms": [],
			"bio": "Legendary Yonko wielding the Gura Gura no Mi who cherished his crew as family.",
			"recruit_hint": "Collect all 7 Dragon Balls & make Shenron's Wish"
		},
		{
			"id": "CHAR_LAW", "name": "Trafalgar D. Water Law", "title": "Surgeon of Death", "franchise": "One Piece",
			"role": "Tactician", "element": "Ope-Ope", "model": "res://assets/characters/anu_v10_rigged/scenes/Trafalgar_Law.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 215, "base_atk": 39, "base_def": 17, "base_spd": 91,
			"growth_hp": 13.0, "growth_atk": 2.8, "growth_def": 1.3, "growth_spd": 1.2,
			"color": Color(0.96, 0.82, 0.22),
			"attacks": ["ATK_LAW_AMPUTATE", "ATK_LAW_SHAMBLES", "ATK_LAW_INJECTION", "ATK_ROOM_SHAM"],
			"transforms": [],
			"bio": "Captain of the Heart Pirates and master of the Ope Ope no Mi spatial ROOM.",
			"recruit_hint": "Complete the Grand Line Anime Quiz in The Nexus"
		},

		# ==================== NARUTO (7) ====================
		{
			"id": "CHAR_NARUTO", "name": "Naruto Uzumaki", "title": "Hero of the Hidden Leaf", "franchise": "Naruto",
			"role": "All-Rounder", "element": "Wind / Chakra", "model": "hero_naruto", "has_custom_model": true, "priority": true,
			"base_hp": 225, "base_atk": 36, "base_def": 16, "base_spd": 90,
			"growth_hp": 14.5, "growth_atk": 2.7, "growth_def": 1.3, "growth_spd": 1.2,
			"color": Color(0.98, 0.50, 0.08),
			"attacks": ["ATK_TAIJUTSU", "ATK_CLONES", "ATK_RASENGAN", "ATK_RASENSHUR"],
			"transforms": [
				{"id": "TF_SAGE", "name": "Sage Mode", "unlock_lv": 1, "sp_cost": 35, "atk_mult": 1.35, "spd_mult": 1.25, "aura": Color(1.0, 0.62, 0.10), "bonus_atk": "ATK_RASENSHUR"},
				{"id": "TF_KCM", "name": "Kurama Chakra Mode", "unlock_lv": 10, "sp_cost": 55, "atk_mult": 1.55, "spd_mult": 1.45, "aura": Color(1.0, 0.86, 0.16), "bonus_atk": "ATK_RASENSHUR"}
			],
			"bio": "Konoha shinobi who never goes back on his word. Masters Shadow Clones, Rasengan, and Kurama's chakra.",
			"recruit_hint": "Pass Kakashi's Bell Test in Konoha Training Grounds"
		},
		{
			"id": "CHAR_SASUKE", "name": "Sasuke Uchiha", "title": "Shadow Hokage Prodigy", "franchise": "Naruto",
			"role": "Assassin", "element": "Lightning / Fire", "model": "res://assets/characters/anu_v10_rigged/scenes/Sasuke.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 210, "base_atk": 42, "base_def": 16, "base_spd": 96,
			"growth_hp": 13.0, "growth_atk": 3.1, "growth_def": 1.2, "growth_spd": 1.4,
			"color": Color(0.52, 0.28, 0.94),
			"attacks": ["ATK_KUSANAGI", "ATK_CHIDORI", "ATK_AMATERASU", "ATK_INDRA_ARROW"],
			"transforms": [
				{"id": "TF_SUSANOO", "name": "Susanoo Awakening", "unlock_lv": 5, "sp_cost": 45, "atk_mult": 1.42, "spd_mult": 1.25, "aura": Color(0.62, 0.28, 1.0), "bonus_atk": "ATK_INDRA_ARROW"}
			],
			"bio": "Uchiha prodigy wielding the Sharingan, Chidori, and his Kusanagi blade.",
			"recruit_hint": "Confront Itachi Uchiha in Konoha"
		},
		{
			"id": "CHAR_SAKURA", "name": "Sakura Haruno", "title": "Hundred Healings Kunoichi", "franchise": "Naruto",
			"role": "Brawler / Support", "element": "Chakra", "model": "res://assets/characters/anu_v10_rigged/scenes/Sakura.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 215, "base_atk": 35, "base_def": 18, "base_spd": 86,
			"growth_hp": 14.0, "growth_atk": 2.6, "growth_def": 1.5, "growth_spd": 1.1,
			"color": Color(0.98, 0.48, 0.68),
			"attacks": ["ATK_SAKURA_PALM", "ATK_CHERRY_SMASH", "ATK_SAKURA_CRATER", "ATK_SAKURA_BYAKUGO"],
			"transforms": [],
			"bio": "Medical-nin apprentice of Tsunade with earth-shattering chakra-enhanced strength.",
			"recruit_hint": "Pass Kakashi's Bell Test in Konoha"
		},
		{
			"id": "CHAR_KAKASHI", "name": "Kakashi Hatake", "title": "Copy Ninja of the Sharingan", "franchise": "Naruto",
			"role": "Tactician", "element": "Lightning", "model": "hero_kakashi", "has_custom_model": true, "priority": true,
			"base_hp": 215, "base_atk": 38, "base_def": 18, "base_spd": 95,
			"growth_hp": 13.5, "growth_atk": 2.8, "growth_def": 1.4, "growth_spd": 1.4,
			"color": Color(0.24, 0.68, 0.92),
			"attacks": ["ATK_KUNAI", "ATK_CHIDORI", "ATK_RAIKIRI", "ATK_KAMUI"],
			"transforms": [
				{"id": "TF_MANGEKYO", "name": "Mangekyo Sharingan", "unlock_lv": 1, "sp_cost": 40, "atk_mult": 1.38, "spd_mult": 1.32, "aura": Color(0.25, 0.78, 1.0), "bonus_atk": "ATK_KAMUI"}
			],
			"bio": "Jonin leader of Team 7 who copied over a thousand jutsu. Famous for his Lightning Blade (Raikiri).",
			"recruit_hint": "Defeat Zabuza Momochi on the Great Naruto Bridge (Land of Waves)"
		},
		{
			"id": "CHAR_ITACHI", "name": "Itachi Uchiha", "title": "Mangekyo Master", "franchise": "Naruto",
			"role": "Illusionist", "element": "Fire / Genjutsu", "model": "res://assets/characters/anu_v10_rigged/scenes/Itachi.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 225, "base_atk": 44, "base_def": 18, "base_spd": 98,
			"growth_hp": 13.5, "growth_atk": 3.1, "growth_def": 1.4, "growth_spd": 1.5,
			"color": Color(0.86, 0.14, 0.18),
			"attacks": ["ATK_ITACHI_CROW", "ATK_ITACHI_FIRE", "ATK_ITACHI_TSUKU", "ATK_AMATERASU"],
			"transforms": [],
			"bio": "Prodigy of the Uchiha clan who protected Konoha from the shadows with Tsukuyomi and Amaterasu.",
			"recruit_hint": "Complete Konoha Akatsuki Encounter"
		},
		{
			"id": "CHAR_GAARA", "name": "Gaara of the Sand", "title": "Fifth Kazekage", "franchise": "Naruto",
			"role": "Tank", "element": "Sand", "model": "res://assets/characters/anu_v10_rigged/scenes/Gaara.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 250, "base_atk": 36, "base_def": 23, "base_spd": 80,
			"growth_hp": 16.0, "growth_atk": 2.5, "growth_def": 1.9, "growth_spd": 0.9,
			"color": Color(0.84, 0.42, 0.24),
			"attacks": ["ATK_GAARA_SHUR", "ATK_GAARA_WAVE", "ATK_SAND_COFFIN", "ATK_GAARA_SPEAR"],
			"transforms": [],
			"bio": "Protector of Sunagakure shielded by Absolute Defense sand.",
			"recruit_hint": "Win the Chunin Exams Showcase in Konoha"
		},
		{
			"id": "CHAR_MADARA", "name": "Madara Uchiha", "title": "Ghost of the Uchiha", "franchise": "Naruto",
			"role": "Warlord", "element": "Rinnegan / Fire", "model": "res://assets/characters/anu_v10_rigged/scenes/Madara.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 280, "base_atk": 48, "base_def": 22, "base_spd": 96,
			"growth_hp": 17.0, "growth_atk": 3.4, "growth_def": 1.6, "growth_spd": 1.4,
			"color": Color(0.68, 0.14, 0.24),
			"attacks": ["ATK_MADARA_GUNBAI", "ATK_MADARA_FLAME", "ATK_MADARA_SUSAN", "ATK_METEOR_DROP"],
			"transforms": [],
			"bio": "Co-founder of Konoha whose Susanoo and Rinnegan rival the gods.",
			"recruit_hint": "Reach Level 15 with any hero or finish Nexus Finale"
		},

		# ==================== DRAGON BALL Z (7) ====================
		{
			"id": "CHAR_GOKU", "name": "Son Goku", "title": "Earth's Super Saiyan", "franchise": "Dragon Ball Z",
			"role": "Powerhouse", "element": "Ki", "model": "hero_goku", "has_custom_model": true, "priority": true,
			"base_hp": 250, "base_atk": 43, "base_def": 19, "base_spd": 94,
			"growth_hp": 16.5, "growth_atk": 3.2, "growth_def": 1.5, "growth_spd": 1.3,
			"color": Color(0.98, 0.46, 0.08),
			"attacks": ["ATK_METEOR", "ATK_KAIOKEN", "ATK_KAMEHAMEHA", "ATK_SPIRIT_BOMB"],
			"transforms": [
				{"id": "TF_SSJ", "name": "Super Saiyan", "unlock_lv": 1, "sp_cost": 40, "atk_mult": 1.45, "spd_mult": 1.35, "aura": Color(1.0, 0.90, 0.14), "bonus_atk": "ATK_KAMEHAMEHA"},
				{"id": "TF_SSB", "name": "Super Saiyan Blue", "unlock_lv": 10, "sp_cost": 60, "atk_mult": 1.65, "spd_mult": 1.50, "aura": Color(0.18, 0.78, 1.0), "bonus_atk": "ATK_SPIRIT_BOMB"}
			],
			"bio": "Saiyan raised on Earth who constantly pushes beyond his limits. Master of the Kamehameha and Spirit Bomb.",
			"recruit_hint": "Defeat Prince Vegeta at West City World Tournament"
		},
		{
			"id": "CHAR_VEGETA", "name": "Vegeta", "title": "Prince of All Saiyans", "franchise": "Dragon Ball Z",
			"role": "Powerhouse", "element": "Ki / Pride", "model": "res://assets/characters/anu_v10_rigged/scenes/Vegeta.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 245, "base_atk": 46, "base_def": 20, "base_spd": 93,
			"growth_hp": 16.0, "growth_atk": 3.3, "growth_def": 1.5, "growth_spd": 1.3,
			"color": Color(0.18, 0.38, 0.95),
			"attacks": ["ATK_VEG_PRIDE", "ATK_GALICK_GUN", "ATK_VEG_BIGBANG", "ATK_FINAL_FLASH"],
			"transforms": [
				{"id": "TF_SSJ_VEG", "name": "Super Saiyan Prince", "unlock_lv": 1, "sp_cost": 40, "atk_mult": 1.45, "spd_mult": 1.32, "aura": Color(1.0, 0.88, 0.16), "bonus_atk": "ATK_FINAL_FLASH"}
			],
			"bio": "Proud Saiyan prince and Goku's eternal rival. Commands the Galick Gun and Final Flash.",
			"recruit_hint": "Defeat Perfect Cell & Frieza in Nexus Crossover Finale"
		},
		{
			"id": "CHAR_GOHAN", "name": "Son Gohan", "title": "Awakened Hybrid Saiyan", "franchise": "Dragon Ball Z",
			"role": "Burst Striker", "element": "Ki", "model": "res://assets/characters/anu_v10_rigged/scenes/Gohan.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 230, "base_atk": 44, "base_def": 18, "base_spd": 92,
			"growth_hp": 15.0, "growth_atk": 3.2, "growth_def": 1.4, "growth_spd": 1.3,
			"color": Color(0.56, 0.24, 0.88),
			"attacks": ["ATK_GOHAN_RUSH", "ATK_GOHAN_MASENKO", "ATK_KAMEHAMEHA", "ATK_MASENKO"],
			"transforms": [],
			"bio": "Eldest son of Goku whose dormant power surpassed even Super Saiyan against Cell.",
			"recruit_hint": "Complete 100x Gravity Ki-Training in West City"
		},
		{
			"id": "CHAR_PICCOLO", "name": "Piccolo", "title": "Namekian Strategist", "franchise": "Dragon Ball Z",
			"role": "Tactician / Tank", "element": "Namekian Ki", "model": "res://assets/characters/anu_v10_rigged/scenes/Piccolo.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 245, "base_atk": 39, "base_def": 21, "base_spd": 88,
			"growth_hp": 16.0, "growth_atk": 2.7, "growth_def": 1.7, "growth_spd": 1.1,
			"color": Color(0.20, 0.72, 0.34),
			"attacks": ["ATK_PIC_MYSTIC", "ATK_PIC_HELLZONE", "ATK_PIC_LIGHTGREN", "ATK_SPEC_BEAM"],
			"transforms": [],
			"bio": "Wise Namekian warrior and mentor to Gohan, creator of the Special Beam Cannon.",
			"recruit_hint": "Defeat Prince Vegeta in West City"
		},
		{
			"id": "CHAR_FRIEZA", "name": "Frieza", "title": "Emperor of Universe 7", "franchise": "Dragon Ball Z",
			"role": "Tyrant", "element": "Death Ki", "model": "res://assets/characters/anu_v10_rigged/scenes/Frieza.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 240, "base_atk": 45, "base_def": 19, "base_spd": 96,
			"growth_hp": 15.0, "growth_atk": 3.2, "growth_def": 1.4, "growth_spd": 1.4,
			"color": Color(0.68, 0.24, 0.88),
			"attacks": ["ATK_FRI_TAIL", "ATK_DEATH_BEAM", "ATK_FRI_SAUCER", "ATK_FRI_SUPERNOVA"],
			"transforms": [],
			"bio": "Galactic emperor in his sleek Final Form, devastating foes with pinpoint Death Beams.",
			"recruit_hint": "Defeat Perfect Cell & Frieza in Nexus Finale"
		},
		{
			"id": "CHAR_TRUNKS", "name": "Future Trunks", "title": "Time-Traveling Swordsman", "franchise": "Dragon Ball Z",
			"role": "Swordsman", "element": "Ki / Steel", "model": "res://assets/characters/anu_v10_rigged/scenes/Future_Trunks.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 225, "base_atk": 42, "base_def": 18, "base_spd": 95,
			"growth_hp": 14.5, "growth_atk": 3.0, "growth_def": 1.4, "growth_spd": 1.4,
			"color": Color(0.62, 0.52, 0.96),
			"attacks": ["ATK_TRK_SHINING", "ATK_TRK_BUSTER", "ATK_BURNING_ATK", "ATK_TRK_HEATDOME"],
			"transforms": [],
			"bio": "Warrior from a ruined future who crossed time to save Earth from the Androids.",
			"recruit_hint": "Defeat Android 18 in West City"
		},
		{
			"id": "CHAR_A18", "name": "Android 18", "title": "Infinite Energy Android", "franchise": "Dragon Ball Z",
			"role": "Tank / Striker", "element": "Cyber Ki", "model": "res://assets/characters/anu_v10_rigged/scenes/Android_18.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 230, "base_atk": 39, "base_def": 21, "base_spd": 91,
			"growth_hp": 15.0, "growth_atk": 2.8, "growth_def": 1.7, "growth_spd": 1.2,
			"color": Color(0.20, 0.64, 0.98),
			"attacks": ["ATK_A18_COMBO", "ATK_POWER_BLITZ", "ATK_A18_SADISTIC", "ATK_A18_ACCEL"],
			"transforms": [],
			"bio": "Powered by an infinite energy reactor, combining cool precision with relentless strikes.",
			"recruit_hint": "Defeat Android 18 at West City Tournament"
		},
		# --- BLEACH (5 PLAYABLE RIGGED & ANIMATED HEROES) ---
		{
			"id": "CHAR_ICHIGO", "name": "Ichigo Kurosaki", "title": "Substitute Soul Reaper", "franchise": "Bleach",
			"role": "Striker", "element": "Getsuga Reiatsu", "model": "res://assets/characters/bleach_rigged/scenes/Ichigo.tscn", "has_custom_model": true, "rigged": true, "priority": true,
			"base_hp": 235, "base_atk": 44, "base_def": 18, "base_spd": 96,
			"growth_hp": 15.5, "growth_atk": 3.3, "growth_def": 1.4, "growth_spd": 1.5,
			"color": Color(0.96, 0.44, 0.12),
			"attacks": ["ATK_ZANGETSU_CLEAVE", "ATK_GETSUGA_TENSHO", "ATK_BANKAI_FLASH", "ATK_BLACK_GETSUGA"],
			"transforms": [
				{"name": "Bankai: Tensa Zangetsu", "unlock_lv": 3, "sp_cost": 45, "atk_mult": 1.38, "spd_mult": 1.32, "aura": Color(0.92, 0.14, 0.18), "bonus_atk": "ATK_MUGETSU"}
			],
			"bio": "Orange-haired Substitute Soul Reaper wielding Zangetsu to protect both the living and Soul Society.",
			"recruit_hint": "Complete Substitute Soul Reaper mission in Karakura Town"
		},
		{
			"id": "CHAR_URAHARA", "name": "Kisuke Urahara", "title": "Shopkeeper of Karakura", "franchise": "Bleach",
			"role": "Tactician", "element": "Crimson Kido", "model": "res://assets/characters/bleach_rigged/scenes/Urahara.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 220, "base_atk": 40, "base_def": 20, "base_spd": 94,
			"growth_hp": 14.0, "growth_atk": 3.0, "growth_def": 1.6, "growth_spd": 1.4,
			"color": Color(0.16, 0.64, 0.36),
			"attacks": ["ATK_NAKE_BENIHIME", "ATK_CHIGASUMI_SHIELD", "ATK_KAMISORI_BENIHIME", "ATK_SHIBARI_BENIHIME"],
			"transforms": [
				{"name": "Bankai: Kannonbiraki Benihime", "unlock_lv": 5, "sp_cost": 50, "atk_mult": 1.35, "spd_mult": 1.24, "aura": Color(0.94, 0.20, 0.28), "bonus_atk": "ATK_BENIHIME_RECONSTRUCT"}
			],
			"bio": "Former 12th Division Captain and brilliant inventor who commands Benihime with effortless composure.",
			"recruit_hint": "Assist Urahara's Senkaimon investigation in Karakura Town"
		},
		{
			"id": "CHAR_KENPACHI", "name": "Kenpachi Zaraki", "title": "11th Division Captain", "franchise": "Bleach",
			"role": "Berserker", "element": "Raw Reiatsu", "model": "res://assets/characters/bleach_rigged/scenes/Kenpachi.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 275, "base_atk": 48, "base_def": 22, "base_spd": 88,
			"growth_hp": 18.0, "growth_atk": 3.6, "growth_def": 1.6, "growth_spd": 1.1,
			"color": Color(0.96, 0.78, 0.16),
			"attacks": ["ATK_ZARAKI_CLEAVE", "ATK_BATTLE_FRENZY", "ATK_REIATSU_CRUSH", "ATK_KENDO_TWO_HAND"],
			"transforms": [
				{"name": "Eyepatch Off: Nozarashi", "unlock_lv": 5, "sp_cost": 50, "atk_mult": 1.45, "spd_mult": 1.18, "aura": Color(1.0, 0.84, 0.16), "bonus_atk": "ATK_NOZARASHI_CLEAVE"}
			],
			"bio": "Battle-crazed Captain of Squad 11 who wears a reiatsu-sealing eyepatch just to prolong a good duel.",
			"recruit_hint": "Earn Kenpachi's respect during Soul Society Infiltration"
		},
		{
			"id": "CHAR_GRIMMJOW", "name": "Grimmjow Jaegerjaquez", "title": "Sexta Espada (#6)", "franchise": "Bleach",
			"role": "Striker", "element": "Azure Cero", "model": "res://assets/characters/bleach_rigged/scenes/Grimmjow.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 238, "base_atk": 46, "base_def": 18, "base_spd": 98,
			"growth_hp": 15.0, "growth_atk": 3.4, "growth_def": 1.3, "growth_spd": 1.6,
			"color": Color(0.18, 0.72, 0.98),
			"attacks": ["ATK_PANTERA_CLAW", "ATK_CERO_BARRAGE", "ATK_GARRA_PANTERA", "ATK_GRAN_REY_CERO"],
			"transforms": [
				{"name": "Resurreccion: Pantera", "unlock_lv": 5, "sp_cost": 50, "atk_mult": 1.40, "spd_mult": 1.34, "aura": Color(0.16, 0.82, 1.0), "bonus_atk": "ATK_DESGARRON"}
			],
			"bio": "Ferocious Sixth Espada who lives to crush worthy rivals with blistering speed and Gran Rey Cero.",
			"recruit_hint": "Best Grimmjow in Hueco Mundo and forge an uneasy alliance"
		},
		{
			"id": "CHAR_AIZEN", "name": "Sosuke Aizen", "title": "Lord of Las Noches", "franchise": "Bleach",
			"role": "Mastermind", "element": "Illusion / Kido", "model": "res://assets/characters/bleach_rigged/scenes/Aizen.tscn", "has_custom_model": true, "rigged": true, "priority": false,
			"base_hp": 255, "base_atk": 47, "base_def": 22, "base_spd": 97,
			"growth_hp": 16.5, "growth_atk": 3.5, "growth_def": 1.7, "growth_spd": 1.5,
			"color": Color(0.66, 0.34, 0.96),
			"attacks": ["ATK_KYOKA_SLASH", "ATK_SHATTER_ILLUSION", "ATK_RAIKOHU", "ATK_KUROHITSUGI"],
			"transforms": [
				{"name": "Hogyoku Transcendence", "unlock_lv": 6, "sp_cost": 55, "atk_mult": 1.44, "spd_mult": 1.28, "aura": Color(0.76, 0.42, 1.0), "bonus_atk": "ATK_FRAGOR"}
			],
			"bio": "Architect of the Hogyoku whose Kyoka Suigetsu commands absolute hypnosis over all five senses.",
			"recruit_hint": "Complete the Inner World & Las Noches Bleach Finale"
		}
	]

static func get_enemies() -> Dictionary:
	return {
		# --- ONE PIECE ENEMIES & MULTI-PHASE BOSSES ---
		"EN_BUGGY": {
			"id": "EN_BUGGY", "name": "Captain Buggy", "franchise": "One Piece", "model": "enemy_buggy",
			"archetype": "BOSS", "hp": 210, "atk": 22, "def": 11, "spd": 76, "xp": 160,
			"color": Color(0.88, 0.22, 0.28), "move": "Bara Bara Cannon", "fx": "gatling",
			"phase2": {"hp_ratio": 0.50, "name": "CHOP-CHOP FESTIVAL!", "line": "Buggy splits apart in rage: 'Eat my Special Muggy Ball!!'", "move": "Special Muggy Ball", "power": 1.65, "fx": "beam", "aura": Color(1.0, 0.28, 0.22)}
		},
		"EN_MARINE": {
			"id": "EN_MARINE", "name": "Marine Captain Morgan", "franchise": "One Piece", "model": "enemy_arlong",
			"archetype": "MELEE", "hp": 195, "atk": 24, "def": 14, "spd": 68, "xp": 150,
			"color": Color(0.20, 0.44, 0.82), "move": "Axe-Hand Cleave", "fx": "slash"
		},
		"EN_KRIEG": {
			"id": "EN_KRIEG", "name": "Don Krieg", "franchise": "One Piece", "model": "enemy_buggy",
			"archetype": "DEFENSIVE", "hp": 240, "atk": 26, "def": 20, "spd": 64, "xp": 210,
			"color": Color(0.84, 0.68, 0.18), "move": "MH5 Iron Barrage", "fx": "beam"
		},
		"EN_ARLONG": {
			"id": "EN_ARLONG", "name": "Arlong", "franchise": "One Piece", "model": "enemy_arlong",
			"archetype": "BOSS", "hp": 320, "atk": 30, "def": 16, "spd": 80, "xp": 280,
			"color": Color(0.16, 0.56, 0.88), "move": "Kiribachi Shark Slash", "fx": "slash",
			"phase2": {"hp_ratio": 0.50, "name": "SHARK ON DARTS FRENZY!", "line": "Arlong's eyes turn crimson: 'I am the ruler of East Blue!'", "move": "Shark on Darts", "power": 1.75, "fx": "slash", "aura": Color(0.14, 0.72, 1.0)}
		},
		"EN_CROCODILE": {
			"id": "EN_CROCODILE", "name": "Sir Crocodile", "franchise": "One Piece", "model": "enemy_arlong",
			"archetype": "ELITE", "hp": 360, "atk": 34, "def": 19, "spd": 84, "xp": 360,
			"color": Color(0.88, 0.72, 0.34), "move": "Desert Spada", "fx": "slash",
			"phase2": {"hp_ratio": 0.50, "name": "SABLES SANDSTORM!", "line": "Crocodile summons a blinding sand vortex!", "move": "Sables Hurricane", "power": 1.70, "fx": "beam", "aura": Color(0.95, 0.78, 0.30)}
		},
		"EN_KAIDO": {
			"id": "EN_KAIDO", "name": "Kaido of the Beasts", "franchise": "One Piece", "model": "enemy_arlong",
			"archetype": "BOSS", "hp": 490, "atk": 44, "def": 24, "spd": 88, "xp": 640,
			"color": Color(0.55, 0.22, 0.88), "move": "Thunder Bagua", "fx": "zap",
			"phase2": {"hp_ratio": 0.50, "name": "DRAGON BLAST BREATH!", "line": "Kaido roars across Wano: 'WORORORO! Feel Bolo Breath!'", "move": "Bolo Breath", "power": 1.85, "fx": "beam", "aura": Color(0.86, 0.22, 0.96)}
		},

		# --- NARUTO ENEMIES & MULTI-PHASE BOSSES ---
		"EN_KAKASHI": {
			"id": "EN_KAKASHI", "name": "Kakashi (Bell Test)", "franchise": "Naruto", "model": "hero_kakashi",
			"archetype": "FAST", "hp": 225, "atk": 25, "def": 14, "spd": 94, "xp": 210,
			"color": Color(0.24, 0.68, 0.92), "move": "Lightning Blade Test", "fx": "chidori"
		},
		"EN_GAARA": {
			"id": "EN_GAARA", "name": "Gaara (Chunin Exam)", "franchise": "Naruto", "model": "res://assets/characters/anu_v10_rigged/scenes/Gaara.tscn",
			"archetype": "DEFENSIVE", "hp": 275, "atk": 28, "def": 22, "spd": 80, "xp": 260,
			"color": Color(0.84, 0.42, 0.24), "move": "Sand Burial", "fx": "gatling"
		},
		"EN_ZABUZA": {
			"id": "EN_ZABUZA", "name": "Zabuza Momochi", "franchise": "Naruto", "model": "enemy_zabuza",
			"archetype": "BOSS", "hp": 325, "atk": 32, "def": 16, "spd": 84, "xp": 310,
			"color": Color(0.32, 0.58, 0.68), "move": "Executioner's Cleave", "fx": "slash",
			"phase2": {"hp_ratio": 0.50, "name": "HIDDEN MIST: WATER DRAGON!", "line": "Zabuza vanishes into thick mist: 'Water Style: Water Dragon Jutsu!'", "move": "Water Dragon Bullet", "power": 1.75, "fx": "beam", "aura": Color(0.24, 0.78, 0.94)}
		},
		"EN_HAKU": {
			"id": "EN_HAKU", "name": "Haku (Ice Mirrors)", "franchise": "Naruto", "model": "hero_sasuke",
			"archetype": "SUPPORT", "hp": 210, "atk": 24, "def": 14, "spd": 96, "xp": 220,
			"color": Color(0.68, 0.92, 1.0), "move": "Crystal Ice Needles", "fx": "slash"
		},
		"EN_ITACHI": {
			"id": "EN_ITACHI", "name": "Itachi Uchiha", "franchise": "Naruto", "model": "res://assets/characters/anu_v10_rigged/scenes/Itachi.tscn",
			"archetype": "ELITE", "hp": 340, "atk": 36, "def": 18, "spd": 98, "xp": 370,
			"color": Color(0.86, 0.14, 0.18), "move": "Tsukuyomi Amaterasu", "fx": "beam"
		},

		# --- DRAGON BALL Z ENEMIES & MULTI-PHASE BOSSES ---
		"EN_VEGETA": {
			"id": "EN_VEGETA", "name": "Vegeta (Saiyan)", "franchise": "Dragon Ball Z", "model": "res://assets/characters/anu_v10_rigged/scenes/Vegeta.tscn",
			"archetype": "RANGED", "hp": 320, "atk": 35, "def": 18, "spd": 92, "xp": 360,
			"color": Color(0.18, 0.38, 0.95), "move": "Galick Gun", "fx": "beam"
		},
		"EN_A18": {
			"id": "EN_A18", "name": "Android 18", "franchise": "Dragon Ball Z", "model": "res://assets/characters/anu_v10_rigged/scenes/Android_18.tscn",
			"archetype": "FAST", "hp": 310, "atk": 33, "def": 19, "spd": 93, "xp": 380,
			"color": Color(0.20, 0.64, 0.98), "move": "Infinity Power Blitz", "fx": "beam"
		},
		"EN_FRIEZA": {
			"id": "EN_FRIEZA", "name": "Frieza (Final Form)", "franchise": "Dragon Ball Z", "model": "res://assets/characters/anu_v10_rigged/scenes/Frieza.tscn",
			"archetype": "BOSS", "hp": 380, "atk": 38, "def": 19, "spd": 95, "xp": 480,
			"color": Color(0.68, 0.24, 0.88), "move": "Emperor Death Beam", "fx": "beam",
			"phase2": {"hp_ratio": 0.50, "name": "100% FULL POWER FRIEZA!", "line": "Frieza unleashes violet lightning: 'Planet Namek will be dust!'", "move": "Death Ball Supernova", "power": 1.82, "fx": "beam", "aura": Color(0.86, 0.28, 1.0)}
		},
		"EN_CELL": {
			"id": "EN_CELL", "name": "Perfect Cell", "franchise": "Dragon Ball Z", "model": "enemy_cell",
			"archetype": "BOSS", "hp": 450, "atk": 41, "def": 21, "spd": 96, "xp": 580,
			"color": Color(0.18, 0.78, 0.34), "move": "Perfect Energy Wave", "fx": "beam",
			"phase2": {"hp_ratio": 0.50, "name": "SUPER PERFECT CELL!", "line": "Golden lightning erupts around Cell: 'Witness my Solar Kamehameha!!'", "move": "Solar Kamehameha", "power": 1.90, "fx": "beam", "aura": Color(1.0, 0.92, 0.22)}
		},
		"EN_DUMMY": {
			"id": "EN_DUMMY", "name": "Nexus Training Bot", "franchise": "Nexus", "model": "enemy_buggy",
			"archetype": "MELEE", "hp": 125, "atk": 12, "def": 8, "spd": 60, "xp": 95,
			"color": Color(0.24, 0.86, 0.96), "move": "Practice Strike", "fx": "punch"
		},
		# --- BLEACH ENEMIES & MULTI-PHASE BOSSES ---
		"EN_HOLLOW_STALKER": {
			"id": "EN_HOLLOW_STALKER", "name": "Karakura Hollow Stalker", "franchise": "Bleach", "model": "res://assets/characters/bleach_rigged/scenes/Grimmjow.tscn",
			"archetype": "MELEE", "hp": 220, "atk": 28, "def": 13, "spd": 82, "xp": 210,
			"color": Color(0.86, 0.24, 0.34), "move": "Hollow Claw Rend", "fx": "slash"
		},
		"EN_MENOS_GRANDE": {
			"id": "EN_MENOS_GRANDE", "name": "Menos Grande Gillian", "franchise": "Bleach", "model": "res://assets/characters/bleach_rigged/scenes/Aizen.tscn",
			"archetype": "DEFENSIVE", "hp": 340, "atk": 34, "def": 18, "spd": 74, "xp": 310,
			"color": Color(0.78, 0.14, 0.22), "move": "Crimson Gillian Cero", "fx": "beam"
		},
		"EN_SEIREITEI_GUARD": {
			"id": "EN_SEIREITEI_GUARD", "name": "Gotei 13 Division Officer", "franchise": "Bleach", "model": "res://assets/characters/bleach_rigged/scenes/Urahara.tscn",
			"archetype": "SUPPORT", "hp": 265, "atk": 31, "def": 17, "spd": 88, "xp": 260,
			"color": Color(0.24, 0.62, 0.94), "move": "Hado #31: Shakkaho", "fx": "beam"
		},
		"EN_KENPACHI_BOSS": {
			"id": "EN_KENPACHI_BOSS", "name": "Captain Kenpachi Zaraki", "franchise": "Bleach", "model": "res://assets/characters/bleach_rigged/scenes/Kenpachi.tscn",
			"archetype": "BOSS", "boss": true, "hp": 460, "atk": 44, "def": 20, "spd": 89, "xp": 540,
			"color": Color(0.96, 0.78, 0.16), "move": "Zaraki Brutal Cleave", "fx": "slash",
			"phase2": {"hp_ratio": 0.50, "name": "EYEPATCH REMOVED!", "line": "Kenpachi tears off his eyepatch: 'Now let's see if you can survive my real reiatsu!!'", "move": "Ryodan Two-Hand Slash", "power": 1.88, "fx": "slash", "aura": Color(1.0, 0.84, 0.16)}
		},
		"EN_GRIMMJOW_BOSS": {
			"id": "EN_GRIMMJOW_BOSS", "name": "Grimmjow (Espada #6)", "franchise": "Bleach", "model": "res://assets/characters/bleach_rigged/scenes/Grimmjow.tscn",
			"archetype": "BOSS", "boss": true, "hp": 490, "atk": 45, "def": 19, "spd": 98, "xp": 590,
			"color": Color(0.18, 0.72, 0.98), "move": "Gran Rey Cero", "fx": "beam",
			"phase2": {"hp_ratio": 0.50, "name": "GRIND, PANTERA!!", "line": "Blue lightning shatters the white sands: 'Show me everything you've got, Soul Reaper!'", "move": "Desgarron", "power": 1.92, "fx": "slash", "aura": Color(0.16, 0.84, 1.0)}
		},
		"EN_INNER_HOLLOW": {
			"id": "EN_INNER_HOLLOW", "name": "Hollow Zangetsu", "franchise": "Bleach", "model": "res://assets/characters/bleach_rigged/scenes/Ichigo.tscn",
			"archetype": "BOSS", "boss": true, "hp": 510, "atk": 46, "def": 20, "spd": 99, "xp": 620,
			"color": Color(0.92, 0.14, 0.18), "move": "Black Getsuga Tensho", "fx": "beam",
			"phase2": {"hp_ratio": 0.50, "name": "INSTINCT UNLEASHED!", "line": "Hollow Zangetsu laughs across the tilted skyscrapers: 'The king and his horse — prove who rides!'", "move": "Final Black Getsuga", "power": 1.95, "fx": "beam", "aura": Color(0.95, 0.14, 0.22)}
		},
		"EN_AIZEN_BOSS": {
			"id": "EN_AIZEN_BOSS", "name": "Sosuke Aizen", "franchise": "Bleach", "model": "res://assets/characters/bleach_rigged/scenes/Aizen.tscn",
			"archetype": "BOSS", "boss": true, "hp": 560, "atk": 48, "def": 23, "spd": 99, "xp": 720,
			"color": Color(0.66, 0.34, 0.96), "move": "Hado #90: Kurohitsugi", "fx": "beam",
			"phase2": {"hp_ratio": 0.50, "name": "HOGYOKU TRANSCENDENCE!", "line": "Violet light fractures reality: 'Admiration is the emotion furthest from understanding.'", "move": "Hogyoku Fragor", "power": 2.00, "fx": "beam", "aura": Color(0.76, 0.42, 1.0)}
		}
	}

static func get_locations() -> Dictionary:
	return {
		# HUB (1)
		"LOC_NEXUS":         {"id": "LOC_NEXUS",         "name": "The Nexus Sky Citadel",      "franchise": "Nexus",         "playable_3d": true, "scene": "res://anu_worlds_v7/scenes/Nexus_Hub.tscn", "map": "res://assets/worlds/Nexus_Hub.glb", "water_y": -1.2, "bx": 32.5, "bz": 32.5, "sky_top": Color(0.22, 0.16, 0.58), "sky_hor": Color(0.95, 0.58, 0.82), "desc": "Interdimensional floating hub connecting One Piece, Naruto, Dragon Ball Z, and Bleach."},
		# NARUTO (6 — ALL PLAYABLE 3D)
		"LOC_NAR_KONOHA":    {"id": "LOC_NAR_KONOHA",    "name": "Konohagakure (Hidden Leaf)", "franchise": "Naruto",        "playable_3d": true, "map": "res://models/map_konoha.glb",        "water_y": -1.2, "bx": 92.0, "bz": 92.0, "sky_top": Color(0.18, 0.54, 0.96), "sky_hor": Color(0.92, 0.97, 1.0),  "desc": "Main village streets, Hokage Rock, Ninja Academy, Ichiraku Ramen & Training Ground 7."},
		"LOC_NAR_WAVES":     {"id": "LOC_NAR_WAVES",     "name": "Land of Waves (Great Bridge)","franchise": "Naruto",       "playable_3d": true, "scene": "res://anu_worlds_v7/scenes/Land_of_Waves.tscn", "map": "res://assets/worlds/Land_of_Waves.glb", "water_y": -0.4, "bx": 36.5, "bz": 36.5, "sky_top": Color(0.38, 0.54, 0.66), "sky_hor": Color(0.78, 0.86, 0.92), "desc": "Great Naruto Bridge, coastal village & misty pine path where Team 7 faces Zabuza & Haku."},
		"LOC_NAR_CHUNIN":    {"id": "LOC_NAR_CHUNIN",    "name": "Chunin Exams Stadium",       "franchise": "Naruto",        "playable_3d": true, "map": "",                                   "water_y": -2.0, "bx": 42.0, "bz": 42.0, "sky_top": Color(0.20, 0.52, 0.90), "sky_hor": Color(0.88, 0.94, 0.98), "desc": "Chunin Finals Stadium and Forest of Death perimeter."},
		"LOC_NAR_SUNA":      {"id": "LOC_NAR_SUNA",      "name": "Sunagakure (Hidden Sand)",   "franchise": "Naruto",        "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Sunagakure.tscn", "map": "res://assets/worlds/anu_story_maps/Sunagakure.glb", "water_y": -3.0, "bx": 86.0, "bz": 86.0, "sky_top": Color(0.84, 0.56, 0.28), "sky_hor": Color(0.98, 0.84, 0.60), "desc": "Sprawling canyon fortress of Windmill Market terraces, Kazekage Spire Plaza, Sand Gourd Shrine & Akatsuki Gorge."},
		"LOC_NAR_VALLEY":    {"id": "LOC_NAR_VALLEY",    "name": "Valley of the End",          "franchise": "Naruto",        "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Valley_of_the_End.tscn", "map": "res://assets/worlds/anu_story_maps/Valley_of_the_End.glb", "water_y": -1.2, "bx": 86.0, "bz": 86.0, "sky_top": Color(0.16, 0.40, 0.76), "sky_hor": Color(0.76, 0.88, 0.96), "desc": "Monumental twin waterfalls, Hashirama & Madara cliff statues, Senju/Uchiha shrines & central river arena."},
		"LOC_NAR_KAGE":      {"id": "LOC_NAR_KAGE",      "name": "Five Kage Summit & Shrine",  "franchise": "Naruto",        "playable_3d": true, "map": "",                                   "water_y": -2.0, "bx": 38.0, "bz": 38.0, "sky_top": Color(0.46, 0.56, 0.72), "sky_hor": Color(0.86, 0.90, 0.96), "desc": "Snow-covered Land of Iron Summit Hall and cliffside Akatsuki Shrine."},
		# ONE PIECE (10 — ALL PLAYABLE 3D)
		"LOC_OP_FOOSHA":     {"id": "LOC_OP_FOOSHA",     "name": "Foosha Village",             "franchise": "One Piece",     "playable_3d": true, "scene": "res://anu_worlds_v7/scenes/Foosha_Village.tscn", "map": "res://assets/worlds/Foosha_Village.glb", "water_y": -0.6, "bx": 28.5, "bz": 28.5, "sky_top": Color(0.12, 0.58, 0.96), "sky_hor": Color(0.86, 0.96, 1.0),  "desc": "Luffy's peaceful East Blue coastal village, wooden docks, windmill & Makino's Party's Bar."},
		"LOC_OP_SHELLS":     {"id": "LOC_OP_SHELLS",     "name": "Shells Town",                "franchise": "One Piece",     "playable_3d": true, "map": "",                                   "water_y": -0.6, "bx": 36.0, "bz": 36.0, "sky_top": Color(0.14, 0.54, 0.92), "sky_hor": Color(0.84, 0.94, 0.98), "desc": "Marine 153rd Branch fortress, town streets, and Zoro's execution yard."},
		"LOC_OP_BARATIE":    {"id": "LOC_OP_BARATIE",    "name": "Baratie Sea Restaurant",     "franchise": "One Piece",     "playable_3d": true, "scene": "res://anu_worlds_v7/scenes/Baratie_Floating_Restaurant.tscn", "map": "res://assets/worlds/Baratie_Floating_Restaurant.glb", "water_y": 0.05, "bx": 38.5, "bz": 38.5, "sky_top": Color(0.08, 0.56, 0.96), "sky_hor": Color(0.80, 0.96, 1.0),  "desc": "Floating fish-head sea restaurant with dining decks and Pirate/Marine encounters."},
		"LOC_OP_ARLONG":     {"id": "LOC_OP_ARLONG",     "name": "Arlong Park",                "franchise": "One Piece",     "playable_3d": true, "scene": "res://anu_worlds_v7/scenes/Arlong_Park.tscn", "map": "res://assets/worlds/Arlong_Park.glb", "water_y": -0.35,"bx": 32.5, "bz": 32.5, "sky_top": Color(0.06, 0.56, 0.96), "sky_hor": Color(0.80, 0.96, 1.0),  "desc": "Fish-Man pirate stronghold, entrance gate, palm grove & surrounding Conomi sea."},
		"LOC_OP_ALABASTA":   {"id": "LOC_OP_ALABASTA",   "name": "Alabasta Kingdom",           "franchise": "One Piece",     "playable_3d": true, "scene": "res://anu_worlds_v7/scenes/Alabasta_Desert_City.tscn", "map": "res://assets/worlds/Alabasta_Desert_City.glb", "water_y": -2.0, "bx": 36.5, "bz": 36.5, "sky_top": Color(0.86, 0.60, 0.28), "sky_hor": Color(0.98, 0.86, 0.62), "desc": "Golden desert dunes, Nanohana domes, Alubarna Royal Palace & palm oasis."},
		"LOC_OP_ENIES":      {"id": "LOC_OP_ENIES",      "name": "Enies Lobby",                "franchise": "One Piece",     "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Enies_Lobby.tscn", "map": "res://assets/worlds/anu_story_maps/Enies_Lobby.glb", "water_y": -4.0, "bx": 86.0, "bz": 86.0, "sky_top": Color(0.14, 0.56, 0.96), "sky_hor": Color(0.88, 0.96, 1.0),  "desc": "Judicial Island fortress: Sea-Train Pier, Main Gate, Courthouse District, Bridge of Hesitation & Tower of Law."},
		"LOC_OP_SABAODY":    {"id": "LOC_OP_SABAODY",    "name": "Sabaody Archipelago",        "franchise": "One Piece",     "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Sabaody_Archipelago.tscn", "map": "res://assets/worlds/anu_story_maps/Sabaody_Archipelago.glb", "water_y": -3.0, "bx": 84.0, "bz": 84.0, "sky_top": Color(0.16, 0.50, 0.82), "sky_hor": Color(0.76, 0.88, 0.90), "desc": "Giant Yarukiman mangrove groves, floating resin bubbles, Coating Dock & Shakky's Bar."},
		"LOC_OP_MARINEFORD": {"id": "LOC_OP_MARINEFORD", "name": "Marineford HQ",              "franchise": "One Piece",     "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Marineford_HQ.tscn", "map": "res://assets/worlds/anu_story_maps/Marineford_HQ.glb", "water_y": -2.5, "bx": 86.0, "bz": 86.0, "sky_top": Color(0.36, 0.22, 0.34), "sky_hor": Color(0.84, 0.50, 0.36), "desc": "Frozen crescent bay, Moby Dick bow, Oris Plaza siege walls, elevated Execution Scaffold & Marine HQ Pagoda."},
		"LOC_OP_DRESSROSA":  {"id": "LOC_OP_DRESSROSA",  "name": "Dressrosa",                  "franchise": "One Piece",     "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Dressrosa.tscn", "map": "res://assets/worlds/anu_story_maps/Dressrosa.glb", "water_y": -3.0, "bx": 84.0, "bz": 84.0, "sky_top": Color(0.18, 0.48, 0.86), "sky_hor": Color(0.88, 0.82, 0.70), "desc": "Mediterranean terracotta city streets, Fountain Plaza, Sunflower Hill & Corrida Colosseum."},
		"LOC_OP_WANO":       {"id": "LOC_OP_WANO",       "name": "Wano Country",               "franchise": "One Piece",     "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Wano_Country.tscn", "map": "res://assets/worlds/anu_story_maps/Wano_Country.glb", "water_y": -2.0, "bx": 86.0, "bz": 86.0, "sky_top": Color(0.28, 0.20, 0.50), "sky_hor": Color(0.88, 0.60, 0.70), "desc": "Kuri crimson torii promenade, Flower Capital castle town, Vermilion Dragon Bridge & Onigashima Skull-Gate Summit."},
		# DRAGON BALL Z (6 — ALL PLAYABLE 3D)
		"LOC_DB_PAOZU":      {"id": "LOC_DB_PAOZU",      "name": "Mount Paozu",                "franchise": "Dragon Ball Z", "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Mount_Paozu.tscn", "map": "res://assets/worlds/anu_story_maps/Mount_Paozu.glb", "water_y": -4.0, "bx": 84.0, "bz": 84.0, "sky_top": Color(0.16, 0.50, 0.86), "sky_hor": Color(0.78, 0.88, 0.92), "desc": "Goku's domed mountain home, safe river bridge, pine training yard & Grandpa Gohan's Shrine."},
		"LOC_DB_KAME":       {"id": "LOC_DB_KAME",       "name": "Kame House Island",          "franchise": "Dragon Ball Z", "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Kame_House_Island.tscn", "map": "res://assets/worlds/anu_story_maps/Kame_House_Island.glb", "water_y": -2.0, "bx": 80.0, "bz": 56.0, "sky_top": Color(0.12, 0.52, 0.88), "sky_hor": Color(0.78, 0.90, 0.96), "desc": "Expanded 3-islet tropical archipelago, iconic pink Kame House, sparring sandbar & beacon pier."},
		"LOC_DB_WESTCITY":   {"id": "LOC_DB_WESTCITY",   "name": "West City & Capsule Corp",   "franchise": "Dragon Ball Z", "playable_3d": true, "scene": "res://anu_worlds_v7/scenes/West_City.tscn", "map": "res://assets/worlds/West_City.glb", "water_y": -1.5, "bx": 36.5, "bz": 36.5, "sky_top": Color(0.10, 0.58, 0.94), "sky_hor": Color(0.88, 0.96, 1.0),  "desc": "Capsule Corp HQ campus, futuristic avenues & 100x Gravity Chamber."},
		"LOC_DB_TOURNAMENT": {"id": "LOC_DB_TOURNAMENT", "name": "World Martial Arts Arena",   "franchise": "Dragon Ball Z", "playable_3d": true, "map": "",                                   "water_y": -2.0, "bx": 34.0, "bz": 34.0, "sky_top": Color(0.16, 0.56, 0.94), "sky_hor": Color(0.92, 0.96, 1.0),  "desc": "Papaya Island Tenkaichi Budokai tiled ring, dragon gatehouse & grandstands."},
		"LOC_DB_NAMEK":      {"id": "LOC_DB_NAMEK",      "name": "Planet Namek",               "franchise": "Dragon Ball Z", "playable_3d": true, "scene": "res://anu_worlds_v7/scenes/Namek_Landscape.tscn", "map": "res://assets/worlds/Namek_Landscape.glb", "water_y": -0.6, "bx": 38.5, "bz": 38.5, "sky_top": Color(0.14, 0.68, 0.44), "sky_hor": Color(0.62, 0.96, 0.72), "desc": "Emerald-sky alien world, turquoise sea, blue Ajisa trees & Guru's Village."},
		"LOC_DB_CELL_ARENA": {"id": "LOC_DB_CELL_ARENA", "name": "Cell Games Plateau",         "franchise": "Dragon Ball Z", "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Cell_Games_Plateau.tscn", "map": "res://assets/worlds/anu_story_maps/Cell_Games_Plateau.glb", "water_y": -3.0, "bx": 86.0, "bz": 86.0, "sky_top": Color(0.20, 0.52, 0.90), "sky_hor": Color(0.90, 0.86, 0.70), "desc": "Sweeping rocky mesa with Capsule Forward Base, Gravity Training Crater, Lookout Overlook, Ancient Rift Shrine & Cell Games Ring."},
		# BLEACH (4 — ALL KONOHA-SCALE PLAYABLE 3D)
		"LOC_BL_KARAKURA":   {"id": "LOC_BL_KARAKURA",   "name": "Karakura Town",              "franchise": "Bleach",        "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Karakura_Town.tscn", "map": "res://assets/worlds/anu_story_maps/Karakura_Town.glb", "water_y": -3.0, "bx": 86.0, "bz": 86.0, "sky_top": Color(0.16, 0.36, 0.72), "sky_hor": Color(0.92, 0.68, 0.46), "desc": "Modern Japanese riverside town featuring Kurosaki Clinic, Urahara Shop, Karakura High School, shopping arcade & river promenade."},
		"LOC_BL_SEIREITEI":  {"id": "LOC_BL_SEIREITEI",  "name": "Seireitei (Soul Society)",   "franchise": "Bleach",        "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Seireitei.tscn", "map": "res://assets/worlds/anu_story_maps/Seireitei.glb", "water_y": -3.0, "bx": 86.0, "bz": 86.0, "sky_top": Color(0.18, 0.48, 0.88), "sky_hor": Color(0.88, 0.93, 0.98), "desc": "White-walled Soul Reaper citadel with West Gate, 11th Division Barracks, Sokyoku Hill, Senzaikyu Tower & noble courtyards."},
		"LOC_BL_HUECO":      {"id": "LOC_BL_HUECO",      "name": "Hueco Mundo & Las Noches",   "franchise": "Bleach",        "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Hueco_Mundo.tscn", "map": "res://assets/worlds/anu_story_maps/Hueco_Mundo.glb", "water_y": -3.0, "bx": 86.0, "bz": 86.0, "sky_top": Color(0.05, 0.07, 0.14), "sky_hor": Color(0.24, 0.30, 0.42), "desc": "Endless moonlit white-sand desert, quartz-pillar ruins, Menos forest rim & the monumental white dome fortress of Las Noches."},
		"LOC_BL_INNER_WORLD":{"id": "LOC_BL_INNER_WORLD","name": "Ichigo's Inner World",       "franchise": "Bleach",        "playable_3d": true, "scene": "res://assets/worlds/anu_story_maps/scenes/Ichigo_Inner_World.tscn", "map": "res://assets/worlds/anu_story_maps/Ichigo_Inner_World.glb", "water_y": -3.0, "bx": 86.0, "bz": 86.0, "sky_top": Color(0.14, 0.38, 0.74), "sky_hor": Color(0.70, 0.84, 0.96), "desc": "Surreal horizontal glass-skyscraper realm suspended in cloudlight with Zangetsu's Rain Spire, Mirror Plaza & Shattered Clocktower."}
	}

static func get_quests() -> Array:
	return [
		{
			"id": "QST_NEX_TRAIN", "type": "SIDE", "franchise": "Nexus", "arc": "Nexus Hub — Training",
			"title": "Nexus Warm-Up Sparring", "desc": "Test your 3D cinematic combos and transformations at the Nexus Training Courtyard.",
			"location": "LOC_NEXUS", "npc_id": "NPC_TRAINER", "giver": "Nexus Sparring Bot", "prereq": "",
			"bg": "res://art/cutscene_nexus.jpg",
			"intro_lines": [{"speaker": "Nexus Sparring Bot", "color": Color(0.24, 0.86, 0.96), "text": "Welcome to The Nexus Training Courtyard! Ready to test cinematic combat and Gear 2?"}],
			"outro_lines": [{"speaker": "Nexus Sparring Bot", "color": Color(0.24, 0.86, 0.96), "text": "Great warm-up! Step through the three Dimensional Gateways to explore all 23 anime worlds!"}],
			"enemies": ["EN_DUMMY"], "recruits": [], "xp": 120
		},
		{
			"id": "QST_OP_FOOSHA", "type": "MAIN", "franchise": "One Piece", "arc": "One Piece — Romance Dawn",
			"title": "1. Foosha Village: Set Sail!", "desc": "Speak with Makino at Foosha Village and drive off Captain Buggy's raiding party at the docks.",
			"location": "LOC_OP_FOOSHA", "npc_id": "NPC_FOOSHA_SHANKS", "giver": "Shanks (Party's Bar)", "prereq": "",
			"bg": "res://art/cutscene_arlong.jpg",
			"intro_lines": [{"speaker": "Red-Haired Shanks", "color": Color(0.86, 0.16, 0.22), "text": "Hey Luffy! Before sailing to Shells Town and Baratie, show me how strong you've become!"}],
			"outro_lines": [{"speaker": "Red-Haired Shanks", "color": Color(0.86, 0.16, 0.22), "text": "Hahaha! Take the dock route to Shells Town to recruit your swordsman!"}],
			"enemies": ["EN_BUGGY"], "recruits": ["CHAR_SANJI"], "xp": 180
		},
		{
			"id": "QST_OP_SHELLS", "type": "RECRUIT", "franchise": "One Piece", "arc": "One Piece — Shells Town",
			"title": "2. Shells Town: Free the Pirate Hunter", "desc": "Defeat Marine Captain Morgan at the 153rd Branch courtyard to recruit Roronoa Zoro.",
			"location": "LOC_OP_SHELLS", "npc_id": "NPC_SHELLS_ZORO", "giver": "Roronoa Zoro (Courtyard)", "prereq": "",
			"bg": "res://art/cutscene_arlong.jpg",
			"intro_lines": [{"speaker": "Roronoa Zoro", "color": Color(0.14, 0.78, 0.36), "text": "Help me cut through Axe-Hand Morgan and I'll sail with you to the ends of the Grand Line!"}],
			"outro_lines": [{"speaker": "Roronoa Zoro", "color": Color(0.14, 0.78, 0.36), "text": "Three-Sword Style is yours, Captain! Next stop: Baratie and Arlong Park!"}],
			"enemies": ["EN_MARINE"], "recruits": ["CHAR_ZORO"], "xp": 210
		},
		{
			"id": "QST_OP_1", "type": "RECRUIT", "franchise": "One Piece", "arc": "One Piece — East Blue",
			"title": "3. Buggy's Raid on Arlong Park", "desc": "Repel Captain Buggy's multi-phase ambush at the Arlong Park docks.",
			"location": "LOC_OP_ARLONG", "npc_id": "NPC_ZORO", "giver": "Roronoa Zoro", "prereq": "",
			"bg": "res://art/cutscene_arlong.jpg",
			"intro_lines": [
				{"speaker": "Roronoa Zoro", "color": Color(0.14, 0.78, 0.36), "text": "Oi Straw Hat! Captain Buggy is trying to raid the Arlong Park docks while Arlong is inside!"},
				{"speaker": "Captain Buggy", "color": Color(0.88, 0.22, 0.28), "text": "WHO ARE YOU CALLING BIG RED NOSE?! Eat my Bara Bara Cannon!"}
			],
			"outro_lines": [{"speaker": "Roronoa Zoro", "color": Color(0.14, 0.78, 0.36), "text": "Not bad, Captain! Let's go talk to Nami!"}],
			"enemies": ["EN_BUGGY"], "recruits": ["CHAR_ZORO"], "xp": 200
		},
		{
			"id": "QST_OP_2", "type": "BOSS", "franchise": "One Piece", "arc": "One Piece — Arlong Park",
			"title": "4. Arlong Park Climax", "desc": "Defeat Arlong (2-phase Boss) in the courtyard arena to free Nami.",
			"location": "LOC_OP_ARLONG", "npc_id": "NPC_NAMI", "giver": "Nami", "prereq": "QST_OP_1",
			"bg": "res://art/cutscene_arlong.jpg",
			"intro_lines": [
				{"speaker": "Nami", "color": Color(0.98, 0.56, 0.14), "text": "Luffy... Arlong broke his promise. Please help me stop him!"},
				{"speaker": "Arlong", "color": Color(0.16, 0.56, 0.88), "text": "Shahahaha! Mere humans challenging Fish-Man supremacy?!"}
			],
			"outro_lines": [{"speaker": "Nami", "color": Color(0.98, 0.56, 0.14), "text": "We're free! I'll navigate your crew all the way to Alabasta, Marineford, and Wano!"}],
			"enemies": ["EN_ARLONG", "EN_BUGGY"], "recruits": ["CHAR_NAMI"], "xp": 300
		},
		{
			"id": "QST_OP_ALABASTA", "type": "BOSS", "franchise": "One Piece", "arc": "One Piece — Alabasta",
			"title": "5. Alabasta: Desert King Crocodile", "desc": "Confront Sir Crocodile before Alubarna Royal Palace.",
			"location": "LOC_OP_ALABASTA", "npc_id": "NPC_ALABASTA_LAW", "giver": "Trafalgar Law", "prereq": "",
			"bg": "res://art/cutscene_arlong.jpg",
			"intro_lines": [{"speaker": "Trafalgar Law", "color": Color(0.94, 0.82, 0.24), "text": "Crocodile's sandstorm is engulfing Alubarna. Form an alliance with me to take him down."}],
			"outro_lines": [{"speaker": "Trafalgar Law", "color": Color(0.94, 0.82, 0.24), "text": "Our alliance holds. My ROOM is at your disposal, Straw Hat-ya."}],
			"enemies": ["EN_CROCODILE"], "recruits": ["CHAR_LAW"], "xp": 390
		},
		{
			"id": "QST_OP_WANO", "type": "BOSS", "franchise": "One Piece", "arc": "One Piece — Wano Country",
			"title": "6. Wano Country: Emperor Kaido", "desc": "Challenge Kaido of the Beasts in the Flower Capital to recruit Whitebeard!",
			"location": "LOC_OP_WANO", "npc_id": "NPC_WANO_WB", "giver": "Edward Newgate", "prereq": "",
			"bg": "res://art/cutscene_arlong.jpg",
			"intro_lines": [{"speaker": "Whitebeard", "color": Color(0.96, 0.96, 1.0), "text": "Gurararara! Show this old man if you can topple Kaido in Wano!"}],
			"outro_lines": [{"speaker": "Whitebeard", "color": Color(0.96, 0.96, 1.0), "text": "Gurararara! You carry the Will of D. I'll fight beside your crew!"}],
			"enemies": ["EN_KAIDO"], "recruits": ["CHAR_WHITEBEARD"], "xp": 650
		},
		{
			"id": "QST_NAR_1", "type": "RECRUIT", "franchise": "Naruto", "arc": "Naruto — Team 7",
			"title": "7. Konoha: Kakashi's Bell Test", "desc": "Pass Kakashi's teamwork test at Training Ground 7 to recruit Naruto & Sakura.",
			"location": "LOC_NAR_KONOHA", "npc_id": "NPC_KAKASHI", "giver": "Kakashi Hatake", "prereq": "",
			"bg": "res://art/cutscene_konoha.jpg",
			"intro_lines": [{"speaker": "Kakashi Hatake", "color": Color(0.24, 0.68, 0.92), "text": "Yo! Show me real teamwork in the Bell Test and Naruto & Sakura will join your squad."}],
			"outro_lines": [{"speaker": "Kakashi Hatake", "color": Color(0.24, 0.68, 0.92), "text": "You pass! Head east to the Land of Waves Bridge when you're ready for Zabuza."}],
			"enemies": ["EN_KAKASHI"], "recruits": ["CHAR_NARUTO", "CHAR_SAKURA"], "xp": 240
		},
		{
			"id": "QST_NAR_WAVES", "type": "MAIN", "franchise": "Naruto", "arc": "Naruto — Land of Waves",
			"title": "8. Land of Waves: Demon of the Mist", "desc": "Defeat Zabuza (2-phase Boss) & Haku on the Great Naruto Bridge.",
			"location": "LOC_NAR_WAVES", "npc_id": "NPC_ZABUZA_KAKASHI", "giver": "Kakashi (Great Bridge)", "prereq": "",
			"bg": "res://art/cutscene_konoha.jpg",
			"intro_lines": [
				{"speaker": "Zabuza Momochi", "color": Color(0.32, 0.58, 0.68), "text": "Hidden Mist Jutsu... None of you cross the Great Naruto Bridge alive!"},
				{"speaker": "Kakashi Hatake", "color": Color(0.24, 0.68, 0.92), "text": "Watch out for Haku's support ice needles and Zabuza's Water Dragon phase!"}
			],
			"outro_lines": [{"speaker": "Kakashi Hatake", "color": Color(0.24, 0.68, 0.92), "text": "The bridge is safe! My Sharingan and Lightning Blade are now at your command."}],
			"enemies": ["EN_ZABUZA", "EN_HAKU"], "recruits": ["CHAR_KAKASHI"], "xp": 350
		},
		{
			"id": "QST_NAR_CHUNIN", "type": "SIDE", "franchise": "Naruto", "arc": "Naruto — Chunin Exams",
			"title": "9. Chunin Exams: Gaara of the Sand", "desc": "Face Gaara in the Chunin Exams Arena.",
			"location": "LOC_NAR_CHUNIN", "npc_id": "NPC_CHUNIN_NARUTO", "giver": "Naruto Uzumaki", "prereq": "",
			"bg": "res://art/cutscene_konoha.jpg",
			"intro_lines": [{"speaker": "Naruto Uzumaki", "color": Color(0.98, 0.50, 0.08), "text": "Gaara is waiting in the Chunin Stadium! Let's show him the power of our bonds!"}],
			"outro_lines": [{"speaker": "Gaara of the Sand", "color": Color(0.84, 0.42, 0.24), "text": "Your strength comes from protecting friends... I will fight beside you."}],
			"enemies": ["EN_GAARA"], "recruits": ["CHAR_GAARA"], "xp": 310
		},
		{
			"id": "QST_NAR_ITACHI", "type": "BOSS", "franchise": "Naruto", "arc": "Naruto — Akatsuki",
			"title": "10. Valley of the End: Shadow of Sharingan", "desc": "Stand with Sasuke at Konoha or Valley of the End against Itachi Uchiha.",
			"location": "LOC_NAR_KONOHA", "npc_id": "NPC_SASUKE", "giver": "Sasuke Uchiha", "prereq": "QST_NAR_1",
			"bg": "res://art/cutscene_konoha.jpg",
			"intro_lines": [{"speaker": "Sasuke Uchiha", "color": Color(0.52, 0.28, 0.94), "text": "Itachi is here. Help me confront him and I will lend my strength to your team!"}],
			"outro_lines": [{"speaker": "Sasuke Uchiha", "color": Color(0.52, 0.28, 0.94), "text": "Hmph... Together we can surpass even the Akatsuki. I'm in."}],
			"enemies": ["EN_ITACHI"], "recruits": ["CHAR_SASUKE", "CHAR_ITACHI"], "xp": 390
		},
		{
			"id": "QST_DBZ_1", "type": "RECRUIT", "franchise": "Dragon Ball Z", "arc": "DBZ — Saiyan Saga",
			"title": "11. West City: Saiyan Showdown", "desc": "Team up with Goku against Prince Vegeta to recruit Goku & Piccolo.",
			"location": "LOC_DB_WESTCITY", "npc_id": "NPC_GOKU", "giver": "Son Goku", "prereq": "",
			"bg": "res://art/cutscene_westcity.jpg",
			"intro_lines": [
				{"speaker": "Son Goku", "color": Color(0.98, 0.46, 0.08), "text": "Whoa, your power level is awesome! Vegeta wants a spar — let's fight him together!"},
				{"speaker": "Vegeta", "color": Color(0.18, 0.38, 0.95), "text": "Kakarot! A Saiyan elite never backs down!"}
			],
			"outro_lines": [{"speaker": "Son Goku", "color": Color(0.98, 0.46, 0.08), "text": "That was awesome! Piccolo and I are joining your party!"}],
			"enemies": ["EN_VEGETA"], "recruits": ["CHAR_GOKU", "CHAR_PICCOLO"], "xp": 400
		},
		{
			"id": "QST_DBZ_2", "type": "BOSS", "franchise": "Dragon Ball Z", "arc": "DBZ — Android Saga",
			"title": "12. West City: Android 18 Duel", "desc": "Challenge Android 18 to recruit Android 18 & Future Trunks.",
			"location": "LOC_DB_WESTCITY", "npc_id": "NPC_A18", "giver": "Android 18", "prereq": "QST_DBZ_1",
			"bg": "res://art/cutscene_westcity.jpg",
			"intro_lines": [{"speaker": "Android 18", "color": Color(0.20, 0.64, 0.98), "text": "Beat me in combat and I'll join your squad. Don't expect me to tire out."}],
			"outro_lines": [{"speaker": "Android 18", "color": Color(0.20, 0.64, 0.98), "text": "Alright, you've got serious power. Future Trunks and I are with you."}],
			"enemies": ["EN_A18"], "recruits": ["CHAR_A18", "CHAR_TRUNKS"], "xp": 440
		},
		{
			"id": "QST_DBZ_NAMEK", "type": "BOSS", "franchise": "Dragon Ball Z", "arc": "DBZ — Namek Saga",
			"title": "13. Planet Namek: Emperor Frieza", "desc": "Confront Frieza (2-phase Boss) under Namek's emerald skies to recruit Gohan!",
			"location": "LOC_DB_NAMEK", "npc_id": "NPC_NAMEK_GOHAN", "giver": "Son Gohan", "prereq": "",
			"bg": "res://art/cutscene_westcity.jpg",
			"intro_lines": [{"speaker": "Son Gohan", "color": Color(0.55, 0.32, 0.96), "text": "Frieza is powering up to 100%! Please help me protect Planet Namek!"}],
			"outro_lines": [{"speaker": "Son Gohan", "color": Color(0.55, 0.32, 0.96), "text": "We stopped Frieza! I'm joining your crew!"}],
			"enemies": ["EN_FRIEZA"], "recruits": ["CHAR_GOHAN"], "xp": 540
		},
		{
			"id": "QST_CROSS_FINAL", "type": "CROSSOVER", "franchise": "Crossover Original", "arc": "Original Crossover — Dimensional Convergence",
			"title": "14. [CROSSOVER] Nexus Finale: Perfect Cell & Frieza", "desc": "Original crossover boss battle: stop 2-phase Perfect Cell and Frieza above The Nexus!",
			"location": "LOC_NEXUS", "npc_id": "NPC_VEGETA", "giver": "Vegeta (Nexus Vanguard)", "prereq": "",
			"bg": "res://art/cutscene_nexus.jpg",
			"intro_lines": [
				{"speaker": "Vegeta", "color": Color(0.18, 0.38, 0.95), "text": "The dimensional gateways are overloading! Frieza and Perfect Cell forged an alliance above The Nexus!"},
				{"speaker": "Perfect Cell", "color": Color(0.18, 0.78, 0.34), "text": "Pirates, shinobi, and Saiyans gathered in one arena... Witness my Perfection!"}
			],
			"outro_lines": [{"speaker": "Vegeta", "color": Color(0.18, 0.38, 0.95), "text": "Hmph! Worthy warriors indeed. Shanks, Madara, Frieza, and I recognize your leadership!"}],
			"enemies": ["EN_CELL", "EN_FRIEZA"], "recruits": ["CHAR_VEGETA", "CHAR_SHANKS", "CHAR_FRIEZA", "CHAR_MADARA"], "xp": 780
		}
	]

static func get_npcs() -> Array:
	return [
		# NEXUS HUB
		{"id": "NPC_TRAINER",       "name": "Nexus Sparring Bot",     "model": "enemy_buggy",  "location": "LOC_NEXUS",       "pos": Vector3(-11.0, 0, -9.0), "type": "QUEST", "quest_id": "QST_NEX_TRAIN"},
		{"id": "NPC_VEGETA",        "name": "Vegeta (Crossover)",     "model": "res://assets/characters/anu_v10_rigged/scenes/Vegeta.tscn",  "location": "LOC_NEXUS",       "pos": Vector3(0.0, 0, -10.0),  "type": "QUEST", "quest_id": "QST_CROSS_FINAL"},
		{"id": "MG_QUIZ",           "name": "Grand Line Anime Quiz",  "model": "res://assets/characters/anu_v10_rigged/scenes/Nami.tscn",    "location": "LOC_NEXUS",       "pos": Vector3(11.0, 0, 9.0),   "type": "MINIGAME_QUIZ"},
		# ONE PIECE WORLDS
		{"id": "NPC_FOOSHA_SHANKS", "name": "Shanks (Party's Bar)",   "model": "res://assets/characters/anu_v10_rigged/scenes/Shanks.tscn",    "location": "LOC_OP_FOOSHA",   "pos": Vector3(-4.0, 0, 4.0),   "type": "QUEST", "quest_id": "QST_OP_FOOSHA"},
		{"id": "NPC_SHELLS_ZORO",   "name": "Zoro (Execution Yard)",  "model": "hero_zoro",    "location": "LOC_OP_SHELLS",   "pos": Vector3(0.0, 0, -3.5),   "type": "QUEST", "quest_id": "QST_OP_SHELLS"},
		{"id": "NPC_ZORO",          "name": "Roronoa Zoro",           "model": "hero_zoro",    "location": "LOC_OP_ARLONG",   "pos": Vector3(-7.0, 0, 5.0),   "type": "QUEST", "quest_id": "QST_OP_1"},
		{"id": "NPC_NAMI",          "name": "Nami",                   "model": "res://assets/characters/anu_v10_rigged/scenes/Nami.tscn",    "location": "LOC_OP_ARLONG",   "pos": Vector3(6.5, 0, -5.0),   "type": "QUEST", "quest_id": "QST_OP_2"},
		{"id": "NPC_ALABASTA_LAW",  "name": "Trafalgar Law",          "model": "res://assets/characters/anu_v10_rigged/scenes/Trafalgar_Law.tscn",    "location": "LOC_OP_ALABASTA", "pos": Vector3(0.0, 0, -8.0),   "type": "QUEST", "quest_id": "QST_OP_ALABASTA"},
		{"id": "NPC_WANO_WB",       "name": "Whitebeard (Wano)",      "model": "res://assets/characters/anu_v10_rigged/scenes/Whitebeard.tscn",    "location": "LOC_OP_WANO",     "pos": Vector3(0.0, 0, -8.0),   "type": "QUEST", "quest_id": "QST_OP_WANO"},
		# NARUTO WORLDS
		{"id": "NPC_KAKASHI",       "name": "Kakashi (Bell Test)",    "model": "hero_kakashi", "location": "LOC_NAR_KONOHA",  "pos": Vector3(-10.0, 0, -8.0), "type": "QUEST", "quest_id": "QST_NAR_1"},
		{"id": "NPC_SASUKE",        "name": "Sasuke (Akatsuki)",      "model": "res://assets/characters/anu_v10_rigged/scenes/Sasuke.tscn",  "location": "LOC_NAR_KONOHA",  "pos": Vector3(4.0, 0, -24.0),  "type": "QUEST", "quest_id": "QST_NAR_ITACHI"},
		{"id": "MG_RAMEN",          "name": "Ichiraku Ramen Challenge","model": "hero_naruto", "location": "LOC_NAR_KONOHA",  "pos": Vector3(-17.0, 0.77, 9.0), "type": "MINIGAME_RAMEN"},
		{"id": "NPC_ZABUZA_KAKASHI","name": "Kakashi (Great Bridge)", "model": "hero_kakashi", "location": "LOC_NAR_WAVES",   "pos": Vector3(0.0, 0, -4.0),   "type": "QUEST", "quest_id": "QST_NAR_WAVES"},
		{"id": "NPC_CHUNIN_NARUTO", "name": "Naruto (Chunin Finals)", "model": "hero_naruto",  "location": "LOC_NAR_CHUNIN",  "pos": Vector3(0.0, 0, -8.0),   "type": "QUEST", "quest_id": "QST_NAR_CHUNIN"},
		# DRAGON BALL Z WORLDS
		{"id": "NPC_GOKU",          "name": "Son Goku",               "model": "hero_goku",    "location": "LOC_DB_WESTCITY", "pos": Vector3(-8.0, 0, 8.0),   "type": "QUEST", "quest_id": "QST_DBZ_1"},
		{"id": "NPC_A18",           "name": "Android 18",             "model": "res://assets/characters/anu_v10_rigged/scenes/Android_18.tscn",     "location": "LOC_DB_WESTCITY", "pos": Vector3(9.0, 0, -9.0),   "type": "QUEST", "quest_id": "QST_DBZ_2"},
		{"id": "MG_GRAVITY",        "name": "100x Gravity Training",  "model": "hero_goku",    "location": "LOC_DB_WESTCITY", "pos": Vector3(-14.0, 0, -8.0), "type": "MINIGAME_KI"},
		{"id": "NPC_NAMEK_GOHAN",   "name": "Son Gohan (Namek)",      "model": "res://assets/characters/anu_v10_rigged/scenes/Gohan.tscn",    "location": "LOC_DB_NAMEK",    "pos": Vector3(0.0, 0, -8.0),   "type": "QUEST", "quest_id": "QST_DBZ_NAMEK"}
	]

static func get_portals() -> Array:
	return [
		# NEXUS 3 FRANCHISE GATEWAYS
		{"label": "ONE PIECE: ARLONG PARK",  "from": "LOC_NEXUS",         "to": "LOC_OP_ARLONG",     "pos": Vector3(-16, 0, -2), "color": Color(0.06, 0.72, 0.96)},
		{"label": "NARUTO: KONOHA VILLAGE",  "from": "LOC_NEXUS",         "to": "LOC_NAR_KONOHA",    "pos": Vector3(0, 0, 18),   "color": Color(0.18, 0.84, 0.36)},
		{"label": "DBZ: WEST CITY",          "from": "LOC_NEXUS",         "to": "LOC_DB_WESTCITY",   "pos": Vector3(16, 0, -2),  "color": Color(0.98, 0.56, 0.14)},

		# ONE PIECE CONNECTED SEA ROUTES (ALL 10 WORLDS)
		{"label": "SAIL TO FOOSHA VILLAGE",  "from": "LOC_OP_ARLONG",     "to": "LOC_OP_FOOSHA",     "pos": Vector3(-16, 0, 10), "color": Color(0.10, 0.76, 0.98)},
		{"label": "SAIL TO ALABASTA",        "from": "LOC_OP_ARLONG",     "to": "LOC_OP_ALABASTA",   "pos": Vector3(16, 0, 10),  "color": Color(0.96, 0.74, 0.24)},
		{"label": "NEXUS HUB",               "from": "LOC_OP_ARLONG",     "to": "LOC_NEXUS",         "pos": Vector3(-2.0, 1.65, 11.0), "color": Color(0.88, 0.26, 0.78)},
		{"label": "SAIL TO SHELLS TOWN",     "from": "LOC_OP_FOOSHA",     "to": "LOC_OP_SHELLS",     "pos": Vector3(0, 0, 19.5), "color": Color(0.18, 0.58, 0.96)},
		{"label": "BACK TO ARLONG PARK",     "from": "LOC_OP_FOOSHA",     "to": "LOC_OP_ARLONG",     "pos": Vector3(-18, 0, 16), "color": Color(0.06, 0.72, 0.96)},
		{"label": "SAIL TO BARATIE",         "from": "LOC_OP_SHELLS",     "to": "LOC_OP_BARATIE",    "pos": Vector3(18, 0, 20),  "color": Color(0.16, 0.80, 0.92)},
		{"label": "BACK TO FOOSHA",          "from": "LOC_OP_SHELLS",     "to": "LOC_OP_FOOSHA",     "pos": Vector3(-18, 0, 20), "color": Color(0.28, 0.86, 0.44)},
		{"label": "SAIL TO ARLONG PARK",     "from": "LOC_OP_BARATIE",    "to": "LOC_OP_ARLONG",     "pos": Vector3(3.6, 1.2, 16.5), "color": Color(0.06, 0.72, 0.96)},
		{"label": "NEXUS HUB",               "from": "LOC_OP_BARATIE",    "to": "LOC_NEXUS",         "pos": Vector3(-3.6, 1.2, 16.5), "color": Color(0.88, 0.26, 0.78)},
		{"label": "SAIL TO ENIES LOBBY",     "from": "LOC_OP_ALABASTA",   "to": "LOC_OP_ENIES",      "pos": Vector3(18, 0, 22),  "color": Color(0.32, 0.68, 1.0)},
		{"label": "BACK TO ARLONG PARK",     "from": "LOC_OP_ALABASTA",   "to": "LOC_OP_ARLONG",     "pos": Vector3(-18, 0, 22), "color": Color(0.06, 0.72, 0.96)},
		{"label": "SAIL TO SABAODY",         "from": "LOC_OP_ENIES",      "to": "LOC_OP_SABAODY",    "pos": Vector3(0, 0, 26),   "color": Color(0.42, 0.92, 0.74)},
		{"label": "SAIL TO MARINEFORD",      "from": "LOC_OP_SABAODY",    "to": "LOC_OP_MARINEFORD", "pos": Vector3(18, 0, 20),  "color": Color(0.96, 0.34, 0.24)},
		{"label": "SAIL TO DRESSROSA",       "from": "LOC_OP_MARINEFORD", "to": "LOC_OP_DRESSROSA",  "pos": Vector3(20, 0, 18),  "color": Color(0.98, 0.78, 0.22)},
		{"label": "SAIL TO WANO COUNTRY",    "from": "LOC_OP_DRESSROSA",  "to": "LOC_OP_WANO",       "pos": Vector3(18, 0, 22),  "color": Color(0.96, 0.44, 0.72)},
		{"label": "NEXUS HUB",               "from": "LOC_OP_WANO",       "to": "LOC_NEXUS",         "pos": Vector3(0, 0, 24),   "color": Color(0.88, 0.26, 0.78)},

		# NARUTO CONNECTED SHINOBI ROUTES (ALL 6 WORLDS)
		{"label": "LAND OF WAVES BRIDGE",    "from": "LOC_NAR_KONOHA",    "to": "LOC_NAR_WAVES",     "pos": Vector3(24, 0, 18),  "color": Color(0.38, 0.78, 0.92)},
		{"label": "CHUNIN EXAMS STADIUM",    "from": "LOC_NAR_KONOHA",    "to": "LOC_NAR_CHUNIN",    "pos": Vector3(-24, 0, 18), "color": Color(0.96, 0.78, 0.22)},
		{"label": "NEXUS HUB",               "from": "LOC_NAR_KONOHA",    "to": "LOC_NEXUS",         "pos": Vector3(0, 0, 26),   "color": Color(0.88, 0.26, 0.78)},
		{"label": "BACK TO KONOHA",          "from": "LOC_NAR_WAVES",     "to": "LOC_NAR_KONOHA",    "pos": Vector3(-32, 0, 0),  "color": Color(0.18, 0.84, 0.36)},
		{"label": "TRAVEL TO SUNAGAKURE",    "from": "LOC_NAR_CHUNIN",    "to": "LOC_NAR_SUNA",      "pos": Vector3(18, 0, 20),  "color": Color(0.94, 0.70, 0.34)},
		{"label": "BACK TO KONOHA",          "from": "LOC_NAR_CHUNIN",    "to": "LOC_NAR_KONOHA",    "pos": Vector3(-18, 0, 20), "color": Color(0.18, 0.84, 0.36)},
		{"label": "VALLEY OF THE END",       "from": "LOC_NAR_SUNA",      "to": "LOC_NAR_VALLEY",    "pos": Vector3(0, 0, 22),   "color": Color(0.24, 0.64, 0.96)},
		{"label": "FIVE KAGE SUMMIT",        "from": "LOC_NAR_VALLEY",    "to": "LOC_NAR_KAGE",      "pos": Vector3(0, 0, 22),   "color": Color(0.82, 0.88, 0.98)},
		{"label": "NEXUS HUB",               "from": "LOC_NAR_KAGE",      "to": "LOC_NEXUS",         "pos": Vector3(0, 0, 22),   "color": Color(0.88, 0.26, 0.78)},

		# DRAGON BALL Z CONNECTED ROUTES (ALL 6 WORLDS)
		{"label": "FLY TO MOUNT PAOZU",      "from": "LOC_DB_WESTCITY",   "to": "LOC_DB_PAOZU",      "pos": Vector3(-20, 0, 18), "color": Color(0.28, 0.84, 0.36)},
		{"label": "WORLD MARTIAL ARTS",      "from": "LOC_DB_WESTCITY",   "to": "LOC_DB_TOURNAMENT", "pos": Vector3(20, 0, 18),  "color": Color(0.98, 0.76, 0.16)},
		{"label": "NEXUS HUB",               "from": "LOC_DB_WESTCITY",   "to": "LOC_NEXUS",         "pos": Vector3(0, 0, 20),   "color": Color(0.88, 0.26, 0.78)},
		{"label": "FLY TO KAME HOUSE",       "from": "LOC_DB_PAOZU",      "to": "LOC_DB_KAME",       "pos": Vector3(0, 0, 22),   "color": Color(0.12, 0.78, 0.96)},
		{"label": "BACK TO WEST CITY",       "from": "LOC_DB_KAME",       "to": "LOC_DB_WESTCITY",   "pos": Vector3(0, 0, 16),   "color": Color(0.98, 0.56, 0.14)},
		{"label": "SPACESHIP TO NAMEK",      "from": "LOC_DB_TOURNAMENT", "to": "LOC_DB_NAMEK",      "pos": Vector3(18, 0, 18),  "color": Color(0.22, 0.88, 0.56)},
		{"label": "CELL GAMES ARENA",        "from": "LOC_DB_NAMEK",      "to": "LOC_DB_CELL_ARENA", "pos": Vector3(0, 0, 22),   "color": Color(0.36, 0.92, 0.36)},
		{"label": "NEXUS HUB",               "from": "LOC_DB_CELL_ARENA", "to": "LOC_NEXUS",         "pos": Vector3(0, 0, 22),   "color": Color(0.88, 0.26, 0.78)},

		# BLEACH CONNECTED REALMS (ALL 4 WORLDS + NEXUS GATEWAY)
		{"label": "BLEACH: KARAKURA TOWN",   "from": "LOC_NEXUS",          "to": "LOC_BL_KARAKURA",    "pos": Vector3(0, 0, -18),   "color": Color(0.96, 0.44, 0.12)},
		{"label": "SENKAIMON: SEIREITEI",    "from": "LOC_BL_KARAKURA",    "to": "LOC_BL_SEIREITEI",   "pos": Vector3(24, 0, 18),   "color": Color(0.88, 0.94, 1.0)},
		{"label": "NEXUS HUB",               "from": "LOC_BL_KARAKURA",    "to": "LOC_NEXUS",          "pos": Vector3(-24, 0, 18),  "color": Color(0.88, 0.26, 0.78)},
		{"label": "GARGANTA: HUECO MUNDO",   "from": "LOC_BL_SEIREITEI",   "to": "LOC_BL_HUECO",       "pos": Vector3(24, 0, 18),   "color": Color(0.24, 0.72, 1.0)},
		{"label": "BACK TO KARAKURA TOWN",   "from": "LOC_BL_SEIREITEI",   "to": "LOC_BL_KARAKURA",    "pos": Vector3(-24, 0, 18),  "color": Color(0.96, 0.44, 0.12)},
		{"label": "ENTER INNER WORLD",       "from": "LOC_BL_HUECO",       "to": "LOC_BL_INNER_WORLD", "pos": Vector3(24, 0, 18),   "color": Color(0.56, 0.32, 0.96)},
		{"label": "BACK TO SEIREITEI",       "from": "LOC_BL_HUECO",       "to": "LOC_BL_SEIREITEI",   "pos": Vector3(-24, 0, 18),  "color": Color(0.88, 0.94, 1.0)},
		{"label": "RETURN TO KARAKURA",      "from": "LOC_BL_INNER_WORLD", "to": "LOC_BL_KARAKURA",    "pos": Vector3(-22, 0, 20),  "color": Color(0.96, 0.44, 0.12)},
		{"label": "NEXUS HUB",               "from": "LOC_BL_INNER_WORLD", "to": "LOC_NEXUS",          "pos": Vector3(22, 0, 20),   "color": Color(0.88, 0.26, 0.78)}
	]

static func get_dragon_balls() -> Array:
	return [
		{"id": "DB_1", "stars": 1, "location": "LOC_NEXUS",       "pos": Vector3(-10.0, 0.85, 8.0)},
		{"id": "DB_2", "stars": 2, "location": "LOC_OP_FOOSHA",   "pos": Vector3(12.0, 0.8, 10.0)},
		{"id": "DB_3", "stars": 3, "location": "LOC_OP_ARLONG",   "pos": Vector3(-13.0, 0.80, -7.0)},
		{"id": "DB_4", "stars": 4, "location": "LOC_NAR_KONOHA",  "pos": Vector3(-22.0, 0.8, -14.0)},
		{"id": "DB_5", "stars": 5, "location": "LOC_NAR_WAVES",   "pos": Vector3(-14.0, 0.8, 0.0)},
		{"id": "DB_6", "stars": 6, "location": "LOC_DB_WESTCITY", "pos": Vector3(14.0, 0.0, 8.0)},
		{"id": "DB_7", "stars": 7, "location": "LOC_DB_NAMEK",    "pos": Vector3(14.0, 0.8, -10.0)}
	]

static func get_treasures() -> Array:
	return [
		{"id": "TR_NEXUS_1",    "name": "Nexus Starlight Chest",    "location": "LOC_NEXUS",       "pos": Vector3(12.0, 0.6, -12.0), "xp": 120, "bonus_hp": 15, "bonus_atk": 2},
		{"id": "TR_FOOSHA_1",   "name": "Shanks' Treasure Chest",   "location": "LOC_OP_FOOSHA",   "pos": Vector3(16.0, 0.6, -14.0), "xp": 150, "bonus_hp": 15, "bonus_atk": 3},
		{"id": "TR_ARLONG_1",   "name": "Nami's Tangerine Stash",   "location": "LOC_OP_ARLONG",   "pos": Vector3(14.0, 0.6, 8.0),   "xp": 180, "bonus_hp": 20, "bonus_atk": 3},
		{"id": "TR_ALABASTA_1", "name": "Alubarna Royal Relic",     "location": "LOC_OP_ALABASTA", "pos": Vector3(16.0, 0.6, 12.0),  "xp": 240, "bonus_hp": 25, "bonus_atk": 4},
		{"id": "TR_KONOHA_1",   "name": "Hokage Secret Scroll",     "location": "LOC_NAR_KONOHA",  "pos": Vector3(21.0, 1.35, -15.0),"xp": 180, "bonus_hp": 20, "bonus_atk": 3},
		{"id": "TR_WAVES_1",    "name": "Mist Shinobi Cache",       "location": "LOC_NAR_WAVES",   "pos": Vector3(18.0, 0.6, 4.0),   "xp": 210, "bonus_hp": 20, "bonus_atk": 4},
		{"id": "TR_VALLEY_1",   "name": "Sage Heritage Scroll",     "location": "LOC_NAR_VALLEY",  "pos": Vector3(-12.0, 0.6, 6.0),  "xp": 280, "bonus_hp": 30, "bonus_atk": 5},
		{"id": "TR_WESTCITY_1", "name": "Capsule Corp Supply Pod",  "location": "LOC_DB_WESTCITY", "pos": Vector3(-16.0, 0.6, -12.0),"xp": 200, "bonus_hp": 20, "bonus_atk": 4},
		{"id": "TR_NAMEK_1",    "name": "Namekian Elder Relic",     "location": "LOC_DB_NAMEK",    "pos": Vector3(-15.0, 0.10, 7.0), "xp": 280, "bonus_hp": 30, "bonus_atk": 5}
	]

static func get_landmarks() -> Array:
	return [
		{"id": "LM_NEXUS_PLAZA",  "name": "Interdimensional Compass",  "location": "LOC_NEXUS",       "pos": Vector3(0.0, 0.5, 0.0),    "xp": 80},
		{"id": "LM_FOOSHA_MILL",  "name": "Foosha Hilltop Windmill",   "location": "LOC_OP_FOOSHA",   "pos": Vector3(2.0, 0.5, -18.0),  "xp": 100},
		{"id": "LM_KONOHA_RAMEN", "name": "Ichiraku Ramen Stand",      "location": "LOC_NAR_KONOHA",  "pos": Vector3(14.5, 0.5, -8.0),  "xp": 100},
		{"id": "LM_WAVES_BRIDGE", "name": "Great Naruto Bridge Arch",  "location": "LOC_NAR_WAVES",   "pos": Vector3(0.0, 0.5, 0.0),    "xp": 120},
		{"id": "LM_NAMEK_GURU",   "name": "Grand Elder Guru's House",  "location": "LOC_DB_NAMEK",    "pos": Vector3(0.0, 0.5, -14.0),  "xp": 150},
		{"id": "LM_CELL_RING",    "name": "Cell Games Tiled Ring",     "location": "LOC_DB_CELL_ARENA","pos": Vector3(0.0, 0.5, 0.0),   "xp": 150}
	]
