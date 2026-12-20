extends RefCounted
const WINDOW = 12.0
# Each entry holds its rating and the words used by the Gazette.
const VEHICLES = {
	"sedan": [10, "sedan"],
	"pickup": [15, "pickup"],
	"van": [20, "delivery van"],
	"mower": [40, "leopard-print mower"]
}
const PROPS = {
	"bottle": 2, "box": 2, "cone": 3, "bin": 4, "chair": 5, "tyre": 6, "flamingo": 7, "trolley": 8
}
const ACTIONS = {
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
var dressed = false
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
	dress = Art.joint(game.player.skin.outfit, Vector3.ZERO)
	var skirt = MeshInstance3D.new()
	skirt.mesh = CylinderMesh.new()
	skirt.mesh.top_radius = .205
	skirt.mesh.bottom_radius = .37
	skirt.mesh.height = .56
	skirt.mesh.material = Art.material("a23556")
	skirt.position.y = .79
	dress.add_child(skirt)
	Art.piece(dress, Vector3(0, 1.2, 0), Vector3(.52, .59, .43), "a23556", "egg")
	dress.hide()
	flames = flame(game.player, Vector3(0, .95, 0))
	flames.hide()
	Art.piece(game, Vector3(-14.32, .47, 34.6), Vector3(.65, .94, .65), "7f412b", "tube")
	flame(game, Vector3(-14.32, 1, 34.6))
	Art.sign(game, Vector3(-11.6, 1.3, 35), "BRIDGE OUT", .004).rotation.y = PI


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


func add(id, prop = ""):
	if id in actions or actions.size() >= 6:
		return
	var car = game.player.vehicle
	if car:
		var ride = VEHICLES[car.model]
		if ride[0] > factors.get("Vehicle", 0):
			factors.Vehicle = ride[0]
			vehicle_name = ride[1]
	if dressed:
		factors.Dress = 4
	if burn > 0:
		factors["On fire"] = 5
	if prop != "":
		factors.Prop = PROPS.get(prop, 2)
		prop_name = prop
	actions.append(id)
	factors[ACTIONS[id][1]] = ACTIONS[id][0]
	remaining = WINDOW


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
	history.push_front(last)
	history.sort_custom(func(a, b): return a.score > b.score)
	if history.size() > 5:
		history.resize(5)
	actions.clear()
	victims.clear()
	factors.clear()
	remaining = 0
	game.say("GAZETTE   /   %d CRAZY POINTS   •   Tab to read" % last.score)
	game.audio.cue("press")
	game.save_game()


func edge(id, on):
	if on and not previous.get(id, false):
		add(id)
	previous[id] = on


func advance(dt):
	burn = maxf(0, burn - dt)
	var p = game.player
	if Vector2(p.position.x + 14.32, p.position.z - 34.6).length() < 1.7 and burn <= 0:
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
