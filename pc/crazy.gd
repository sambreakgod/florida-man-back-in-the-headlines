extends RefCounted
const Editions = preload("res://editions.gd")
const LIMIT = 6
var editions = {}
var tags = {}
var matches = []
var flights = {}
var run_id = 0
var chain_length = 0
var chain_line = ""
const WINDOW = 12.0
# Each entry holds its rating and the words used by the Gazette.
const VEHICLES = {
	"rocket": [35, "rocket trolley"],
	"throne": [30, "porcelain throne"],
	"sedan": [10, "sedan"],
	"pickup": [15, "pickup"],
	"van": [20, "delivery van"],
	"mower": [40, "leopard-print mower"]
}
const PROPS = {
	"rubber gator": 6,
	"bottle": 2, "box": 2, "cone": 3, "bin": 4, "chair": 5, "tyre": 6, "flamingo": 7, "trolley": 8
}
const ACTIONS = {
	"takeout": [12, "delivers a rubber gator"],
	"recycle": [15, "returns a gator to the marsh"],
	"crossing": [25, "conquers the channel"],
	"street_bass": [18, "fishes on the highway"],
	"slow_lane": [9, "parks at the inspection bay"],
	"flush": [8, "flushes a stall"],
	"melons": [5, "launches a melon"],
	"fizz": [6, "shakes the soda stand"],
	"rockets": [9, "starts a fireworks show"],
	"wedding": [6, "gets hitched at speed"],
	"backwards": [5, "says I do in reverse"],
	"ramp": [8, "jumps the wedding ramp"],
	"clear": [10, "vaults the cake"],
	"frosting": [4, "cuts the cake by axle"],
	"divorce": [7, "shreds divorce papers"],
	"suite": [9, "parks in the bridal suite"],
	"bouquet": [6, "tosses the bouquet"],
	"airthrow": [4, "throws mid-jump"],
	"dent": [5, "dents a parked vehicle"],
	"launch": [8, "flies off the pier"],
	"gator": [12, "lands on an alligator"],
	"house": [5, "remodels a trailer"],
	"crash": [2, "crashes"],
	"fence": [4, "cuts through a fence"],
	"resident": [4, "bowls over a local"],
	"crowd": [9, "scatters a crowd"],
	"post": [3, "uproots a mailbox"],
	"throw": [2, "hurls a prop"],
	"hit": [5, "hits a local with it"],
	"punch": [2, "starts a fight"],
	"kick": [3, "lands a kick"],
	"escape": [6, "loses the sheriff"],
	"pool": [7, "sinks a trick shot"],
	"storm": [3, "jumps in a storm"],
	"reverse": [2, "floors it in reverse"],
	"speed": [3, "breaks the speed limit"],
	"paradise": [4, "birds Burt’s yard"]
}
var game
const LOOKS = preload("res://costumes.gd").LOOKS
var favorite = "rocket"
var look = "shorts"
var dressed:
	get:
		return look == "dress"
var burn = 0.0
var dress
var flames
var remaining = 0.0
var factors = {}
var actions = []
var victims = []
var history = []
var last = {}
var previous = {}
var vehicle_name = ""
var prop_name = ""


func setup(world):
	game = world
	dress = game.player.skin.clothes.items.dress
	flames = flame(game.player, Vector3(0, .95, 0))
	flames.hide()
	Art.piece(game, Vector3(-14.32, .47, 34.6), Vector3(.65, .94, .65), "7f412b", "tube")
	flame(game, Vector3(-14.32, 1, 34.6))
	Art.sign(game, Vector3(-11.6, 1.3, 35), "BRIDGE OUT", .004).rotation.y = PI


func wear(id):
	var skin = game.player.skin
	skin.clothes.wear(skin, id)
	look = skin.clothes.active


