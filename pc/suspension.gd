extends RefCounted
# Visual spring channels are pitch in radians, heave in metres, roll in radians.
var offset = Vector3.ZERO
var impulse = Vector3.ZERO
var last_speed = 0.
var spin = 0.
var last_turn = 0.


func moving():
	return (
		offset.length_squared() + impulse.length_squared() > .000001
		or last_turn != 0
		or last_speed != 0
	)


func animate(car, dt):
	var mower = car.model == "mower"
	var radius = .267 if car.power else (.31 if mower else .42)
	var acceleration = clampf((car.speed - last_speed) / maxf(dt, .001), -18., 18.)
	last_speed = car.speed
	last_turn = car.turn
	spin = fposmod(spin - dt * car.speed / radius, TAU)
	var steer = .49 * car.turn
	var corner = clampf(car.turn * car.speed / 12., -1, 1)
	var roughness = minf(absf(car.speed) * .001, .014) if absf(car.position.x - 27) > 4.5 else .002
	var chatter = roughness * sin(2 * spin) * minf(absf(car.speed), 1)
	var target = Vector3(.003 * acceleration, chatter, -corner * .062)
	if car.air > 0:
		target = Vector3((car.air - car.duration * .5) * .7, .032, corner * .034)
	# Substep for stable response at low physics rates.
	var count = maxi(1, ceili(dt * 100))
	var step = dt / count
	for i in count:
		impulse += ((target - offset) * 178. - impulse * 15.) * step
		offset += impulse * step
	var pivot = car.chassis
	pivot.rotation = Vector3(offset.x, 0, offset.z)
	pivot.position.y = .49 + offset.y
	for wheel in car.wheels:
		var yaw = steer if wheel.position.z < 0 else 0.
		wheel.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, spin)
	if car.open_seat:
		car.wheel_column.basis = (
			Basis(Vector3.RIGHT, .73 if mower else 0.) * Basis(Vector3.UP, steer * 1.45)
		)
		if car.driver:
			var rider = car.driver.skin
			var seat = pivot.transform * Vector3(0, -.49, .46)
			rider.transform = Transform3D(car.basis * pivot.basis, car.basis * seat)
			rider.steer = car.turn
			rider.driving_pitch = offset.x * .62 + impulse.y * .047
			rider.animate(dt, 0., car.air > 0)
