package main

import "core:c"
import "core:log"
import "core:math/linalg"
import rl "vendor:raylib"

Lizard :: struct {
	body:   Chain,
	body_r: [dynamic]f32,
	legs:   [4]LizardLeg,
}

LegSide :: enum {
	Left,
	Right,
}

LegSideValue :: [LegSide]f32 {
	.Left  = -linalg.PI / 2,
	.Right = linalg.PI / 2,
}

g_leg_side_val := LegSideValue

LizardLeg :: struct {
	body:       Chain,
	anchor_idx: int,
	side:       LegSide,
}

lizard_create :: proc(pos: Vec2f) -> (lizard: Lizard) {
	using lizard

	body_r = make([dynamic]f32, context.allocator)
	append(
		&body_r,
		30,
		45,
		35,
		40,
		50,
		55,
		53,
		50,
		42,
		30,
		18,
		12,
		10,
		9,
		9,
		9,
		9,
		8,
	)
	body = chain_create(pos, len(body_r), 50, 3 * linalg.PI / 8)

	legs[0].side = .Left
	legs[0].anchor_idx = 4
	legs[1].side = .Right
	legs[1].anchor_idx = 4
	legs[2].side = .Left
	legs[2].anchor_idx = 7
	legs[3].side = .Right
	legs[3].anchor_idx = 7

	for &leg in legs {
		a := body.angles[leg.anchor_idx] + g_leg_side_val[leg.side]

		scaled :=
			body.joints[leg.anchor_idx] +
			body_r[leg.anchor_idx] * Vec2f{linalg.cos(a), linalg.sin(a)}

		leg.body = chain_create(scaled, 3, 30, linalg.PI / 2, true)
		chain_update(
			scaled + ({-100, -100} if leg.side == .Left else {-100, 100}),
			&leg.body,
			scaled,
		)
	}

	return
}

lizard_destroy :: proc(lizard: ^Lizard) {
	using lizard

	delete(body_r)
	chain_destroy(&body)
	for &leg in legs {
		chain_destroy(&leg.body)
	}
}

lizard_update :: proc(lizard: ^Lizard) {
	using lizard

	if rl.IsMouseButtonDown(rl.MouseButton.LEFT) {
		mouse_pos := rl.GetMousePosition()
		lizard_head_pos := body.joints[0]
		lizard_head_radius := body_r[0]

		if linalg.distance(mouse_pos, lizard_head_pos) < lizard_head_radius {
			chain_update(mouse_pos, &body)

			for &leg in legs {a :=
					body.angles[leg.anchor_idx] + g_leg_side_val[leg.side]

				scaled :=
					body.joints[leg.anchor_idx] +
					body_r[leg.anchor_idx] *
						Vec2f{linalg.cos(a), linalg.sin(a)}

				chain_update(
					scaled +
					({-100, -100} if leg.side == .Left else {-100, 100}),
					&leg.body,
					scaled,
				)

			}
		}
	}
}

lizard_render :: proc(lizard: ^Lizard) {
	using lizard

	for joint, i in body.joints {
		rl.DrawRing(
			joint,
			body_r[i] - POINT_WIDTH,
			body_r[i],
			0,
			360,
			64,
			COL_WHITE,
		)

		ang_vec :=
			joint +
			Vec2f{linalg.cos(body.angles[i]), linalg.sin(body.angles[i])} * 30

		rl.DrawLine(
			c.int(joint.x),
			c.int(joint.y),
			c.int(ang_vec.x),
			c.int(ang_vec.y),
			COL_GREEN,
		)

	}

	for leg in legs {
		for joint, i in leg.body.joints {
			rl.DrawRing(joint, 5, 10, 0, 360, 32, COL_WHITE)

			if i == 0 do continue

			rl.DrawLine(
				c.int(leg.body.joints[i - 1].x),
				c.int(leg.body.joints[i - 1].y),
				c.int(leg.body.joints[i].x),
				c.int(leg.body.joints[i].y),
				COL_WHITE,
			)
		}
	}
}
