extends Control
var game
var zoom = 1.85


func at(point):
	return Vector2(112 + point.x * zoom, 103 + (point.z - 7) * zoom)


func _draw():
	if not game.player:
		return
	draw_rect(Rect2(0, 0, 224, 206), Color("112d2eef"))
	draw_rect(Rect2(0, 0, 224, 206), Color("e4bc6c"), false, 2)
	var road = Color("876f54")
	for z in [7, -19, 33]:
		draw_line(at(Vector3(-41, 0, z)), at(Vector3(27, 0, z)), road, 8)
	draw_line(at(Vector3(27, 0, -37)), at(Vector3(27, 0, 51)), Color("738688"), 14)
	for x in [-30, -15, 0, 15]:
		for z in [0, 14, -12]:
			draw_rect(
				Rect2(at(Vector3(x, 0, z)) - Vector2(10, 5), Vector2(20, 10)), Color("aba68c")
			)
	for z in [2, 17, 34, -21]:
		draw_rect(Rect2(at(Vector3(40, 0, z)) - Vector2(11, 8), Vector2(22, 16)), Color("ab7556"))
	draw_rect(Rect2(at(Vector3(-37, 0, 35)), Vector2(55, 25)), Color("385f55"))
	draw_rect(Rect2(at(Vector3(-3, 0, 22)), Vector2(24, 12)), Color("56a0a0"))
	if game.market:
		for stand in game.market.stalls:
			if stand.visible:
				draw_circle(at(stand.position), 2.25, Color("ffbd52"))
	for car in game.fleet:
		draw_circle(at(car.position), 3.3, Color("97d6e3"))
	if game.stars:
		draw_circle(at(game.sheriff.position), 4, Color("ff6456"))
		if game.stars > 1:
			draw_circle(at(game.backup.position), 4, Color("ff6456"))
	if game.news:
		var box = at(game.news.dispenser.LOCATION)
		draw_rect(Rect2(box - Vector2(4, 4), Vector2(8, 8)), Color("142e29"))
		draw_rect(Rect2(box - Vector2(3, 3), Vector2(6, 6)), Color("71edbd"))
	if game.marker.visible:
		draw_arc(at(game.marker.position), 7, 0, TAU, 18, Color("ffbf45"), 2)
	var p = at(game.player.position)
	var dir = -game.player.pivot.global_basis.z
	var tip = Vector2(dir.x, dir.z)
	draw_colored_polygon(
		[p + tip * 9, p - tip * 5 + tip.orthogonal() * 5, p - tip * 5 - tip.orthogonal() * 5],
		Color.WHITE
	)
	draw_string(ThemeDB.fallback_font, Vector2(8, 20), "N ↑", HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
