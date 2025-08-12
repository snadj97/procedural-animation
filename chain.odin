package main

import "core:log"
import "core:math/linalg"

Chain :: struct {
	link_size:        uint,
	angle_constraint: f32,
	joints:           [dynamic]Vec2f,
	angles:           [dynamic]f32,
	anchored:         bool,
}

chain_create :: proc(
	origin: Vec2f,
	joint_count: uint,
	link_size: uint,
	angle_constraint: f32,
	anchored: bool = false,
) -> (
	chain: Chain,
) {
	using chain

	joints = make([dynamic]Vec2f, context.allocator)
	angles = make([dynamic]f32, context.allocator)
	link_size = link_size
	angle_constraint = angle_constraint
	anchored = anchored

	append(&joints, origin)
	append(&angles, 0)

	for i in 1 ..< joint_count {
		prev := joints[i - 1]
		append(&joints, Vec2f{prev.x - f32(link_size), prev.y})
		append(&angles, 0)
	}

	return
}

chain_destroy :: proc(chain: ^Chain) {
	delete(chain.joints)
	delete(chain.angles)
}

chain_update :: proc(new_pos: Vec2f, chain: ^Chain, anchor: Vec2f = {}) {
	signed_angle_relative_to_x_axis :: proc(v: Vec2f) -> f32 {
		return linalg.atan2(v.y, v.x)
	}

	using chain

	if joints[0] == new_pos do return

	num_joints := len(joints)

	// FABRIK - Forward
	joints[0] = new_pos
	diff := joints[0] - joints[1]
	angles[0] = signed_angle_relative_to_x_axis(diff)

	for i in 1 ..< num_joints {
		diff := joints[i - 1] - joints[i]
		current_angle := signed_angle_relative_to_x_axis(diff)

		if !anchored {
			angles[i] = constrain_angle(
				current_angle,
				angles[i - 1],
				angle_constraint,
			)
		} else {
			angles[i] = current_angle
		}

		angle_vec := Vec2f{linalg.cos(angles[i]), linalg.sin(angles[i])}
		scaled := constrain_distance(angle_vec, f32(link_size))
		joints[i] = joints[i - 1] - scaled
	}

	// FABRIK - Backward
	if anchored {
		log.infof("{}", anchor)
		joints[num_joints - 1] = anchor // [2]

		for i := num_joints - 1; i > 0; i -= 1 {
			diff := joints[i - 1] - joints[i]
			current_angle := signed_angle_relative_to_x_axis(diff)

			if i < (num_joints - 1) {
				angles[i] = constrain_angle(
					current_angle,
					angles[i + 1],
					angle_constraint,
				)
			}

			angle_vec := Vec2f{linalg.cos(angles[i]), linalg.sin(angles[i])}
			scaled := constrain_distance(angle_vec, f32(link_size))
			joints[i - 1] = joints[i] + scaled
		}

		angles[0] = angles[1]
	}
}

constrain_distance :: proc(input: Vec2f, distance: f32) -> Vec2f {
	current_distance := linalg.length(input)
	return (input / current_distance) * distance
}

constrain_angle :: proc(target, anchor, max_delta: f32) -> f32 {
	// Step 1: Compute the signed angular difference from anchor to target
	diff := target - anchor

	// Step 2: Wrap the difference to [-π, π] — ensures shortest rotation
	diff = linalg.mod(diff + linalg.PI, 2 * linalg.PI)
	if diff < 0 {
		diff += 2 * linalg.PI
	}
	diff -= linalg.PI

	// Step 3: Clamp the angle difference to within the max allowed change
	diff = linalg.clamp(diff, -max_delta, max_delta)

	// Step 4: Return the new angle
	return anchor + diff
}
