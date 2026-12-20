extends RefCounted
# IDs are stored in the local checkpoint. All costumes use Jimmy's own rig.
const LOOKS = {
	"shorts": ["Cut-offs", 1, "Keep it simple. No extra multiplier."],
	"dress": ["Red dress", 4, "Wear it through the wedding arch for a shot at the front page."],
	"chicken":
	[
		"County chicken",
		3,
		"Flight school   ×5\nThrow mid-jump, fly off the pier or clear the cake."
	],
	"king":
	["Trailer king", 5, "Royal decree   ×4\nStart a chain that takes out three or more stalls."]
}
var items = {}
var wings = []
var cape
var tail
var phase = 0.
var active = "shorts"


func setup(skin):
	items.shorts = Art.joint(skin.outfit, Vector3.ZERO)
	items.dress = Art.joint(skin.outfit, Vector3.ZERO)
	var skirt = MeshInstance3D.new()
	skirt.mesh = CylinderMesh.new()
	skirt.mesh.top_radius = .205
	skirt.mesh.bottom_radius = .37
	skirt.mesh.height = .56
	skirt.mesh.material = Art.material("a23556")
	skirt.position.y = .79
	items.dress.add_child(skirt)
	Art.piece(items.dress, Vector3(0, 1.2, 0), Vector3(.52, .59, .43), "a23556", "egg")
	items.dress.hide()
	# Build the fitted parts only when the outfit is first worn.
	items.chicken = []
	items.king = []


func wear(skin, id):
	if id not in LOOKS:
		id = "shorts"
	if id == "chicken" and items.chicken.is_empty():
		bird(skin)
	if id == "king" and items.king.is_empty():
		royal(skin)
	active = id
	items.dress.visible = active == "dress"
	for look in ["chicken", "king"]:
		for part in items[look]:
			part.visible = look == id


func socket(skin, id, bone):
	var rig = skin.skeleton
	var name = "mixamorig_" + bone
	var anchor = BoneAttachment3D.new()
	rig.add_child(anchor)
	anchor.bone_name = name
	var mount = Art.joint(anchor, Vector3.ZERO)
	# Cancel the imported rest axes, preserving the live joint rotation.
	var rest = (
		skin.global_transform.affine_inverse()
		* rig.global_transform
		* rig.get_bone_global_rest(rig.find_bone(name))
	)
	mount.basis = rest.basis.inverse()
	items[id].append(mount)
	return mount


func bird(skin):
	var hat = socket(skin, "chicken", "Head")
	var white = "e5d7af"
	var gold = "d39439"
	var red = "a52b29"
	Art.piece(hat, Vector3(0, .122, -.036), Vector3(.36, .262, .398), white, "egg")
	Art.piece(hat, Vector3(0, .082, -.232), Vector3(.221, .079, .236), gold, "egg").rotation.x = -.09
	for i in 4:
		Art.piece(hat, Vector3(0, .244, -.137 + i * .075), Vector3(.066, .157 - .016 * i, .117), red, "egg").rotation.x = .34
	for side in [-1, 1]:
		Art.piece(hat, Vector3(.094 * side, .151, -.193), Vector3.ONE * .052, "231e17", "egg")
		Art.piece(hat, Vector3(.099 * side, .16, -.215), Vector3.ONE * .011, "fff5d1", "egg")
		Art.piece(hat, Vector3(.132 * side, -.006, -.109), Vector3(.059, .175, .093), red, "egg")
	var body = socket(skin, "chicken", "Spine2")
	Art.piece(body, Vector3(0, -.136, -.032), Vector3(.574, .638, .51), white, "egg")
	for i in 13:
		var angle = TAU * i / 13
		Art.piece(body, Vector3(sin(angle) * .211, .064, cos(angle) * .192 - .036), Vector3(.117, .153, .1), "d6b776" if i % 2 else white, "egg").rotation.z = (
			.36 * sin(angle)
		)
	for side in [-1, 1]:
		var wing = Art.joint(body, Vector3(side * .219, .049, .03))
		wings.append(wing)
		for j in 7:
			var p = Vector3(.052 * side, -.155 + j * .009, -.104 + .049 * j)
			var feather = Art.piece(
				wing, p, Vector3(.11, .387 - j * .014, .091), white if j % 2 else "ccb789", "egg"
			)
			feather.rotation.x = -.104 * j
		Art.piece(
			wing, Vector3(.076 * side, -.041, .006), Vector3(.144, .238, .315), "dfc998", "egg"
		)
	tail = Art.joint(body, Vector3(0, -.294, .151))
	for i in range(-3, 4):
		var plume = Art.piece(
			tail,
			Vector3(i * .047, .078, .103),
			Vector3(.086, .41, .092),
			["7b4530", "31504a", "d6b76c"][abs(i) % 3],
			"egg"
		)
		plume.rotation = Vector3(.98, 0, -i * .218)
	for foot in ["LeftFoot", "RightFoot"]:
		var ankle = socket(skin, "chicken", foot)
		Art.piece(ankle, Vector3(0, .05, 0), Vector3(.151, .09, .161), gold, "tube")


