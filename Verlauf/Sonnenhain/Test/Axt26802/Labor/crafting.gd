extends RefCounted

const BLOCKS := ["dirt", "grass", "stone", "ore", "wood", "leaves", "brick", "plank", "fragment", "gold_vein", "turquoise", "amber", "coral"]
const REGIONAL := {"sand":[0,1,Color("#ffce79")],"sandstone":[2,1,Color("#c87340")],"snow":[0,2,Color("#ecfbff")],"ice":[2,2,Color("#6eceef")]}
const LABELS := {
	"sand":"Sand", "sandstone":"Sandstein", "snow":"Schnee", "ice":"Eis",
	"wild_ore":"Jadestahlerz", "wild_bar":"Jadestahl", "wild_blade":"Jadestahlklinge", "wild_vest":"Jadestahlpanzer",
	"wild_key":"Jadedschungel · Schlüssel",
	"ice_ore":"Frosteisenerz", "ice_bar":"Frosteisen", "ice_blade":"Frosteisenklinge", "ice_vest":"Frosteisenpanzer",
	"ice_key":"Frosttundra · Schlüssel",
	"dune_ore":"Sonnengolderz", "dune_bar":"Sonnengold", "dune_blade":"Sonnengoldklinge", "dune_vest":"Sonnengoldpanzer",
	"dune_key":"Sonnenwüste · Schlüssel",
	"grove_ore":"Hainstahlerz", "grove_bar":"Hainstahl", "grove_blade":"Hainstahlklinge", "grove_vest":"Hainstahlpanzer",
	"bow":"Windbogen", "arrow":"Jagdpfeil", "tempest":"Sturmpfeil",
	"helm":"Flügelhelm", "guards":"Sturmmanschetten", "boots":"Federstiefel",
	"hammer":"Riffbrecher", "shield":"Gezeitenschild",
	"storm_ingot":"Sturmstahlbarren", "storm_sword":"Sturmklinge",
	"storm_pick":"Sturmspitzhacke", "storm_axe":"Sturmaxt",
	"fragment":"Schlüsselsteinfragment", "keystone":"Waldschlüssel", "gold":"Gold", "gold_vein":"Goldader",
	"turquoise":"Türkisziegel", "amber":"Bernsteinziegel", "coral":"Korallenziegel", "armor":"Schuppenharnisch",
	"dirt":"Erde", "grass":"Grasblock", "stone":"Stein", "ore":"Eisenerz", "wood":"Holz", "leaves":"Laub", "brick":"Mauerstein",
	"stick":"Stock", "sharp":"Scharfkantiger Stein", "mushroom":"Rotkappe", "plank":"Bretter", "torch":"Fackel", "fire":"Lagerfeuer", "bench":"Werkbank",
	"furnace":"Schmelzofen", "anvil":"Amboss", "ingot":"Eisenbarren", "raw":"Rohes Fleisch", "cooked":"Gegrilltes Fleisch", "feather":"Feder",
	"stone_pick":"Steinspitzhacke", "iron_pick":"Eisenspitzhacke",
	"stone_axe":"Steinaxt", "iron_axe":"Eisenaxt",
	"stone_sword":"Steinschwert", "iron_sword":"Eisenschwert",
}
const STATIONS := {"keystone_forge":"Schlüsselsteinschmiede", "fire":"Lagerfeuer", "bench":"Werkbank", "furnace":"Schmelzofen", "anvil":"Amboss", "torch":"Fackel"}
const CHEST := ["armor","grove_vest","ice_vest","wild_vest","dune_vest"]
static func breastplate(worn:Array) -> String:
	for key in CHEST:
		if key in worn:
			return key
	return "armor"

const WEAR := ["helm","armor","guards","boots"]
const TWO_HANDED := ["hammer","bow"]
# Maximum velocity in metres per second and damage at full draw.
const AMMO := {"arrow":[30.0,4.0],"tempest":[42.0,6.0]}
const UPGRADES := {"storm_pick":"iron_pick","storm_sword":"iron_sword","storm_axe":"iron_axe"}
const DAMAGE := {
	"wild_blade":4,
	"ice_blade":4,
	"dune_blade":4,
	"grove_blade":4,"hammer":7, "stone_sword":3, "iron_sword":4, "storm_sword":5}
