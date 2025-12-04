package main

import "core:fmt"


FORMAT_BUFFER : [256]u8
LOG_BUFFER : [1024 * 1024]u8
index : int

MAX_ROWS :: 70
rows:[MAX_ROWS]string
row:int

draw_log :: proc(r:^Renderer, x, y:int) {
	for i in 0..<row {
		draw_str(r, x, y + i, rows[i])
	}
}

log_info :: proc(str:string, args:..any) {

	if row >= MAX_ROWS {
			row = 0
			index = 0
	}
	
	start_index := index
	formated :string
	if len(args) > 0{	
		formated = fmt.bprintf(FORMAT_BUFFER[:], str, ..args)
	} else {
		formated = str
	}

	if len(formated) + 1 > len(LOG_BUFFER) {
		panic("Should fix log buffer resize")
	}
	
	for r in formated {
		LOG_BUFFER[index] = u8(r)
		index += 1
	}
	
	length := index - start_index
	rows[row] = string(LOG_BUFFER[start_index:start_index + length])
	
	row += 1
}
