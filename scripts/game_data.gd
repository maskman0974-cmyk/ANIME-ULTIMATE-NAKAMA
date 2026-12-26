class_name ANUData
extends RefCounted

static func calc_damage(atk: float, power: float, def_val: float, guarding: bool) -> int:
	var raw := maxf(0.0, atk) * maxf(0.0, power)
	var def_factor := 100.0 / (100.0 + 1.5 * maxf(0.0, def_val))
	var dmg := raw * def_factor * randf_range(0.94, 1.08)
	if guarding:
		dmg *= 0.48
	return max(1, int(round(dmg)))

static func get_heroes() -> Array:
	return [
		{
			"id": "LUFFY", "name": "Monkey D. Luffy", "title": "Toekomstige Piratenkoning", "anime": "One Piece",
			"role": "Striker", "element": "Gomu / Haki", "model": "hero_luffy",
			"max_hp": 220, "atk": 34, "def": 16, "spd": 88, "sp_max": 100, "color": Color(0.95, 0.20, 0.22),
			"bio": "Kapitein van de Straw Hat Pirates die de Gomu Gomu no Mi at. Hij geeft nooit op voor zijn nakama en droomt ervan de One Piece te vinden.",
			"recruit_hint": "Starter-kapitein (direct beschikbaar)",
			"moves": [
				{"name": "Gum-Gum Pistol", "power": 1.20, "cost": 0, "fx": "punch", "aoe": false, "desc": "Uitgerekte rubberstoot met directe impact."},
				{"name": "Gum-Gum Gatling", "power": 1.55, "cost": 25, "fx": "gatling", "aoe": true, "desc": "Razendsnelle regen van vuisten op alle vijanden."},
				{"name": "Gear 2: Red Hawk", "power": 2.45, "cost": 55, "fx": "beam", "aoe": false, "desc": "Vurige Gear 2 explosie-aanval met enorme kracht!"}
			]
		},
		{
			"id": "ZORO", "name": "Roronoa Zoro", "title": "Piratenjager (Santoryu)", "anime": "One Piece",
			"role": "Zwaardvechter", "element": "Staal / Wind", "model": "hero_zoro",
			"max_hp": 235, "atk": 40, "def": 18, "spd": 84, "sp_max": 100, "color": Color(0.14, 0.78, 0.36),
			"bio": "Meester van de Drie-Zwaarden-Stijl (Santoryu) en Luffy's rechterhand. Zijn doel is de sterkste zwaardvechter ter wereld te worden.",
			"recruit_hint": "Voltooi East Blue Arc: versla Buggy in Arlong Park",
			"moves": [
				{"name": "Oni Giri", "power": 1.28, "cost": 0, "fx": "slash", "aoe": false, "desc": "Bliksemsnelle kruislingse drie-zwaarden-houw."},
				{"name": "Santoryu Tatsumaki", "power": 1.60, "cost": 28, "fx": "slash", "aoe": true, "desc": "Drakentornado van zwaardwind die iedereen raakt."},
				{"name": "Ashura: Ichibugin", "power": 2.60, "cost": 58, "fx": "slash", "aoe": false, "desc": "Negen-zwaarden illusie-eindslag met kritieke schade!"}
			]
		},
		{
			"id": "NAMI", "name": "Nami", "title": "Cat Burglar & Navigator", "anime": "One Piece",
			"role": "Tacticus / Bliksem", "element": "Bliksem / Weer", "model": "hero_nami",
			"max_hp": 185, "atk": 33, "def": 14, "spd": 92, "sp_max": 100, "color": Color(0.98, 0.56, 0.14),
			"bio": "Geniale navigator van de Straw Hats die met haar Clima-Tact onweer, stormen en bliksem oproept op het slagveld.",
			"recruit_hint": "Versla Arlong in de Arlong Park Climax",
			"moves": [
				{"name": "Clima Strike", "power": 1.15, "cost": 0, "fx": "lightning", "aoe": false, "desc": "Gerichte elektrische schok uit de Clima-Tact."},
				{"name": "Thunderbolt Tempo", "power": 1.70, "cost": 28, "fx": "lightning", "aoe": true, "desc": "Roept donkere donderwolken op boven alle vijanden."},
				{"name": "Zeus Breeze Tempo", "power": 2.40, "cost": 55, "fx": "lightning", "aoe": true, "desc": "Enorme bliksemstorm die het hele veld raakt!"}
			]
		},
		{
			"id": "NARUTO", "name": "Naruto Uzumaki", "title": "Nummer 1 Onvoorspelbare Ninja", "anime": "Naruto",
			"role": "All-Rounder", "element": "Wind / Chakra", "model": "hero_naruto",
			"max_hp": 225, "atk": 36, "def": 16, "spd": 90, "sp_max": 100, "color": Color(0.98, 0.50, 0.08),
			"bio": "Ninja uit Konoha met de Nine-Tails in zich. Met Kage Bunshin no Jutsu en Rasengan beschermt hij zijn vrienden — dattebayo!",
			"recruit_hint": "Doorsta Kakashi's Belletjestest in Konoha",
			"moves": [
				{"name": "Uzumaki Barrage", "power": 1.18, "cost": 0, "fx": "punch", "aoe": false, "desc": "Acrobatische taijutsu-combinatie."},
				{"name": "Kage Bunshin Barrage", "power": 1.72, "cost": 28, "fx": "clones", "aoe": true, "desc": "6 schaduwklonen bestormen de vijand van alle kanten!"},
				{"name": "Wind Style: Rasenshuriken", "power": 2.55, "cost": 55, "fx": "beam", "aoe": false, "desc": "Enorme draaiende chakra-shuriken vol windkracht!"}
			]
		},
		{
			"id": "KAKASHI", "name": "Kakashi Hatake", "title": "Copy Ninja van de Sharingan", "anime": "Naruto",
			"role": "Tacticus / Speedster", "element": "Bliksem", "model": "hero_kakashi",
			"max_hp": 215, "atk": 38, "def": 18, "spd": 95, "sp_max": 100, "color": Color(0.24, 0.68, 0.92),
			"bio": "Jonin-leider van Team 7 die meer dan duizend jutsu heeft gekopieerd. Beroemd om zijn vlijmscherpe Raikiri (Lightning Blade).",
			"recruit_hint": "Versla Zabuza Momochi in Konoha",
			"moves": [
				{"name": "Kunai Flurry", "power": 1.22, "cost": 0, "fx": "slash", "aoe": false, "desc": "Snelle kunai-combo vanuit de schaduw."},
				{"name": "Raikiri (Lightning Blade)", "power": 2.00, "cost": 30, "fx": "chidori", "aoe": false, "desc": "Geconcentreerde bliksem in de hand die dwars door verdediging snijdt."},
				{"name": "Kamui Vortex", "power": 2.45, "cost": 55, "fx": "beam", "aoe": true, "desc": "Mangekyo Sharingan dimensiekolk die vijanden verscheurt!"}
			]
		},
		{
			"id": "SASUKE", "name": "Sasuke Uchiha", "title": "Laatste Uchiha Prodigy", "anime": "Naruto",
			"role": "Assassin", "element": "Bliksem / Vuur", "model": "hero_sasuke",
			"max_hp": 210, "atk": 42, "def": 16, "spd": 96, "sp_max": 100, "color": Color(0.52, 0.28, 0.94),
			"bio": "Geniale ninja van de Uchiha-clan met de Sharingan. Combineert zijn Kusanagi-zwaard met dodelijke Chidori-bliksem.",
			"recruit_hint": "Versla Itachi Uchiha in Konoha",
			"moves": [
				{"name": "Kusanagi Slash", "power": 1.25, "cost": 0, "fx": "slash", "aoe": false, "desc": "Snelle zwaardhouw met Sharingan-precisie."},
				{"name": "Chidori Nagashi", "power": 1.80, "cost": 30, "fx": "chidori", "aoe": true, "desc": "Paarse bliksemgolf die alle tegenstanders verlamt."},
				{"name": "Susanoo: Indra's Arrow", "power": 2.68, "cost": 60, "fx": "lightning", "aoe": false, "desc": "Ultieme bliksempijl uit het Susanoo-harnas!"}
			]
		},
		{
			"id": "GOKU", "name": "Son Goku", "title": "Aardse Super Saiyan", "anime": "Dragon Ball Z",
			"role": "Powerhouse", "element": "Ki / Energie", "model": "hero_goku",
			"max_hp": 250, "atk": 43, "def": 19, "spd": 94, "sp_max": 100, "color": Color(0.98, 0.46, 0.08),
			"bio": "Op Aarde opgegroeide Saiyan die altijd traint om sterker te worden. Zijn legendarische Kamehameha kan planeten doen schudden.",
			"recruit_hint": "Versla Prins Vegeta in West City",
			"moves": [
				{"name": "Meteor Smash", "power": 1.25, "cost": 0, "fx": "punch", "aoe": false, "desc": "Super-snelle Saiyan vechtsport-combinatie."},
				{"name": "Kamehameha", "power": 2.12, "cost": 32, "fx": "beam", "aoe": false, "desc": "Iconische blauwe Ki-energiestraal dwars door de arena!"},
				{"name": "Super Spirit Bomb", "power": 2.75, "cost": 62, "fx": "beam", "aoe": true, "desc": "Verzamelt energie van alle werelden voor een mega-explosie!"}
			]
		},
		{
			"id": "A18", "name": "Android 18", "title": "Oneindige Energie Android", "anime": "Dragon Ball Z",
			"role": "Tank / Striker", "element": "Ki / Cyber", "model": "hero_a18",
			"max_hp": 225, "atk": 39, "def": 21, "spd": 91, "sp_max": 100, "color": Color(0.20, 0.64, 0.98),
			"bio": "Gebouwd door Dr. Gero met een oneindige energie-reactor. Koelbloedig, razendsnel en keihard in gevechten.",
			"recruit_hint": "Versla Android 18 in het Tenkaichi-toernooi in West City",
			"moves": [
				{"name": "Sadistic Dance", "power": 1.24, "cost": 0, "fx": "punch", "aoe": false, "desc": "Genadeloze combinatie van trappen en stoten."},
				{"name": "Infinity Power Blitz", "power": 1.75, "cost": 26, "fx": "beam", "aoe": true, "desc": "Gouden Ki-bollen die het hele veld bestoken."},
				{"name": "Accel Dance Nova", "power": 2.52, "cost": 52, "fx": "beam", "aoe": false, "desc": "Explosieve energie-ontlading op volle reactor-kracht!"}
			]
		},
		{
			"id": "VEGETA", "name": "Vegeta", "title": "Prins der Saiyans", "anime": "Dragon Ball Z",
			"role": "Powerhouse", "element": "Ki / Trots", "model": "hero_vegeta",
			"max_hp": 245, "atk": 46, "def": 20, "spd": 93, "sp_max": 100, "color": Color(0.18, 0.38, 0.95),
			"bio": "Trotse Saiyan-prins en eeuwige rivaal van Goku. Zijn Galick Gun en Final Flash behoren tot de krachtigste aanvallen in het universum.",
			"recruit_hint": "Versla Perfect Cell & Frieza in de Nexus Citadel Finale",
			"moves": [
				{"name": "Saiyan Rush", "power": 1.28, "cost": 0, "fx": "punch", "aoe": false, "desc": "Explosieve reeks Saiyan-slagen."},
				{"name": "Galick Gun", "power": 2.05, "cost": 30, "fx": "beam", "aoe": false, "desc": "Paarse vernietigingsstraal uit de Saiyan Saga!"},
				{"name": "FINAL FLASH!", "power": 2.85, "cost": 62, "fx": "beam", "aoe": true, "desc": "Verblindende gouden superstraal die alles wegvaagt!"}
			]
		}
	]

