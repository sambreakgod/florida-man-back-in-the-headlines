extends RefCounted
const GATES = [Vector3(27, 0, -13), Vector3(27, 0, 8), Vector3(27, 0, 30)]
const SHOP = Vector3(32, 0, 1)
const MARSH = Vector3(-20, 0, 39)
const PLACES = {
	"Swap meet": Vector3(-36, 0, 21.6),
	"Jimmy": Vector3(0, 0, 4),
	"Mart": SHOP,
	"Bar": Vector3(31, 0, 17),
	"Gas": Vector3(31, 0, -21),
	"Pool": Vector3(3, 0, 20),
	"Swamp": MARSH,
	"Chapel": Vector3(-21, 0, -19),
	"Scrap": Vector3(-27, 0, -24),
	"Sheriff": Vector3(31, 0, 34),
	"Gazette": preload("res://news_box.gd").READER
}
const SCORES = {"Burt": 145, "Darla": 106, "June": 80, "Skip": 55, "Moe": 28}
var game
var route = 0
var reputation = 0
var friends = []
var waypoint = ""
var sprint = 0.0
var flight = 0.0
var parcel
var bottle


func setup(world):
	game = world
	parcel = game.props[2]
	bottle = game.props[6]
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
	if not game.articles.has(id):
		game.unlock(id)
		return true
	return false


func advance(dt):
	var p = game.player
	var pos = p.position
	var van = game.fleet[1]
	if (
		p.carried != parcel
		and parcel.position.distance_to(SHOP) < 2
		and parcel.linear_velocity.length() < 1.5
	):
		record("parcel")
	if (
		p.vehicle == van
		and route < GATES.size()
		and pos.distance_to(GATES[route]) < 3.35
		and abs(van.speed) > 1
	):
		route += 1
		if route == GATES.size():
			record("express")
	if flight > 0:
		flight -= dt
		if bottle.position.distance_to(MARSH) < 2 and bottle.position.y < .5:
			record("deposit")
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


func show_waypoint():
	if waypoint != "":
		var destination = PLACES[waypoint]
		if game.player.position.distance_to(destination) < 2.5:
			waypoint = ""
		else:
			marker(destination, waypoint.to_upper())
