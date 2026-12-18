extends Node3D
# Adapter contract for a future imported rig and AnimationTree.
var shirt = "e3d8b9"
var flesh = "c28a66"
var hat = "744637"
var root
var torso
var arms = []
var legs = []
var knees = []
signal knocked_down(seconds)
var action = ""
var remaining = 0.0
var duration = 1.0
var phase = 0.0


func _ready():
	root = Art.joint(self, Vector3(0, 0.93, 0))
	torso = Art.joint(root, Vector3.ZERO)
	Art.piece(torso, Vector3(0, 0.29, 0), Vector3(0.49, 0.68, 0.32), shirt, "egg")
	Art.piece(torso, Vector3(0, 0.12, 0), Vector3(0.415, 0.34, 0.31), shirt, "tube")
	Art.piece(torso, Vector3(0, 0.59, 0), Vector3(0.14, 0.2, 0.13), flesh, "tube")
	Art.piece(torso, Vector3(0, 0.73, 0), Vector3(0.239, 0.31, 0.245), flesh, "egg")
	Art.piece(torso, Vector3(0, 0.72, -0.124), Vector3(0.05, 0.072, 0.06), flesh, "egg")
	Art.piece(torso, Vector3(0, 0.735, 0.065), Vector3(0.255, 0.27, 0.18), "39291f", "egg")
	Art.piece(torso, Vector3(0, 0.827, 0), Vector3(0.274, 0.165, 0.29), hat, "egg")
	Art.piece(torso, Vector3(0, 0.798, -0.15), Vector3(0.26, 0.025, 0.22), hat, "egg")
	Art.piece(root, Vector3.ZERO, Vector3(0.435, 0.31, 0.31), "405066", "egg")
	# Oil stains on the vest and scuffs in the denim
	for i in 5:
		Art.piece(
			torso,
			Vector3(0.05 + 0.027 * sin(i * 3), 0.1 + i * 0.018, 0.149),
			Vector3(0.04, 0.05, 0.012),
			"9e8b67",
			"egg"
		)
	for side in [-1, 1]:
		Art.piece(
			torso, Vector3(side * 0.05, 0.75, -0.113), Vector3(0.027, 0.016, 0.015), "241910", "egg"
		)
		Art.piece(torso, Vector3(0.154 * side, 0.456, 0), Vector3(0.24, 0.146, 0.154), shirt, "egg")
		Art.piece(
			torso, Vector3(0.122 * side, 0.522, 0), Vector3(0.081, 0.174, 0.202), shirt, "egg"
		)
		var arm = Art.joint(torso, Vector3(side * 0.222, 0.46, 0))
		arms.append(arm)
		Art.piece(arm, Vector3(0, -0.13, 0), Vector3(0.154, 0.4, 0.16), flesh, "egg")
		Art.piece(arm, Vector3(0, -0.15, 0), Vector3(0.156, 0.055, 0.164), "3c4037", "tube")
		var elbow = Art.joint(arm, Vector3(0, -0.29, 0))
		elbow.rotation.x = 0.29
		Art.piece(elbow, Vector3(0, -0.136, 0), Vector3(0.112, 0.35, 0.11), flesh, "egg")
		Art.piece(elbow, Vector3(0, -0.32, 0), Vector3(0.098, 0.16, 0.12), flesh, "egg")
		var leg = Art.joint(root, Vector3(side * 0.114, 0, 0))
		legs.append(leg)
		Art.piece(leg, Vector3(0, -0.193, 0), Vector3(0.208, 0.42, 0.244), "405066", "tube")
		Art.piece(leg, Vector3(0, -0.365, 0), Vector3(0.213, 0.045, 0.248), "65778d", "tube")
		var knee = Art.joint(leg, Vector3(0, -0.41, 0))
		knees.append(knee)
		Art.piece(knee, Vector3(0, -0.18, 0), Vector3(0.14, 0.46, 0.16), flesh, "egg")
		Art.piece(knee, Vector3(0, -0.43, -0.055), Vector3(0.19, 0.19, 0.34), "b0aa97", "egg")


func play(clip, seconds):
	if clip == "fall":
		knocked_down.emit(seconds)
	action = clip
	remaining = seconds
	duration = seconds


func animate(dt, speed, air = false, duck = false, holding = false):
	remaining = max(0, remaining - dt)
	var progress = 1 - remaining / duration
	var hit = sin(PI * progress) if remaining > 0 else 0
	var stride = min(speed / 5, 1.0)
	phase += dt * (2.0 + min(speed, 7) * 1.65)
	var bend = 0.92 if duck else 0.0
	var fall = clamp(min(progress * 5, (1 - progress) * 3), 0, 1) if action == "fall" else 0
	root.position.y = 0.93 + sin(phase * 2) * 0.032 * stride - 0.32 * bend - fall * 0.68
	root.rotation.x = fall * 1.53
	torso.rotation.x = -0.23 * stride - 0.38 * bend + sin(phase) * 0.018
	if action == "hit":
		torso.rotation.x += hit * 0.63
	if action == "pickup":
		torso.rotation.x -= hit * 0.95
	for i in 2:
		var swing = sin(phase + i * PI) * stride
		legs[i].rotation.x = bend + 0.82 * swing
		knees[i].rotation.x = -1.74 * bend - max(0, -cos(phase + i * PI)) * stride
		arms[i].rotation.x = 1.28 if holding else -swing * 0.78
		if air:
			legs[i].rotation.x = 0.65 - i * 0.9
		if action == "kick" and i == 1:
			legs[i].rotation.x += 1.7 * hit
		if action == "punch" and i == 0:
			arms[i].rotation.x += 1.62 * hit
		if action in ["throw", "stretch"]:
			arms[i].rotation.x += 2.6 * hit