static func get_enemies() -> Dictionary:
	return {
		"EN_BUGGY": {
			"id": "EN_BUGGY", "name": "Kapitein Buggy", "title": "De Ster-Clown Piraat", "anime": "One Piece",
			"role": "Vijand", "element": "Bara Bara", "model": "enemy_buggy",
			"hp": 165, "atk": 21, "def": 10, "spd": 74, "color": Color(0.88, 0.22, 0.28),
			"move": "Bara Bara Cannon", "fx": "gatling",
			"bio": "Luidruchtige piratenkapitein met de Bara Bara no Mi die zijn lichaam in stukken kan splitsen en Buggy Balls afvuurt.",
			"where": "Arlong Park (Missie 1 & 2)"
		},
		"EN_ARLONG": {
			"id": "EN_ARLONG", "name": "Arlong", "title": "Zaaghaai-Visman Kapitein", "anime": "One Piece",
			"role": "Arc Boss", "element": "Water / Staal", "model": "enemy_arlong",
			"hp": 275, "atk": 29, "def": 16, "spd": 78, "color": Color(0.16, 0.56, 0.88),
			"move": "Kiribachi Shark Slash", "fx": "slash",
			"bio": "Meester van Arlong Park met tien keer de kracht van een mens en zijn gevreesde getande Kiribachi-zwaard.",
			"where": "Arlong Park (Missie 2: Arlong Park Climax)"
		},
		"EN_KAKASHI": {
			"id": "EN_KAKASHI", "name": "Kakashi (Belletjestest)", "title": "Jonin Examinator", "anime": "Naruto",
			"role": "Rivaal / Test", "element": "Bliksem", "model": "hero_kakashi",
			"hp": 210, "atk": 25, "def": 14, "spd": 92, "color": Color(0.24, 0.68, 0.92),
			"move": "Lightning Blade Test", "fx": "chidori",
			"bio": "Test jonge teams met zijn beroemde belletjesproef om te zien of ze echt als team kunnen samenwerken.",
			"where": "Konoha (Missie 3: Belletjestest)"
		},
		"EN_ZABUZA": {
			"id": "EN_ZABUZA", "name": "Zabuza Momochi", "title": "Demon van de Verborgen Mist", "anime": "Naruto",
			"role": "Arc Boss", "element": "Mist / Staal", "model": "enemy_zabuza",
			"hp": 280, "atk": 31, "def": 16, "spd": 82, "color": Color(0.32, 0.58, 0.68),
			"move": "Executioner's Cleave", "fx": "slash",
			"bio": "Een van de Zeven Zwaardvechters van de Mist met het reusachtige Kubikiribocho-zwaard.",
			"where": "Konoha (Missie 4: Land of Waves)"
		},
		"EN_ITACHI": {
			"id": "EN_ITACHI", "name": "Itachi Uchiha", "title": "Akatsuki Mangekyo Meester", "anime": "Naruto",
			"role": "Arc Boss", "element": "Vuur / Genjutsu", "model": "enemy_itachi",
			"hp": 320, "atk": 35, "def": 18, "spd": 96, "color": Color(0.86, 0.14, 0.18),
			"move": "Tsukuyomi Amaterasu", "fx": "beam",
			"bio": "Mysterieus Akatsuki-lid met de dodelijke Mangekyo Sharingan en zwarte Amaterasu-vlammen.",
			"where": "Konoha (Missie 5: Akatsuki)"
		},
		"EN_VEGETA": {
			"id": "EN_VEGETA", "name": "Vegeta (Saiyan Saga)", "title": "Elite Saiyan Krijger", "anime": "Dragon Ball Z",
			"role": "Rivaal Boss", "element": "Ki", "model": "hero_vegeta",
			"hp": 305, "atk": 34, "def": 18, "spd": 90, "color": Color(0.18, 0.38, 0.95),
			"move": "Galick Gun", "fx": "beam",
			"bio": "Geland op Aarde op zoek naar de Dragon Balls en een waardige tegenstander om zijn trots te bewijzen.",
			"where": "West City (Missie 6: Saiyan Invasie)"
		},
		"EN_A18": {
			"id": "EN_A18", "name": "Android 18 (Duel)", "title": "Red Ribbon Android", "anime": "Dragon Ball Z",
			"role": "Rivaal Boss", "element": "Ki / Cyber", "model": "hero_a18",
			"hp": 290, "atk": 33, "def": 19, "spd": 89, "color": Color(0.20, 0.64, 0.98),
			"move": "Infinity Power Blitz", "fx": "beam",
			"bio": "Daagt je team uit in de Tenkaichi Budokai-ring om te testen of jullie de kracht van een Android aankunnen.",
			"where": "West City (Missie 7: Android Saga)"
		},
		"EN_FRIEZA": {
			"id": "EN_FRIEZA", "name": "Frieza (Final Form)", "title": "Keizer van het Universum", "anime": "Dragon Ball Z",
			"role": "Eindbaas", "element": "Ki / Vernietiging", "model": "enemy_frieza",
			"hp": 335, "atk": 36, "def": 18, "spd": 94, "color": Color(0.68, 0.24, 0.88),
			"move": "Death Beam", "fx": "beam",
			"bio": "Gevreesde galactische tiran in zijn slanke, razendsnelle Final Form met dodelijke Death Beams.",
			"where": "Nexus Citadel (Missie 8: Crossover Finale)"
		},
		"EN_CELL": {
			"id": "EN_CELL", "name": "Perfect Cell", "title": "De Ultieme Bio-Android", "anime": "Dragon Ball Z",
			"role": "Eindbaas", "element": "Solar Ki", "model": "enemy_cell",
			"hp": 395, "atk": 39, "def": 20, "spd": 95, "color": Color(0.18, 0.78, 0.34),
			"move": "Solar Kamehameha", "fx": "beam",
			"bio": "Gecreëerd uit de cellen van Goku, Vegeta, Piccolo en Frieza. Heerst in zijn perfecte vorm boven de Nexus Citadel.",
			"where": "Nexus Citadel (Missie 8: Crossover Finale)"
		}
	}

