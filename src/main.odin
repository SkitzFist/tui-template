package main

import "core:time"

TARGET_FPS :: 120
DELAY :: time.Second / TARGET_FPS

//debug, renderer should not be global, but speeds up development
renderer : Renderer
main :: proc() {

	termios, ok := begin_terminal_mode()
	defer end_terminal_mode(&termios)

	set_new_size(&renderer, 0, 0)
	
	should_run := true

	prevTime := time.now()
	dt: time.Duration

	for should_run {
		currentTime := time.now()
		dt := time.diff(prevTime, currentTime)
		prevTime = currentTime
		
		T_WIDTH, T_HEIGHT := get_size()
		set_new_size(&renderer, T_WIDTH, T_HEIGHT)

		dt_seconds := f64(dt) / f64(time.Second)
		fps := int(1.0 / dt_seconds)

		
		handle_input()

		if is_pressed(Key.ESCAPE) {
			should_run = false
		}

		if is_pressed(Key.ARROW_UP) && is_pressed(Key.ARROW_DOWN) {
			log_info("Double Press")
		}
		
		
		draw_str(&renderer, 0, 0, fps)
		length :=  draw_str(&renderer, 0, 2, T_WIDTH)
		draw_str(&renderer, length + 1, 2, T_HEIGHT)


		draw_log(&renderer, 0, 4)
		
		render(&renderer)
		
		time.sleep(DELAY)
	}
	
}

