extends StaticBody3D
# The reader stands in front of the dispenser. Keep the prompt outside
# the cabinet so line-of-sight checks still reject Jimmy inside his trailer.
const LOCATION = Vector3(4.95, 0., 3.53)
const READER = LOCATION + Vector3(0, 0, .55)
var game
var headline


func setup(world):
	game = world
	position = LOCATION
	Art.box(self, Vector3(0, .79, 0), Vector3(.96, 1.58, .57))
	Art.piece(self, Vector3(0, .05, 0), Vector3(1.03, .10, .65), "233537")
	Art.piece(self, Vector3(0, .34, 0), Vector3(.65, .59, .48), "a13826")
	Art.piece(self, Vector3(0, 1.02, 0), Vector3(.94, .96, .55), "c2452d")
	Art.piece(self, Vector3(0, 1.51, 0), Vector3(1.02, .17, .64), "9b3824")
	Art.sign(self, Vector3(0, 1.51, .325), "GAZETTE", .0027)
	Art.piece(self, Vector3(0, 1.02, .29), Vector3(.78, .72, .05), "18373b")
	Art.piece(self, Vector3(0, 1.01, .32), Vector3(.68, .59, .018), "f4e4bd")
	Art.piece(self, Vector3(0, 1.21, .34), Vector3(.61, .12, .015), "25484a")
	Art.sign(self, Vector3(0, 1.21, .354), "FLORIDA MAN", .00143)
	Art.piece(self, Vector3(-.16, .98, .34), Vector3(.26, .25, .015), "536b54")
	Art.piece(self, Vector3(-.16, 1.02, .36), Vector3(.082, .10, .01), "d5b57c", "egg")
	Art.piece(self, Vector3(-.16, .92, .36), Vector3(.19, .09, .01), "e6dab5", "egg")
	for n in 7:
		Art.piece(self, Vector3(.16, 1.096 - n * .038, .34), Vector3(.27, .014, .014), "45443a")
	Art.piece(self, Vector3(0, .78, .34), Vector3(.61, .036, .025), "993d28")
	Art.piece(self, Vector3(0, .64, .32), Vector3(.44, .046, .12), "ccc5a5")
	headline = Art.sign(self, Vector3(0, 1.95, 0), "REAL HEADLINES", .0031)
	headline.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	if headline is Label3D:
		headline.visibility_range_end = 12.0


func prompt():
	return "Read the Gazette   /   Real headlines"


func interact(_player):
	var ui = game.ui
	if game.news.active != "":
		ui.headlines()
		return
	var first = game.news.Desk.next_story(game.crazy.editions, "")
	if first == "":
		ui.sunday()
	else:
		ui.headlines(first)
