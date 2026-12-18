extends RefCounted
# The clipping IDs double as completed mission flags on older saves.
const GATES = [Vector3(27, 0, -13), Vector3(27, 0, 8), Vector3(27, 0, 30)]
const SHOP = Vector3(32, 0, 1)
const MARSH = Vector3(-20, 0, 39)
const PLACES = {
	"Jimmy": Vector3(0, 0, 4),
	"Mart": SHOP,
	"Bar": Vector3(31, 0, 17),
	"Gas": Vector3(31, 0, -21),
	"Pool": Vector3(3, 0, 20),
	"Swamp": MARSH,
	"Scrap": Vector3(-27, 0, -24),
	"Sheriff": Vector3(31, 0, 34)
}
const SCORES = {"Burt": 145, "Darla": 106, "June": 80, "Skip": 55, "Moe": 28}
var game
var route = 0
var reputation = 0
var friends = []
var waypoint = ""
var title = ""
var instruction = ""
var sprint = 0.0
var flight = 0.0
var parcel
var bottle
var gate_sign
var active = false


func setup(world):
	game = world
	parcel = game.props[2]
	bottle = game.props[6]
	gate_sign = Art.sign(game, Vector3.ZERO, "", .007)
	gate_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	gate_sign.hide()
	for point in GATES:
		for side in [-1, 1]:
			Art.piece(
				game, point + Vector3(3.42 * side, .55, 0), Vector3(.14, 1.1, .14), "d77436", "tube"
			)
			Art.piece(
				game, point + Vector3(3.42 * side, .87, 0), Vector3(.15, .17, .15), "efdeae", "tube"
			)
	for point in [SHOP, MARSH]:
		for i in 20:
			var a = TAU * i / 20
			Art.piece(game, point + Vector3(sin(a) * 2, .105, cos(a) * 2), Vector3(.47, .025, .11), "f3c562").rotation.y = a


func fame():
	return game.articles.size() * 10


func rank_place():
	var place = 1
	for score in SCORES.values():
		if score > fame():
			place += 1
	return place


func marker(point, label):
	game.marker.visible = true
	game.marker.position = point + Vector3.UP * 1.65
	game.marker.text = "▼   " + label


func visit(actor):
	if not actor.deputy and actor.title not in friends:
		friends.append(actor.title)
		reputation += 2


func record(id):
	if active and not game.articles.has(id):
		game.unlock(id)
		return true
	return false


func advance(dt):
	active = "pool" in game.articles
	if not active:
		return
	var p = game.player
	var pos = p.position
	var van = game.fleet[1]
	title = ""
	gate_sign.hide()
	if not "parcel" in game.articles:
		title = "SPECIAL DELIVERY"
		instruction = "Pick up the box outside Jimmy’s home."
		marker(parcel.position, "PARCEL")
		if p.carried == parcel:
			marker(SHOP, "CREEK MART")
			instruction = "Drop the box in the gold circle at Creek Mart."
		elif parcel.position.distance_to(SHOP) < 2 and parcel.linear_velocity.length() < 1.5:
			reputation += 5
			record("parcel")
			return
		elif parcel.position.y < -2 or parcel.position.y > 3:
			reset_prop(parcel, Vector3(-2, .6, 4))
	elif not "express" in game.articles:
		title = "THE COUNTY EXPRESS"
		instruction = "Get in the green delivery van at Gator Gas."
		marker(van.position, "DELIVERY VAN")
		if p.vehicle == van:
			var point = GATES[route]
			var distance = Vector2(pos.x - point.x, pos.z - point.z).length()
			instruction = "Drive through the orange posts   •   %d / 3" % (route + 1)
			marker(point, "CHECKPOINT")
			gate_sign.visible = true
			gate_sign.position = point + Vector3.UP * 3.2
			gate_sign.text = "EXPRESS   %d / 3" % (route + 1)
			if distance < 3.35 and abs(van.speed) > 1:
				route += 1
				game.audio.cue("press")
				if route == GATES.size():
					reputation += 5
					record("express")
				else:
					game.save_game()
				return
	elif not "deposit" in game.articles:
		title = "MESSAGE IN A BOTTLE"
		instruction = "Collect Jimmy’s bottle for the swamp mail run."
		marker(bottle.position, "BOTTLE")
		if p.carried == bottle:
			instruction = "Throw it into the gold circle in the marsh."
			marker(MARSH, "SWAMP MAIL")
			flight = 0
		elif flight > 0:
			flight -= dt
			if bottle.position.distance_to(MARSH) < 2 and bottle.position.y < .5:
				record("deposit")
				return
			if flight <= 0:
				reset_prop(bottle, Vector3(-20, .5, 34))
				game.say("Returned to sender. Try again from the bank.")
		elif bottle.position.y < -1 or bottle.position.y > 3:
			reset_prop(bottle, Vector3(3, .6, 4))
	if not game.park.broken.is_empty() and record("fence"):
		return
	if friends.size() >= 5 and record("mayor"):
		return
	if game.weather.storm and p.velocity.y > 2 and record("storm"):
		return
	if game.weather.night and pos.distance_to(PLACES.Bar) < 4 and record("bar"):
		return
	if pos.distance_to(PLACES.Scrap) < 5 and record("junk"):
		return
	if pos.distance_to(Vector3(-22, 0, 43)) < 5 and p.crouched and record("bog"):
		return
	if p.vehicle and p.vehicle.speed < -4 and record("reverse"):
		return
	if p.vehicle == game.fleet[2] and abs(p.vehicle.speed) > 13 and record("speed"):
		return
	if p.carried:
		if p.carried.kind == "chair" and pos.distance_to(SHOP) < 4 and record("chair"):
			return
		if p.carried.kind == "bin" and pos.distance_to(PLACES.Sheriff) < 4 and record("bin"):
			return
	if not p.vehicle and p.velocity.length() > 6 and p.is_on_floor():
		sprint += dt
		if sprint >= 3:
			record("runner")
	else:
		sprint = 0


func reset_prop(prop, where):
	prop.position = where
	prop.linear_velocity = Vector3.ZERO
	prop.angular_velocity = Vector3.ZERO
	prop.sleeping = false


func show_waypoint():
	if waypoint != "":
		var destination = PLACES[waypoint]
		if game.player.position.distance_to(destination) < 2.5:
			waypoint = ""
		else:
			marker(destination, waypoint.to_upper())