const TOOL_DAMAGE := {"sharp":1, "stone_axe":2}
const MINING := {"sharp":6, "stone_axe":3, "stone_pick":3, "iron_pick":2, "storm_pick":1}
const CHOPPING := {"sharp":4, "stone_axe":3, "iron_axe":2, "storm_axe":1}
const RECIPES := {
	"wild_bar":["furnace",1,{"wild_ore":2,"wood":1}],
	"wild_blade":["anvil",1,{"wild_bar":2,"stick":1}],
	"wild_vest":["anvil",1,{"wild_bar":3,"feather":1}],
	"wild_key":["keystone_forge",1,{"fragment":2,"dune_bar":1,"ice_bar":1}],
	"ice_bar":["furnace",1,{"ice_ore":2,"wood":1}],
	"ice_blade":["anvil",1,{"ice_bar":2,"stick":1}],
	"ice_vest":["anvil",1,{"ice_bar":3,"feather":1}],
	"ice_key":["keystone_forge",1,{"fragment":2,"ingot":1}],
	"dune_bar":["furnace",1,{"dune_ore":2,"wood":1}],
	"dune_blade":["anvil",1,{"dune_bar":2,"stick":1}],
	"dune_vest":["anvil",1,{"dune_bar":3,"feather":1}],
	"dune_key":["keystone_forge",1,{"fragment":2,"grove_bar":1}],
	"grove_bar":["furnace",1,{"grove_ore":2,"wood":1}],
	"grove_blade":["anvil",1,{"grove_bar":2,"stick":1}],
	"grove_vest":["anvil",1,{"grove_bar":3,"feather":1}],
	"bow":["bench",1,{"plank":3,"stick":2,"ingot":1}],
	"arrow":["bench",8,{"stick":2,"sharp":2,"feather":1}],
	"tempest":["anvil",6,{"stick":2,"storm_ingot":1,"feather":1}],
	"shield":["bench",1,{"plank":4,"ingot":2}],
	"helm":["anvil",1,{"ingot":3,"feather":1}],
	"guards":["anvil",1,{"ingot":2,"storm_ingot":1}],
	"boots":["anvil",1,{"ingot":2,"feather":3}],
	"hammer":["anvil",1,{"storm_ingot":2,"stick":3}],
	"keystone":["keystone_forge",1,{"fragment":3}],
	"plank":["hand", 4, {"wood":1}], "stick":["hand", 4, {"plank":1}], "sharp":["hand", 3, {"stone":1}],
	"stone_axe":["hand", 1, {"plank":1,"sharp":1}],
	"stone_sword":["bench", 1, {"plank":1,"stone":2}], "torch":["hand", 2, {"stick":1,"wood":1}],
	"fire":["hand", 1, {"wood":2,"sharp":3}], "bench":["hand", 1, {"plank":4}],
	"furnace":["hand", 1, {"stone":8}], "anvil":["hand", 1, {"ingot":4,"stone":4}],
	"cooked":["fire", 1, {"raw":1}], "ingot":["furnace", 1, {"ore":1,"wood":1}],
	"iron_pick":["anvil", 1, {"ingot":3,"stick":2}], "iron_axe":["anvil", 1, {"ingot":3,"stick":2}],
	"iron_sword":["anvil", 1, {"ingot":2,"stick":1}],
	"armor":["anvil",1,{"ingot":4,"feather":2}],
	"storm_ingot":["furnace",1,{"ingot":2,"fragment":1}],
	"storm_pick":["anvil",1,{"iron_pick":1,"storm_ingot":1}],
	"storm_axe":["anvil",1,{"iron_axe":1,"storm_ingot":1}],
	"storm_sword":["anvil",1,{"iron_sword":1,"storm_ingot":1}],
}

