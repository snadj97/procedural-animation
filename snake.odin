package main

import "core:c"
import "core:math/linalg"
import rl "vendor:raylib"

Snake :: struct {
	chain: Chain,
	radia: [dynamic]f32,
}

snake_create :: proc(pos: Vec2f) -> (snake: Snake) {
	snake.radia = make([dynamic]f32, context.allocator)
	append(&snake.radia, 52, 58, 40, 60, 68, 71, 65, 50, 28, 15, 11, 9, 7, 7)
	snake.chain = chain_create(pos, len(snake.radia), 100, linalg.PI / 4)

	return
}

snake_destroy :: proc(snake: ^Snake) {
	chain_destroy(&snake.chain)
	delete(snake.radia)
}

snake_update :: proc(snake: ^Snake) {
	using snake

	if rl.IsMouseButtonDown(rl.MouseButton.LEFT) {
		mouse_pos := rl.GetMousePosition()
		snake_head_pos := chain.joints[0]

		if linalg.distance(mouse_pos, snake_head_pos) < radia[0] {
			chain_update(mouse_pos, &chain)
		}
	}
}

snake_render :: proc(snake: ^Snake) {
	using snake

	for joint, i in chain.joints {
		rl.DrawRing(
			joint,
			radia[i] - POINT_WIDTH,
			radia[i],
			0,
			360,
			64,
			COL_WHITE,
		)
		ang_vec :=
			joint +
			Vec2f{linalg.cos(chain.angles[i]), linalg.sin(chain.angles[i])} *
				30
		rl.DrawLine(
			c.int(joint.x),
			c.int(joint.y),
			c.int(ang_vec.x),
			c.int(ang_vec.y),
			COL_GREEN,
		)
	}
}