func royal(skin):
	var hat = socket(skin, "king", "Head")
	var gold = "dca749"
	var velvet = "842641"
	var fur = "f1e3c4"
	Art.piece(hat, Vector3(0, .128, -.038), Vector3(.346, .089, .364), gold, "tube")
	Art.piece(hat, Vector3(0, .178, -.038), Vector3(.319, .163, .344), velvet, "egg")
	for i in 10:
		var a = TAU * i / 10
		var edge = Vector3(.147 * sin(a), .177, .157 * cos(a) - .038)
		Art.piece(hat, edge, Vector3(.076, .148, .079), gold, "cone")
		Art.piece(hat, edge + Vector3.UP * .082, Vector3.ONE * .038, gold, "egg")
		Art.piece(
			hat,
			Vector3(.178 * sin(a), .128, .185 * cos(a) - .038),
			Vector3.ONE * .039,
			"174e51" if i % 2 else "922033",
			"egg"
		)
	var robe = socket(skin, "king", "Spine2")
	for i in 17:
		var a = TAU * i / 17
		Art.piece(
			robe,
			Vector3(.245 * sin(a), .09, .19 * cos(a) - .032),
			Vector3(.14, .125, .146),
			fur,
			"egg"
		)
		if i % 2:
			Art.piece(
				robe,
				Vector3(.263 * sin(a), .132, .233 * cos(a) - .032),
				Vector3.ONE * .034,
				"3d3128",
				"egg"
			)
		Art.piece(
			robe,
			Vector3(.243 * sin(a), .003, .19 * cos(a) - .032),
			Vector3(.12, .139, .125),
			velvet,
			"egg"
		)
	Art.piece(robe, Vector3(0, .011, -.276), Vector3(.104, .12, .045), gold, "egg")
	Art.piece(robe, Vector3(0, .011, -.299), Vector3(.052, .066, .023), "17574c", "egg")
	cape = Art.joint(robe, Vector3(0, .084, .129))
	# Overlapping folds flare towards the hem.
	for i in range(-6, 7):
		var edge = abs(i) == 6
		var fold = Art.joint(cape, Vector3(i * .042, 0, .044 * cos(i * .23) + .011 * (i % 2)))
		fold.rotation.z = i * .024
		Art.piece(fold, Vector3(0, -.469, .075), Vector3(.083, .97, .08), gold if edge else velvet, "tube").rotation.x = -.16
		Art.piece(fold, Vector3(0, -.946, .15), Vector3(.089, .055, .098), fur, "egg")


func animate(dt, air, seat, speed):
	phase = fmod(phase + dt, TAU * 10.)
	if active == "chicken":
		var flap = (.36 + sin(phase * 16.) * .38) if air else .05 * sin(phase * 7.)
		for i in 2:
			wings[i].rotation.z = (1 if i else -1) * (.22 + flap)
			wings[i].rotation.x = -.3 if seat else -.099
		tail.rotation.x = .12 * sin(phase * 9.) - (.62 if seat else 0.)
	elif active == "king":
		cape.scale.y = .56 if seat else 1.
		cape.rotation.x = -(.54 if seat else .13) - minf(.44, speed * .062) - .047 * sin(phase * 8.)