static func get_missions() -> Array:
	return [
		{
			"id": "MIS_OP_1", "arc": "One Piece — East Blue", "title": "1. Buggy's Overval op Arlong Park",
			"world": "WORLD_ARLONG", "npc_id": "NPC_ZORO", "giver": "Roronoa Zoro",
			"bg": "res://art/cutscene_arlong.jpg",
			"intro_lines": [
				{"speaker": "Roronoa Zoro", "color": Color(0.14, 0.78, 0.36), "text": "Hé strohoed! Goed dat je er bent. Kapitein Buggy probeert de kade van Arlong Park te plunderen!"},
				{"speaker": "Monkey D. Luffy", "color": Color(0.95, 0.20, 0.22), "text": "Shishishi! Die clown met die rode neus weer?! Ik sla hem dwars de zee in!"},
				{"speaker": "Kapitein Buggy", "color": Color(0.88, 0.22, 0.28), "text": "WIE NOEM JE DAAR ROODNEUS?! Mijn Bara Bara Cannon blaast jullie allebei weg!"},
				{"speaker": "Roronoa Zoro", "color": Color(0.14, 0.78, 0.36), "text": "Help me Buggy te verslaan in de binnenplaats-arena, dan sluit ik me officieel aan bij jouw bemanning!"}
			],
			"outro_lines": [
				{"speaker": "Kapitein Buggy", "color": Color(0.88, 0.22, 0.28), "text": "Gaaah! Dit was alleen maar een strategische terugtocht!"},
				{"speaker": "Roronoa Zoro", "color": Color(0.14, 0.78, 0.36), "text": "Niet slecht, kapitein! Vanaf nu vecht ik aan jouw zijde. Praat straks met Nami bij de pagode!"}
			],
			"enemies": ["EN_BUGGY"], "recruit": "ZORO", "xp": 150
		},
		{
			"id": "MIS_OP_2", "arc": "One Piece — Arlong Park", "title": "2. Arlong Park Climax: Arlong",
			"world": "WORLD_ARLONG", "npc_id": "NPC_NAMI", "giver": "Nami",
			"bg": "res://art/cutscene_arlong.jpg",
			"intro_lines": [
				{"speaker": "Nami", "color": Color(0.98, 0.56, 0.14), "text": "Luffy... Arlong heeft mijn belofte verbroken. Hij houdt het hele dorp gevangen vanuit deze toren!"},
				{"speaker": "Monkey D. Luffy", "color": Color(0.95, 0.20, 0.22), "text": "Zet mijn strohoed maar even op, Nami. Niemand mag mijn navigator laten huilen!"},
				{"speaker": "Arlong", "color": Color(0.16, 0.56, 0.88), "text": "Shahahaha! Simpele mensen denken dat ze de sterkste visman kunnen verslaan?! Kom maar op!"}
			],
			"outro_lines": [
				{"speaker": "Nami", "color": Color(0.98, 0.56, 0.14), "text": "Het is eindelijk voorbij... Dank je wel, Luffy! Ik vaar met jullie mee naar alle werelden!"},
				{"speaker": "Monkey D. Luffy", "color": Color(0.95, 0.20, 0.22), "text": "Yosh! Op naar het ninja-dorp Konoha via de Nexus!"}
			],
			"enemies": ["EN_ARLONG", "EN_BUGGY"], "recruit": "NAMI", "xp": 240
		},
		{
			"id": "MIS_NAR_1", "arc": "Naruto — Team 7", "title": "3. Konoha: Kakashi's Belletjestest",
			"world": "WORLD_KONOHA", "npc_id": "NPC_KAKASHI", "giver": "Kakashi Hatake",
			"bg": "res://art/cutscene_konoha.jpg",
			"intro_lines": [
				{"speaker": "Kakashi Hatake", "color": Color(0.24, 0.68, 0.92), "text": "Yo! Jullie moeten de reizigers uit de Nexus zijn. Voordat Naruto met jullie mee mag, heb ik een kleine test."},
				{"speaker": "Naruto Uzumaki", "color": Color(0.98, 0.50, 0.08), "text": "Hé Kakashi-sensei! Niet weer die belletjestest! Ik ben allang klaar voor echte actie, dattebayo!"},
				{"speaker": "Kakashi Hatake", "color": Color(0.24, 0.68, 0.92), "text": "Wie zijn kameraden in de steek laat is erger dan uitschot. Laat jullie teamwerk zien in de Chunin-arena!"}
			],
			"outro_lines": [
				{"speaker": "Kakashi Hatake", "color": Color(0.24, 0.68, 0.92), "text": "Indrukwekkend teamwerk. Jullie zijn geslaagd!"},
				{"speaker": "Naruto Uzumaki", "color": Color(0.98, 0.50, 0.08), "text": "JA! Ik zit in het team! Kom op, laten we straks ook ramen eten bij Ichiraku!"}
			],
			"enemies": ["EN_KAKASHI"], "recruit": "NARUTO", "xp": 220
		},
		{
			"id": "MIS_NAR_2", "arc": "Naruto — Land of Waves", "title": "4. De Demon van de Mist: Zabuza",
			"world": "WORLD_KONOHA", "npc_id": "NPC_NARUTO", "giver": "Naruto Uzumaki",
			"bg": "res://art/cutscene_konoha.jpg",
			"intro_lines": [
				{"speaker": "Naruto Uzumaki", "color": Color(0.98, 0.50, 0.08), "text": "Pas op! Er hangt ineens dikke mist boven het plein... Dat is Zabuza Momochi!"},
				{"speaker": "Zabuza Momochi", "color": Color(0.32, 0.58, 0.68), "text": "Heh... De Copy Ninja en een stel kinderen. Mijn Executioner's Blade heeft honger."},
				{"speaker": "Kakashi Hatake", "color": Color(0.24, 0.68, 0.92), "text": "Blijf scherp iedereen! Versla Zabuza, dan sluit ik me volledig aan bij jullie expeditie!"}
			],
			"outro_lines": [
				{"speaker": "Kakashi Hatake", "color": Color(0.24, 0.68, 0.92), "text": "Goed gevochten. Mijn Sharingan en Raikiri staan vanaf nu tot jouw beschikking!"}
			],
			"enemies": ["EN_ZABUZA"], "recruit": "KAKASHI", "xp": 280
		},
		{
			"id": "MIS_NAR_3", "arc": "Naruto — Akatsuki", "title": "5. Schaduw van de Sharingan: Itachi",
			"world": "WORLD_KONOHA", "npc_id": "NPC_SASUKE", "giver": "Sasuke Uchiha",
			"bg": "res://art/cutscene_konoha.jpg",
			"intro_lines": [
				{"speaker": "Sasuke Uchiha", "color": Color(0.52, 0.28, 0.94), "text": "Itachi... Je durft je weer in Konoha te vertonen! Vandaag reken ik met je af!"},
				{"speaker": "Itachi Uchiha", "color": Color(0.86, 0.14, 0.18), "text": "Je hebt nog steeds niet genoeg kracht, kleine broer. Kijk in mijn Mangekyo Sharingan."},
				{"speaker": "Naruto Uzumaki", "color": Color(0.98, 0.50, 0.08), "text": "Sasuke, je hoeft dit niet alleen te doen! Wij staan achter je!"}
			],
			"outro_lines": [
				{"speaker": "Sasuke Uchiha", "color": Color(0.52, 0.28, 0.94), "text": "Hmph... Met jullie kracht word ik nog sterker. Ik ga mee naar West City en de Nexus."}
			],
			"enemies": ["EN_ITACHI"], "recruit": "SASUKE", "xp": 340
		},
		{
			"id": "MIS_DBZ_1", "arc": "DBZ — Saiyan Saga", "title": "6. Saiyan Invasie: Prins Vegeta",
			"world": "WORLD_WESTCITY", "npc_id": "NPC_GOKU", "giver": "Son Goku",
			"bg": "res://art/cutscene_westcity.jpg",
			"intro_lines": [
				{"speaker": "Son Goku", "color": Color(0.98, 0.46, 0.08), "text": "Wauw, wat een sterke Ki hebben jullie! Ik ben Goku! Vegeta wacht in de toernooi-ring op een gevecht!"},
				{"speaker": "Vegeta", "color": Color(0.18, 0.38, 0.95), "text": "Kakarot! Wie zijn deze vreemde strijders?! Mijn scouter slaat op hol... het is OVER 9000!"},
				{"speaker": "Son Goku", "color": Color(0.98, 0.46, 0.08), "text": "Hehe, spannend! Help me Vegeta te kalmeren, dan vecht ik met jullie mee!"}
			],
			"outro_lines": [
				{"speaker": "Son Goku", "color": Color(0.98, 0.46, 0.08), "text": "Dat was een geweldig gevecht! Ik ben klaar voor elk avontuur met jullie team!"}
			],
			"enemies": ["EN_VEGETA"], "recruit": "GOKU", "xp": 360
		},
		{
			"id": "MIS_DBZ_2", "arc": "DBZ — Android Saga", "title": "7. West City: Duel met Android 18",
			"world": "WORLD_WESTCITY", "npc_id": "NPC_A18", "giver": "Android 18",
			"bg": "res://art/cutscene_westcity.jpg",
			"intro_lines": [
				{"speaker": "Android 18", "color": Color(0.20, 0.64, 0.98), "text": "Dus jullie hebben Vegeta verslagen? Leuk, maar ik word nooit moe dankzij mijn oneindige energie."},
				{"speaker": "Monkey D. Luffy", "color": Color(0.95, 0.20, 0.22), "text": "Een robot-vechter?! Supergaaf! Doe mee met onze crew!"},
				{"speaker": "Android 18", "color": Color(0.20, 0.64, 0.98), "text": "Alleen als je me eerst weet te verslaan in de Tenkaichi-ring."}
			],
			"outro_lines": [
				{"speaker": "Android 18", "color": Color(0.20, 0.64, 0.98), "text": "Oké, jullie hebben echt pit. Ik sluit me aan — zolang er maar genoeg actie is."}
			],
			"enemies": ["EN_A18"], "recruit": "A18", "xp": 380
		},
		{
			"id": "MIS_NEX_1", "arc": "Crossover — Cell & Frieza", "title": "8. Nexus Citadel Finale: Cell & Frieza",
			"world": "WORLD_NEXUS", "npc_id": "NPC_VEGETA", "giver": "Vegeta",
			"bg": "res://art/cutscene_nexus.jpg",
			"intro_lines": [
				{"speaker": "Vegeta", "color": Color(0.18, 0.38, 0.95), "text": "Kijk omhoog! De drie dimensieportalen botsen! Frieza en Perfect Cell werken samen!"},
				{"speaker": "Frieza (Final Form)", "color": Color(0.68, 0.24, 0.88), "text": "Oho ho ho! Wat een schattig groepje piraten, ninja's en Saiyans. Jullie werelden zijn nu van mij!"},
				{"speaker": "Perfect Cell", "color": Color(0.18, 0.78, 0.34), "text": "Laat me zien of jullie gecombineerde kracht mijn perfecte vorm zelfs maar kan schrammen!"},
				{"speaker": "Monkey D. Luffy", "color": Color(0.95, 0.20, 0.22), "text": "IEDEREEN KLAAR?! Dit wordt het grootste gevecht ooit!"}
			],
			"outro_lines": [
				{"speaker": "Vegeta", "color": Color(0.18, 0.38, 0.95), "text": "Hmph... Niet slecht voor een stel amateurs. Ik sluit me aan bij dit ultieme team!"},
				{"speaker": "Son Goku", "color": Color(0.98, 0.46, 0.08), "text": "We hebben het gehaald! De werelden zijn veilig — en je kunt nog alle 7 Dragon Balls en mini-games voltooien!"}
			],
			"enemies": ["EN_CELL", "EN_FRIEZA"], "recruit": "VEGETA", "xp": 550
		}
	]