func flame(parent, at):
	var fire = CPUParticles3D.new()
	fire.position = at
	fire.local_coords = true
	fire.amount = 48
	fire.lifetime = .65
	fire.direction = Vector3.UP
	fire.spread = 24
	fire.gravity = Vector3.UP * 2
	fire.initial_velocity_min = .6
	fire.initial_velocity_max = 1.8
	fire.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	fire.emission_sphere_radius = .29
	fire.scale_amount_min = .08
	fire.scale_amount_max = .23
	var mesh = SphereMesh.new()
	mesh.radial_segments = 6
	mesh.rings = 3
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mesh.material = mat
	fire.mesh = mesh
	fire.color_ramp = Gradient.new()
	fire.color_ramp.colors = PackedColorArray([Color("ffdb58"), Color("e63b0b"), Color("493931")])
	parent.add_child(fire)
	return fire


func best():
	return 0 if history.is_empty() else history[0].score


func score():
	var total = 1
	for n in factors.values():
		total *= n
	return total if actions else 0


func headline():
	var subject = "Florida Man"
	if "Dress" in factors:
		subject += " in a dress"
	elif "County chicken" in factors:
		subject += " dressed as a chicken"
	elif "Trailer king" in factors:
		subject += " wearing a crown"
	if "On fire" in factors:
		subject += " on fire"
	var verbs = []
	for id in actions:
		var verb = ACTIONS[id][1]
		if id == "throw":
			verb = "throws a " + prop_name
		verbs.append(verb)
	if "Vehicle" in factors:
		subject += " aboard a " + vehicle_name
	return subject + " " + ", then ".join(verbs)


func add(id, prop = "", feat = ""):
	if id in actions or actions.size() >= LIMIT:
		return false
	var car = game.player.vehicle
	if car:
		var ride = VEHICLES[car.model]
		if ride[0] > factors.get("Vehicle", 0):
			factors.Vehicle = ride[0]
			vehicle_name = ride[1]
	if look != "shorts":
		factors["Dress" if dressed else LOOKS[look][0]] = LOOKS[look][1]
	if burn > 0:
		factors["On fire"] = 5
	if prop != "" and "Prop" not in factors:
		factors.Prop = PROPS.get(prop, 2)
		prop_name = prop
	actions.append(id)
	factors[ACTIONS[id][1]] = ACTIONS[id][0]
	tags[id] = true
	if feat != "":
		tags[feat] = true
	if car:
		tags[car.model + "_" + id] = true
		if car.power and car.power.boost > 0 and (id in ["launch", "ramp"] or feat == "express"):
			factors["Turbo stunt"] = 7
			tags["boost_" + id] = true
	if look == "chicken" and id in ["launch", "clear", "airthrow"]:
		factors["Flight school"] = 5
		tags["chicken_" + id] = true
	if dressed:
		tags.Dress = true
	if burn > 0:
		tags["On fire"] = true
	update_editions()
	remaining = WINDOW
	return true


func update_editions():
	var found = Editions.matches(tags)
	for edition in found:
		if edition not in matches:
			game.say("NEW THIS RUN    /    " + Editions.story(edition)[1], 2.6)
			break
	matches = found


# A stall can only break once before it restocks. Repeated types count
# toward the longest single reaction, never as a second action multiplier.
func link(chain, kind, via):
	if chain.run != run_id:
		return
	var feat = "express" if via == "booster" else ""
	if kind not in actions and not add(kind, "", feat):
		return
	var length = chain.path.size()
	if length > chain_length and length <= 6:
		chain_length = length
		var words = [chain.source.capitalize()]
		for event in chain.path:
			words.append(event.capitalize())
		if via == "tyre":
			words.insert(words.size() - 1, "Tyre")
		chain_line = " → ".join(words)
		if length >= 2:
			factors["Chain"] = 1 << (length - 1)
			remaining = WINDOW
	if length >= 3 and chain.look == "king" and look == "king":
		factors["Royal decree"] = 4
		tags.royal_chain = true
		if chain.source == "flush" and "flush" in actions:
			tags.royal_flush = true
	if length >= 2:
		if chain.source == "flamingo":
			tags.pink_chain = true
		if chain.source == "kick":
			tags.kick_chain = true
		if chain.mode == "vehicle" and "rockets" in chain.path:
			tags.motor_show = true
	if via == "tyre" and length >= 6:
		tags.spare = true
	if via == "melon":
		tags.fruit_punch = true
		factors["Melon bank shot"] = 8
	if length >= 5:
		tags.market_day = true
		if chain.source == "flamingo":
			tags.flamingo_market = true
		if chain.source == "kick":
			tags.kick_market = true
	update_editions()