const MODELS := {
	"ingot":preload("res://art/finds/ingot.glb"),
	"fragment":preload("res://art/finds/fragment.glb"),
	"ore":preload("res://art/finds/ore.glb"),
	"sharp":preload("res://art/finds/sharp.glb"),
	"wild_blade":preload("res://art/realms/wild_blade.glb"),
	"wild_ore":preload("res://art/realms/wild_ore.glb"),
	"wild_vest":preload("res://art/realms/wild_vest.glb"),
	"wild_bar":preload("res://art/realms/wild_bar.glb"),
	"wild_key":preload("res://art/realms/wild_key.glb"),
	"ice_blade":preload("res://art/realms/ice_blade.glb"),
	"ice_ore":preload("res://art/realms/ice_ore.glb"),
	"ice_vest":preload("res://art/realms/ice_vest.glb"),
	"ice_bar":preload("res://art/realms/ice_bar.glb"),
	"ice_key":preload("res://art/realms/ice_key.glb"),
	"dune_blade":preload("res://art/realms/dune_blade.glb"),
	"dune_ore":preload("res://art/realms/dune_ore.glb"),
	"dune_vest":preload("res://art/realms/dune_vest.glb"),
	"dune_bar":preload("res://art/realms/dune_bar.glb"),
	"dune_key":preload("res://art/realms/dune_key.glb"),
	"grove_blade":preload("res://art/realms/grove_blade.glb"),
	"grove_ore":preload("res://art/realms/grove_ore.glb"),
	"grove_vest":preload("res://art/realms/grove_vest.glb"),
	"grove_bar":preload("res://art/realms/grove_bar.glb"),
	"keystone":preload("res://art/realms/grove_key.glb"),
	"bow": preload("res://art/archery/bow.glb"),
	"arrow": preload("res://art/archery/arrow.glb"),
	"tempest": preload("res://art/archery/tempest.glb"),
	"helm": preload("res://art/ward/helm.glb"),
	"armor": preload("res://art/ward/armor.glb"),
	"guards": preload("res://art/ward/guards.glb"),
	"boots": preload("res://art/ward/boots.glb"),
	"hammer": preload("res://art/ward/hammer.glb"),
	"shield": preload("res://art/ward/shield.glb"),
	"iron_axe": preload("res://art/arsenal/iron_axe.glb"),
	"iron_pick": preload("res://art/arsenal/iron_pick.glb"),
	"iron_sword": preload("res://art/arsenal/iron_sword.glb"),
	"stone_axe": preload("res://art/arsenal/stone_axe.glb"),
	"stone_pick": preload("res://art/arsenal/stone_pick.glb"),
	"stone_sword": preload("res://art/arsenal/stone_sword.glb"),
	"storm_axe": preload("res://art/arsenal/storm_axe.glb"),
	"storm_ingot": preload("res://art/arsenal/storm_ingot.glb"),
	"storm_pick": preload("res://art/arsenal/storm_pick.glb"),
	"storm_sword": preload("res://art/arsenal/storm_sword.glb"),
}

