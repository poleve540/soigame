package quickgame

import rl "vendor:raylib"

import "core:fmt"
import "core:strings"
import "core:os"

path_join :: proc(elems: ..string, allocator := context.allocator) -> cstring
{
	path, _ := os.join_path(elems, allocator)
	defer delete(path)
	return strings.clone_to_cstring(path)
}
DEBUG_COLOR :: rl.Color{ 0, 121, 241, 55 }

main :: proc()
{
	rl.InitWindow(1280, 400, "quickgame")
	rl.SetTargetFPS(60)

	fmt.println("Starting quickgame...")

	app_dir, _ := os.get_executable_directory(context.allocator)

	soiwalk := rl.LoadTexture(path_join(app_dir, "soiwalk.png"))
	chainsaw := rl.LoadTexture(path_join(app_dir, "chainsaw.png"))
	enemy := rl.LoadTexture(path_join(app_dir, "weirdo_man.png"))

	chainsaws := make([dynamic]rl.Rectangle)
	enemies := make([dynamic]rl.Rectangle)

	score := 0

	tick := 0

	dead := false

	for !rl.WindowShouldClose()
	{
		if rl.IsKeyPressed(.SPACE) && len(chainsaws) <= 3
		{
			append(&chainsaws, rl.Rectangle{100, 110, cast(f32)chainsaw.width*0.1, cast(f32)chainsaw.height*0.1})
		}

		if tick % 30 == 0
		{
			append(&enemies, rl.Rectangle({1200, 200, 250, 400}))
		}

		for i := 0; i < len(chainsaws);
		{
			c := &chainsaws[i]
			c.x += 10

			if c.x-c.width >= 1280
			{
				unordered_remove(&chainsaws, i)
				continue
			}

			i += 1
		}

		for &e in enemies
		{
			e.x -= 10
		}

		for i := 0; i < len(enemies);
		{
			e := enemies[i]

			if e.x+e.width/2 <= 0
			{
				unordered_remove(&enemies, i)
				continue
			}

			// Get top left
			e.x -= e.width/2
			e.y -= e.height/2

			for c, j in chainsaws
			{
				c := c
				c.x -= c.width/2
				c.y -= c.height/2

				if rl.CheckCollisionRecs(e, c)
				{
					unordered_remove(&chainsaws, j)
					unordered_remove(&enemies, i)
					score += 1
					continue
				}
			}

			SOI_REC :: rl.Rectangle{100, 200, 150, 300}
			if rl.CheckCollisionRecs(e, SOI_REC)
			{
				dead = true
			}

			i += 1
		}

		rl.BeginDrawing()

		rl.ClearBackground(rl.WHITE)

		if !dead do draw_texture_centered(soiwalk, {(tick/15)%2==0 ? 100 : 0, 0, 100, 239}, {100, 200}, 1.5)
		// draw_rect_centered({100, 200, 150, 300}, DEBUG_COLOR)

		for c in chainsaws
		{
			if !dead do draw_texture_centered(chainsaw, {0, 0, cast(f32)chainsaw.width, cast(f32)chainsaw.height},
					      {c.x, c.y}, scale=0.1, rot=cast(f32)tick*10)
			// draw_rect_centered(c, DEBUG_COLOR)
			// rl.DrawCircleV({c.x, c.y}, 5, rl.GREEN)
		}

		for e in enemies
		{
			if !dead do draw_texture_centered(enemy, {0, 0, cast(f32)enemy.width, cast(f32)enemy.height}, {e.x, e.y}, scale=0.5)
			// draw_rect_centered(e, DEBUG_COLOR)
			// rl.DrawCircleV({e.x, e.y}, 5, rl.GREEN)
		}

		rl.DrawText(fmt.ctprintf("Score: %v", score), 10, 10, 24, rl.BLACK)

		if dead
		{
			rl.DrawText("Vhen vill you vear vigs?\nJayjay where do i buy a wig.", 1280/2 - 200, 400/2, 24, rl.RED)
		}

		rl.EndDrawing()

		tick += 1
	}
}

draw_rect_centered :: proc(rec: rl.Rectangle, color: rl.Color)
{
	rl.DrawRectanglePro(rec, {rec.width/2, rec.height/2}, 0, color)
}

draw_texture_centered :: proc(tex: rl.Texture2D, src: rl.Rectangle, pos: [2]f32, scale: f32 = 1, rot: f32 = 0)
{
		rl.DrawTexturePro(tex, src, {pos.x, pos.y, src.width*scale, src.height*scale},
				  {(src.width*scale)/2, (src.height*scale)/2}, rot, rl.WHITE)
}
