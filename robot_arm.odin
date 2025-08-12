package main

import "core:c"
import "core:math/linalg"
import rl "vendor:raylib"

ROBOT_ARM_JOINT_RADIUS :: 10
ROBOT_ARM_THICKNESSS :: 5

RobotArm :: struct {
	chain:    Chain,
	reaching: bool,
}

robot_arm_create :: proc(pos: Vec2f) -> (robot_arm: RobotArm) {
	robot_arm.chain = chain_create(pos, 3, 100, 3 * linalg.PI / 4, true)

	return
}

robot_arm_destroy :: proc(robot_arm: ^RobotArm) {
	chain_destroy(&robot_arm.chain)
}

robot_arm_update :: proc(robot_arm: ^RobotArm) {
	using robot_arm

	if rl.IsMouseButtonDown(rl.MouseButton.LEFT) {
		mouse_pos := rl.GetMousePosition()
		hand_pos := chain.joints[0]

		if linalg.distance(mouse_pos, hand_pos) < ROBOT_ARM_JOINT_RADIUS {
			reaching = true
		}

		if reaching {
			chain_update(mouse_pos, &chain, SCREEN_CENTER + {0, 200})
		}

	} else {
		reaching = false
	}
}

robot_arm_render :: proc(robot_arm: ^RobotArm) {
	using robot_arm

	for joint, i in chain.joints {
		rl.DrawCircle(
			i32(joint.x),
			i32(joint.y),
			ROBOT_ARM_JOINT_RADIUS,
			COL_WHITE,
		)

		if i != 0 {
			last_joint := chain.joints[i - 1]
			rl.DrawLine(
				c.int(joint.x),
				c.int(joint.y),
				c.int(last_joint.x),
				c.int(last_joint.y),
				COL_WHITE,
			)
		}

		ang_vec :=
			joint +
			Vec2f{linalg.cos(chain.angles[i]), linalg.sin(chain.angles[i])} *
				50

		rl.DrawLine(
			c.int(joint.x),
			c.int(joint.y),
			c.int(ang_vec.x),
			c.int(ang_vec.y),
			COL_GREEN,
		)
	}
}