static func get_npcs() -> Array:
	return [
		# Arc Mission Givers (coordinates matched to scaled maps & walkable streets!)
		{"id": "NPC_ZORO",    "name": "Roronoa Zoro",   "model": "hero_zoro",    "world": "WORLD_ARLONG",   "pos": Vector3(-7.0, 0, 5.0),    "mission": "MIS_OP_1", "type": "MISSION"},
		{"id": "NPC_NAMI",    "name": "Nami",           "model": "hero_nami",    "world": "WORLD_ARLONG",   "pos": Vector3(6.5, 0, -5.0),    "mission": "MIS_OP_2", "type": "MISSION"},
		{"id": "NPC_KAKASHI", "name": "Kakashi Hatake", "model": "hero_kakashi", "world": "WORLD_KONOHA",   "pos": Vector3(-10.0, 0, -8.0),  "mission": "MIS_NAR_1", "type": "MISSION"},
		{"id": "NPC_NARUTO",  "name": "Naruto Uzumaki", "model": "hero_naruto",  "world": "WORLD_KONOHA",   "pos": Vector3(16.0, 0, 8.0),    "mission": "MIS_NAR_2", "type": "MISSION"},
		{"id": "NPC_SASUKE",  "name": "Sasuke Uchiha",  "model": "hero_sasuke",  "world": "WORLD_KONOHA",   "pos": Vector3(4.0, 0, -24.0),   "mission": "MIS_NAR_3", "type": "MISSION"},
		{"id": "NPC_GOKU",    "name": "Son Goku",       "model": "hero_goku",    "world": "WORLD_WESTCITY", "pos": Vector3(-8.0, 0, 8.0),    "mission": "MIS_DBZ_1", "type": "MISSION"},
		{"id": "NPC_A18",     "name": "Android 18",     "model": "hero_a18",     "world": "WORLD_WESTCITY", "pos": Vector3(9.0, 0, -9.0),    "mission": "MIS_DBZ_2", "type": "MISSION"},
		{"id": "NPC_VEGETA",  "name": "Vegeta",         "model": "hero_vegeta",  "world": "WORLD_NEXUS",    "pos": Vector3(0.0, 0, -10.0),   "mission": "MIS_NEX_1", "type": "MISSION"},
		# Playable Mini-Game NPCs (Non-Battle Content!)
		{"id": "MG_RAMEN",    "name": "Ichiraku Ramen Challenge", "model": "hero_naruto", "world": "WORLD_KONOHA",   "pos": Vector3(-18.0, 0, 12.0), "type": "MINIGAME_RAMEN"},
		{"id": "MG_GRAVITY",  "name": "100x Ki-Training",         "model": "hero_goku",   "world": "WORLD_WESTCITY", "pos": Vector3(-14.0, 0, -8.0), "type": "MINIGAME_KI"},
		{"id": "MG_QUIZ",     "name": "Grand Line Anime Quiz",    "model": "hero_nami",   "world": "WORLD_NEXUS",    "pos": Vector3(11.0, 0, 9.0),   "type": "MINIGAME_QUIZ"}
	]

