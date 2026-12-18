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


func hint(action):
	for event in InputMap.action_get_events(action):
		if event is InputEventKey or event is InputEventMouseButton:
			if event is InputEventKey and event.keycode in ARROWS.values():
				continue
			return event.as_text().replace(" (Physical)", "")
	return action.capitalize()
