package main

import "core:c"
import "core:math/linalg"
import rl "vendor:raylib"

Ball :: struct {
	pos: Vec2f,
	r:   f32,
}

DynamicBalls :: struct {
	sod:    SecondorderDynamics,
	b1, b2: Ball,
}

dynamic_balls_create :: proc(pos: Vec2f) -> (balls: DynamicBalls) {
	balls.b1 = Ball {
		pos = pos,
		r   = 30,
	}
	balls.b2 = balls.b1
	balls.b2.r = 10
	balls.sod = create_sod(1.5, 0.5, 2, balls.b1.pos)

	return
}

dynamic_balls_update :: proc(balls: ^DynamicBalls, dt: f32) {
	if rl.IsMouseButtonDown(rl.MouseButton.LEFT) {
		mouse_pos := rl.GetMousePosition()
		if linalg.distance(mouse_pos, balls.b1.pos) < balls.b1.r {
			balls.b1.pos = mouse_pos
		}
	}

	if linalg.length(balls.b1.pos - balls.b2.pos) > 0.000001 {
		balls.b2.pos = update_sod(dt, balls.b1.pos, {}, true, &balls.sod)
	}
}

dynamic_balls_render :: proc(balls: ^DynamicBalls) {
	using balls

	rl.DrawRing(b1.pos, b1.r - 5, b1.r, 0, 360, 32, COL_WHITE)
	rl.DrawCircle(c.int(b2.pos.x), c.int(b2.pos.y), b2.r, COL_RED)

}