static func get_dragon_balls() -> Array:
	return [
		{"id": "DB_1", "stars": 1, "world": "WORLD_NEXUS",    "pos": Vector3(-11.0, 0.8, 10.0)},
		{"id": "DB_2", "stars": 2, "world": "WORLD_NEXUS",    "pos": Vector3(12.0, 0.8, -11.0)},
		{"id": "DB_3", "stars": 3, "world": "WORLD_ARLONG",   "pos": Vector3(-12.0, 0.8, -6.0)},
		{"id": "DB_4", "stars": 4, "world": "WORLD_ARLONG",   "pos": Vector3(11.0, 0.8, 6.0)},
		{"id": "DB_5", "stars": 5, "world": "WORLD_KONOHA",   "pos": Vector3(-22.0, 0.8, -14.0)},
		{"id": "DB_6", "stars": 6, "world": "WORLD_KONOHA",   "pos": Vector3(24.0, 0.8, -12.0)},
		{"id": "DB_7", "stars": 7, "world": "WORLD_WESTCITY", "pos": Vector3(14.0, 0.8, 10.0)}
	]

static func get_portals() -> Array:
	return [
		{"label": "ARLONG PARK", "from": "WORLD_NEXUS",    "to": "WORLD_ARLONG",   "pos": Vector3(-16, 0, -2), "color": Color(0.06, 0.72, 0.94)},
		{"label": "KONOHA",      "from": "WORLD_NEXUS",    "to": "WORLD_KONOHA",   "pos": Vector3(0, 0, 18),   "color": Color(0.18, 0.82, 0.34)},
		{"label": "WEST CITY",   "from": "WORLD_NEXUS",    "to": "WORLD_WESTCITY", "pos": Vector3(16, 0, -2),  "color": Color(0.98, 0.52, 0.14)},
		{"label": "NEXUS HUB",   "from": "WORLD_ARLONG",   "to": "WORLD_NEXUS",    "pos": Vector3(0, 0, 11),   "color": Color(0.88, 0.26, 0.78)},
		{"label": "NEXUS HUB",   "from": "WORLD_KONOHA",   "to": "WORLD_NEXUS",    "pos": Vector3(0, 0, 26),   "color": Color(0.88, 0.26, 0.78)},
		{"label": "NEXUS HUB",   "from": "WORLD_WESTCITY", "to": "WORLD_NEXUS",    "pos": Vector3(0, 0, 20),   "color": Color(0.88, 0.26, 0.78)}
	]
