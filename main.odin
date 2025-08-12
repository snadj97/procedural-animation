package main

import "core:c"
import "core:log"
import "core:math/linalg"
import rl "vendor:raylib"

WINDOW_WIDTH :: 1000
WINDOW_HEIGHT :: 1000
SCREEN_CENTER :: Vec2f{WINDOW_WIDTH / 2, WINDOW_HEIGHT / 2}

COL_BACKGROUND :: rl.Color{47, 58, 69, 255}
COL_WHITE :: rl.Color{255, 255, 255, 255}
COL_GREEN :: rl.Color{80, 150, 80, 255}
COL_RED :: rl.Color{150, 80, 80, 255}

POINT_DISTANCE :: 70
POINT_WIDTH :: 5
DOT_RADIUS :: 5

Vec2i :: [2]int
Vec2f :: [2]f32

State :: struct {
	snake:     Snake,
	robot_arm: RobotArm,
	balls:     DynamicBalls,
	lizard:    Lizard,
}

state: State

init :: proc() {
	using state

	snake = snake_create({WINDOW_WIDTH / 2 + 200, WINDOW_HEIGHT / 2})
	balls = dynamic_balls_create({WINDOW_WIDTH / 2, WINDOW_HEIGHT / 2 - 200})
	robot_arm = robot_arm_create(
		{WINDOW_WIDTH / 2 + 200, WINDOW_HEIGHT / 2 + 200},
	)
	lizard = lizard_create(SCREEN_CENTER + Vec2f{0, 300})
}

update :: proc() {
	using state

	dt := rl.GetFrameTime()

	snake_update(&snake)
	dynamic_balls_update(&balls, dt)
	robot_arm_update(&robot_arm)
	lizard_update(&lizard)
}

render :: proc() {
	using state

	rl.BeginDrawing()
	rl.ClearBackground(COL_BACKGROUND)

	// Render stuff here...

	snake_render(&snake)
	dynamic_balls_render(&balls)
	robot_arm_render(&robot_arm)
	lizard_render(&lizard)

	// ... in between!

	rl.EndDrawing()
}

main :: proc() {
	context.logger = log.create_console_logger(log.Level.Debug)

	rl.SetConfigFlags({rl.ConfigFlag.MSAA_4X_HINT})
	rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, "Procedural Animation")

	init()

	for !rl.WindowShouldClose() {
		free_all(context.temp_allocator)

		update()
		render()
	}

	rl.CloseWindow()
	free_all(context.allocator)
}
