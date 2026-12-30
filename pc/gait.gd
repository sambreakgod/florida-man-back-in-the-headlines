extends RefCounted
# One cycle spans two steps. During stance the ankle travels backwards by
# the same distance as the capsule moves forward on a straight, level path.
var cycle = 0.0
var contact = false
var pace = 0.0
var weight = 0.0
var flight = 0.0
var upper = .446
var lower = .40
var hip_drop = 0.0
var crouch_drop = 0.0
var step_length = 0.0
var support = .56
var swing = 0.0
var sway = 0.0
var player_profile = false


func advance(dt, speed, air, crouch, landing):
	pace = lerpf(pace, clampf(speed, 0, 7.2 if player_profile else 6.), 1 - exp(-dt * 18))
	var run = smoothstep(1.8, 4.2, pace)
	weight = smoothstep(.02, .85, pace)
	flight = move_toward(flight, float(air), dt * 9)
	step_length = (.48 + .16 * minf(1., pace / 1.65) + .52 * run) * (1. - .23 * crouch)
	support = .55 - .23 * run
	if player_profile:
		# Shorter steps at walking pace fit Jimmy's shorter imported legs.
		step_length *= lerpf(.88, 1.23, run) + .27 * smoothstep(4.2, 7.2, pace)
		support = lerpf(.62, .34, run)
	var old = cycle
	cycle = fposmod(cycle + minf(speed / (step_length * 2.), 3.2 if player_profile else 2.45) * dt, 1.)
	contact = not air and int(old * 2) != int(cycle * 2) and weight > .3
	swing = cos(TAU * cycle) * weight
	sway = sin(TAU * cycle) * weight
	# Lowest hips at double support in a walk and mid-stance in a run.
	var bounce = .5 + .5 * cos(TAU * 2 * cycle)
	hip_drop = weight * lerpf(.009 + .057 * bounce, .078 - .065 * bounce, run)
	crouch_drop = (.205 * crouch + .091 * landing) * (upper + lower) / .734
	hip_drop = (hip_drop + crouch_drop) * (1. - flight)


func leg(side):
	var t = fposmod(cycle + .5 * side, 1.)
	var forward = step_length * (support - 2 * minf(t, support))
	var lift = 0.
	var roll = .12 * (1. - smoothstep(0, .12, t))
	var push = smoothstep(support - .12, support, t)
	var run = smoothstep(1.8, 4.2, pace)
	if t > support:
		var u = (t - support) / (1. - support)
		forward += 2 * step_length * support * smoothstep(0., 1., u)
		lift = (.092 + .23 * run) * sin(u * PI) * (1. + .45 * cos(u * PI))
		push *= 1. - smoothstep(.15, .81, u)
		roll = .12 * smoothstep(.64, .96, u)
	roll -= (.39 + .45 * run) * push
	lift += .12 * maxf(0, -roll) + .052 * maxf(0, roll)
	var down = upper + lower - hip_drop - lift * weight
	forward *= weight
	var reach = clampf(Vector2(forward, down).length(), absf(upper - lower) + .001, upper + lower)
	var knee = -acos(
		clampf((reach * reach - upper * upper - lower * lower) / (2 * upper * lower), -1., 1.)
	)
	var thigh = atan2(forward, down) + atan2(-lower * sin(knee), upper + lower * cos(knee))
	return Vector3(thigh, knee, roll * weight - thigh - knee).lerp(
		Vector3(.8 - side * .99, -1.06 + .38 * side, -.15), flight
	)