const ILLUSTRATIONS := {
	"sandstone":preload("res://art/motion/sandstone.svg"),
	"ice":preload("res://art/motion/ice.svg"),
	"snow":preload("res://art/motion/snow.svg"),
	"sand":preload("res://art/motion/sand.svg"),
	"wild_blade":preload("res://art/realms/wild_blade.png"),
	"wild_ore":preload("res://art/realms/wild_ore.png"),
	"wild_vest":preload("res://art/realms/wild_vest.png"),
	"wild_bar":preload("res://art/realms/wild_bar.png"),
	"wild_key":preload("res://art/realms/wild_key.png"),
	"ice_blade":preload("res://art/realms/ice_blade.png"),
	"ice_ore":preload("res://art/realms/ice_ore.png"),
	"ice_vest":preload("res://art/realms/ice_vest.png"),
	"ice_bar":preload("res://art/realms/ice_bar.png"),
	"ice_key":preload("res://art/realms/ice_key.png"),
	"dune_blade":preload("res://art/realms/dune_blade.png"),
	"dune_ore":preload("res://art/realms/dune_ore.png"),
	"dune_vest":preload("res://art/realms/dune_vest.png"),
	"dune_bar":preload("res://art/realms/dune_bar.png"),
	"dune_key":preload("res://art/realms/dune_key.png"),
	"grove_blade":preload("res://art/realms/grove_blade.png"),
	"grove_ore":preload("res://art/realms/grove_ore.png"),
	"grove_vest":preload("res://art/realms/grove_vest.png"),
	"grove_bar":preload("res://art/realms/grove_bar.png"),
	"keystone":preload("res://art/realms/grove_key.png"),
	"bow": preload("res://art/archery/bow.png"),
	"arrow": preload("res://art/archery/arrow.png"),
	"tempest": preload("res://art/archery/tempest.png"),
	"helm": preload("res://art/ward/helm.png"),
	"armor": preload("res://art/ward/armor.png"),
	"guards": preload("res://art/ward/guards.png"),
	"boots": preload("res://art/ward/boots.png"),
	"hammer": preload("res://art/ward/hammer.png"),
	"shield": preload("res://art/ward/shield.png"),
	"iron_axe": preload("res://art/arsenal/iron_axe.png"),
	"iron_pick": preload("res://art/arsenal/iron_pick.png"),
	"iron_sword": preload("res://art/arsenal/iron_sword.png"),
	"stone_axe": preload("res://art/arsenal/stone_axe.png"),
	"stone_pick": preload("res://art/arsenal/stone_pick.png"),
	"stone_sword": preload("res://art/arsenal/stone_sword.png"),
	"storm_axe": preload("res://art/arsenal/storm_axe.png"),
	"storm_ingot": preload("res://art/arsenal/storm_ingot.png"),
	"storm_pick": preload("res://art/arsenal/storm_pick.png"),
	"storm_sword": preload("res://art/arsenal/storm_sword.png"),

	"fragment": preload("res://art/finds/fragment.png"),

	"gold": preload("res://art/voyage/gold.png"),
	"gold_vein": preload("res://art/voyage/gold.png"),
	"turquoise": preload("res://art/voyage/turquoise.png"),
	"amber": preload("res://art/voyage/amber.png"),
	"coral": preload("res://art/voyage/coral.png"),

	"anvil": preload("res://art/items/anvil.png"),
	"bench": preload("res://art/items/werft.png"),
	"brick": preload("res://art/items/brick.png"),
	"cooked": preload("res://art/items/cooked.png"),
	"dirt": preload("res://art/items/dirt.png"),
	"feather": preload("res://art/items/feather.png"),
	"fire": preload("res://art/items/fire.png"),
	"furnace": preload("res://art/items/furnace.png"),
	"grass": preload("res://art/items/grass.png"),
	"ingot": preload("res://art/finds/ingot.png"),
	"leaves": preload("res://art/items/leaves.png"),
	"ore": preload("res://art/finds/ore.png"),
	"pebble": preload("res://art/items/pebble.png"),
	"mushroom": preload("res://art/expedition/mushroom.png"),
	"plank": preload("res://art/plank.png"),
	"raw": preload("res://art/items/raw.png"),
	"stick": preload("res://art/stick.png"),
	"sharp": preload("res://art/finds/sharp.png"),
	"stone": preload("res://art/items/stone.png"),
	"torch": preload("res://art/items/torch.png"),
	"wood": preload("res://art/wood.png"),
}

static func icon(id: String) -> Texture2D:
	return ILLUSTRATIONS.get(id)