func airmail(chain):
	if chain.run == run_id:
		if add("post") or "post" in actions:
			tags.airmail = true
			update_editions()


func singed(chain):
	if chain.run == run_id and "rockets" in actions:
		factors["On fire"] = 5
		tags["On fire"] = true
		tags.hot_sale = true
		update_editions()


# Keep the airborne bonus attached to the same throw, even if another prop
# gets picked up before the first one lands.
func toss(item):
	var airborne = game.player.jumped
	add("throw", item.kind)
	if airborne:
		add("airthrow")
	flights[item] = {"time": 3.0, "air": airborne, "from": item.position}


func landed(item, id, feat):
	if item in flights:
		add(id, item.kind, feat if flights[item].air and "airthrow" in actions else "")


func track_throws(dt):
	for item in flights.keys():
		var flight = flights[item]
		flight.time -= dt
		if flight.time <= 0 or game.player.carried == item:
			flights.erase(item)
			continue
		if game.chapel.through_arch(flight.from, item.position):
			if add("bouquet", item.kind, "pink_bouquet" if item.kind == "flamingo" else ""):
				game.chapel.celebrate()
		flight.from = item.position


func collision(body):
	if body in game.residents:
		if body not in victims:
			victims.append(body)
			add("resident")
			if victims.size() >= 3:
				add("crowd")
	else:
		add("house" if body.has_meta("trailer") else "crash")


func breakdown():
	var parts = []
	for name in factors:
		var label = vehicle_name if name == "Vehicle" else (prop_name if name == "Prop" else name)
		parts.append("%s ×%d" % [label, factors[name]])
	return "   •   ".join(parts)


func live_line():
	var parts = []
	for value in factors.values():
		parts.append(str(value))
	return " × ".join(parts) + "   /   " + ACTIONS[actions.back()][1]


func witness():
	if "gator" in actions:
		return "“He said he was taking a little off the top,” said Burt. “I thought he meant the lawn.”"
	if "house" in actions:
		return "The landlord has listed the new opening as a garage and raised the rent."
	if "throw" in actions:
		return "Jimmy insisted the %s was already airborne when he found it." % prop_name
	if "escape" in actions:
		return "The sheriff closed the case after losing the suspect and the paperwork."
	return "Asked if he would do it again, Jimmy checked his watch."


func file():
	if actions.is_empty():
		return
	last = {"headline": headline(), "score": score(), "detail": breakdown(), "quote": witness()}
	if chain_length >= 2:
		last.chain = chain_line
	for id in matches:
		var edition = {
			"headline": Editions.headline(id, tags),
			"score": score(),
			"detail": last.detail,
			"quote": Editions.story(id)[4],
			"edition": id
		}
		if chain_length >= 2:
			edition.chain = chain_line
		if not id in editions or editions[id].score < edition.score:
			editions[id] = edition
		if id == matches[0]:
			last = edition
	history.push_front(last)
	history.sort_custom(func(a, b): return a.score > b.score)
	if history.size() > 5:
		history.resize(5)
	run_id += 1
	chain_length = 0
	chain_line = ""
	actions.clear()
	tags.clear()
	matches.clear()
	flights.clear()
	victims.clear()
	factors.clear()
	remaining = 0
	game.say("GAZETTE   /   %d CRAZY POINTS   •   %s to read" % [last.score, Controls.hint("book")])
	game.audio.cue("press")
	game.save_game()


func edge(id, on):
	if on and not previous.get(id, false):
		add(id)
	previous[id] = on


func advance(dt):
	track_throws(dt)
	burn = maxf(0, burn - dt)
	var p = game.player
	var at_pier = Vector2(p.position.x + 14.32, p.position.z - 34.6).length() < 1.7
	if (at_pier or p.position.distance_to(game.chapel.BARREL) < 1.75) and burn <= 0:
		burn = 9
	flames.visible = burn > 0
	var car = p.vehicle
	edge("reverse", car and car.speed < -4)
	edge("speed", car and car.speed > 13)
	edge("storm", not car and game.weather.storm and p.velocity.y > 2)
	if remaining > 0:
		remaining -= dt
		if remaining <= 0:
			file()
