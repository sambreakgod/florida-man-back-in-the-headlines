extends Node

const ARROWS = {"forward": KEY_UP, "back": KEY_DOWN, "left": KEY_LEFT, "right": KEY_RIGHT}
const KEYS = {
	"forward": KEY_W,
	"back": KEY_S,
	"left": KEY_A,
	"right": KEY_D,
	"slow": KEY_ALT,
	"run": KEY_SHIFT,
	"jump": KEY_SPACE,
	"duck": KEY_CTRL,
	"use": KEY_E,
	"toss": KEY_Q,
	"punch": MOUSE_BUTTON_LEFT,
	"kick": KEY_F,
	"dodge": KEY_C,
	"photo": KEY_P,
	"book": KEY_TAB
}
const PAD = {
	"slow": JOY_BUTTON_RIGHT_STICK,
	"run": JOY_BUTTON_LEFT_STICK,
	"jump": JOY_BUTTON_A,
	"duck": JOY_BUTTON_B,
	"use": JOY_BUTTON_Y,
	"toss": JOY_BUTTON_RIGHT_SHOULDER,
	"punch": JOY_BUTTON_X,
	"kick": JOY_BUTTON_DPAD_UP,
	"dodge": JOY_BUTTON_LEFT_SHOULDER,
	"photo": JOY_BUTTON_DPAD_DOWN,
	"book": JOY_BUTTON_BACK
}
const STICK = {"forward": "LS ↑", "back": "LS ↓", "left": "LS ←", "right": "LS →"}
const BUTTONS = {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_BACK: "Back",
	JOY_BUTTON_DPAD_LEFT: "D-pad ←", JOY_BUTTON_DPAD_RIGHT: "D-pad →",
	JOY_BUTTON_DPAD_UP: "D-pad ↑", JOY_BUTTON_DPAD_DOWN: "D-pad ↓"
}
var using_pad = false
var prefs = ConfigFile.new()
var sensitivity = 1.0


func _ready():
	prefs.load("user://controls.cfg")
	sensitivity = prefs.get_value("camera", "speed", 1.0)
	for action in KEYS:
		InputMap.add_action(action, 0.22)
		var key = InputEventKey.new()
		key.physical_keycode = KEYS[action]
		var mouse = InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event(
			action, prefs.get_value("keys", action, mouse if action == "punch" else key)
		)
		if action in ARROWS:
			var arrow = InputEventKey.new()
			arrow.keycode = ARROWS[action]
			InputMap.action_add_event(action, arrow)
		if action in PAD:
			var pad = InputEventJoypadButton.new()
			pad.button_index = PAD[action]
			InputMap.action_add_event(action, prefs.get_value("pad", action, pad))
	for i in 4:
		var stick = InputEventJoypadMotion.new()
		stick.axis = i / 2
		stick.axis_value = -1 if i % 2 == 0 else 1
		InputMap.action_add_event(["left", "right", "forward", "back"][i], stick)


func note_input(event):
	if event is InputEventJoypadMotion:
		if absf(event.axis_value) > .4:
			using_pad = true
	elif event is InputEventJoypadButton and event.pressed:
		using_pad = true
	elif (event is InputEventKey or event is InputEventMouseButton) and event.pressed:
		using_pad = false


func conflict(action, event):
	for other in KEYS:
		if other == action:
			continue
		for old in InputMap.action_get_events(other):
			if old is InputEventKey and event is InputEventKey:
				if old.physical_keycode and old.physical_keycode == event.physical_keycode:
					return other
				if old.keycode and old.keycode == event.keycode:
					return other
			elif old is InputEventJoypadButton and event is InputEventJoypadButton:
				if old.button_index == event.button_index:
					return other
			elif old is InputEventMouseButton and event is InputEventMouseButton:
				if old.button_index == event.button_index:
					return other
	return ""


func bind(action, event):
	var pad = event is InputEventJoypadButton
	for old in InputMap.action_get_events(action):
		if old is InputEventKey and old.keycode in ARROWS.values():
			continue
		if (old is InputEventJoypadButton) == pad and not old is InputEventJoypadMotion:
			InputMap.action_erase_event(action, old)
	InputMap.action_add_event(action, event)
	prefs.set_value("pad" if pad else "keys", action, event)
	save()


func save():
	prefs.set_value("camera", "speed", sensitivity)
	prefs.save("user://controls.cfg")


func pad_hint(action):
	if action in STICK:
		return STICK[action]
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton:
			return BUTTONS.get(event.button_index, "Pad %d" % event.button_index)
	return ""


func hint(action):
	return pad_hint(action) if using_pad else key_hint(action)


func key_hint(action):
	for event in InputMap.action_get_events(action):
		if event is InputEventKey or event is InputEventMouseButton:
			if event is InputEventKey and event.keycode in ARROWS.values():
				continue
			return event.as_text().replace(" (Physical)", "")
	return action.capitalize()
