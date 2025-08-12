package main

import "core:math"

SecondorderDynamics :: struct {
	k1, k2, k3: f32,
	xp:         Vec2f,
	y, yd:      Vec2f,
}

create_sod :: proc(f, z, r: f32, x0: Vec2f) -> (sod: SecondorderDynamics) {
	using sod
	k1 = z / (math.PI * f)
	k2 = 1 / math.pow(2 * math.PI * f, 2)
	k3 = r * z / (2 * math.PI * f)

	xp = x0
	y = x0
	yd = 0

	return
}

update_sod :: proc(
	dt: f32,
	x, xd: Vec2f,
	xd_unknown: bool,
	sod: ^SecondorderDynamics,
) -> (
	new_pos: Vec2f,
) {
	xd0: Vec2f
	if xd_unknown {
		xd0 = (x - sod.xp) / dt
		sod.xp = x
	} else {
		xd0 = xd
	}

	k2_stable := max(sod.k2, dt * dt / 2 + dt * sod.k1 / 2, dt * sod.k1)

	sod.y = sod.y + dt * sod.yd
	sod.yd =
		sod.yd + dt * (x + sod.k3 * xd0 - sod.y - sod.k1 * sod.yd) / k2_stable

	return sod.y
}