const USES := {
	"wild_ore":"Mit Abbauwerkzeug in der Region Jadedschungel abbauen.",
	"wild_bar":"Regionalmetall aus der Region Jadedschungel.",
	"wild_blade":"4 Schaden · 7 in der Region Jadedschungel.",
	"wild_vest":"Brust · 1 Schutz, 2 in der Region Jadedschungel.",
	"wild_key":"Öffnet das Tor in die Region Jadedschungel.",
	"ice_ore":"Mit Abbauwerkzeug in der Region Frosttundra abbauen.",
	"ice_bar":"Regionalmetall aus der Region Frosttundra.",
	"ice_blade":"4 Schaden · 7 in der Region Frosttundra.",
	"ice_vest":"Brust · 1 Schutz, 2 in der Region Frosttundra.",
	"ice_key":"Öffnet das Tor in die Region Frosttundra.",
	"dune_ore":"Mit Abbauwerkzeug in der Region Sonnenwüste abbauen.",
	"dune_bar":"Regionalmetall aus der Region Sonnenwüste.",
	"dune_blade":"4 Schaden · 7 in der Region Sonnenwüste.",
	"dune_vest":"Brust · 1 Schutz, 2 in der Region Sonnenwüste.",
	"dune_key":"Öffnet das Tor in die Region Sonnenwüste.",
	"grove_ore":"Mit Abbauwerkzeug in der Region Lichtwald abbauen.",
	"grove_bar":"Regionalmetall aus der Region Lichtwald.",
	"grove_blade":"4 Schaden · 7 in der Region Lichtwald.",
	"grove_vest":"Brust · 1 Schutz, 2 in der Region Lichtwald.",
	"bow":"Zweihändig · Linksklick halten und lösen. V wechselt Pfeile. 14 Energie.",
	"arrow":"Für den Windbogen · bis 4 Schaden. V zum Wechseln.",
	"tempest":"Flachere Flugbahn · bis 6 Schaden. V zum Wechseln.",
	"armor":"Brust · 1 weniger Schaden pro Gegnertreffer (mindestens 1).",
	"helm":"Kopf · 1 weniger Schaden bei schweren Treffern ab 3 Schaden.",
	"guards":"Arme · Schwert und Hammer kosten 5 Energie weniger.",
	"boots":"Füsse · 2 Meter mehr sichere Fallhöhe.",
	"shield":"Klick · Blocke frontal einen Treffer in 0,85 s für 24 Energie.",
	"hammer":"Zweihändig · 7 Schaden, 32 Energie vor Boni. Bricht Stein sofort.",
	"storm_ingot":"Für Sturmwaffen. Plane drei Fragmente für den nächsten Schlüsselstein ein.",
	"fragment":"In Erzadern der Tiefe und als Beute der Inselwächter.",
	"feather":"Von Hühnern oder im Handel bei der Abenteuergilde.",
	"ore":"Mit Stein oder Axt abbauen, im Ofen schmelzen.",
	"bench":"Platziere sie, um Steinschwerter zu schmieden.",
	"plank":"Für Bauwerke, Stöcke und die Werkbank.",
	"stick":"Ein Griff für Werkzeuge und Fackeln.",
	"sharp":"Am Boden aufheben oder aus Stein schlagen.",
	"fire":"Gart rohes Fleisch am Lagerfeuer.",
	"furnace":"Schmilzt Eisenerz mit Holz zu Barren.",
	"anvil":"Hier entstehen Eisenwaffen und Werkzeuge.",
	"torch":"Beleuchtet Wege und dunkle Höhlen.",
	"stone_axe":"Zum Fällen von Bäumen und Sammeln von Holz.",
	"iron_axe":"Eine eiserne Schneide für die Holzernte.",
	"stone_pick":"Für den Abbau von Stein und Erz.",
	"iron_pick":"Eine eiserne Spitze für den Bergbau.",
	"stone_sword":"Eine Klinge für den Nahkampf.",
	"iron_sword":"Eine geschmiedete Klinge für den Nahkampf.",
	"cooked":"Zum Essen in den Werkzeuggurt legen.",
	"keystone":"Öffnet den Lichtwald. Hainstahl erschliesst die Wüste."
}

static func purpose(item: String) -> String:
	if item in TWO_HANDED or item.ends_with("_blade"):
		return USES[item]
	if item in TOOL_DAMAGE:
		return "Holz, Stein und Erz · %d Schaden" % TOOL_DAMAGE[item]
	if item in DAMAGE:
		return "Nahkampf · %d Schaden je Treffer" % DAMAGE[item]
	if item in MINING:
		return "Stein und Erz · Schläge pro Block  %d" % MINING[item]
	if item in CHOPPING:
		return "Holz · Schläge pro Stammblock  %d" % CHOPPING[item]
	return USES.get(item,"")

static func description(item: String) -> String:
	var lines := PackedStringArray([LABELS[item]])
	if purpose(item)!="":
		lines.append(purpose(item))
	if RECIPES.has(item):
		lines.append("Herstellung · Amboss oder Schlüsselsteinschmiede" if item=="grove_blade" else "Herstellung · " + STATIONS.get(RECIPES[item][0],"Von Hand"))
	var uses := PackedStringArray()
	for result in RECIPES:
		if RECIPES[result][2].has(item):
			uses.append(LABELS[result])
	if not uses.is_empty():
		lines.append("Für " + ", ".join(uses))
	return "\n".join(lines)
