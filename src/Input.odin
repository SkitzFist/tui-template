package main

import "core:fmt"
import "core:time"

Key :: enum {
	UNKNOWN,
	ESCAPE,
	ARROW_UP,
	ARROW_DOWN,
	ARROW_RIGHT,
	ARROW_LEFT,
	ZERO,
	ONE,
	TWO,
	THREE,
	FOUR,
	FIVE,
	SIX,
	SEVEN,
	EIGHT,
	NINE,
}

PRESSED_AT : [Key]time.Time

is_pressed :: proc(key:Key) -> bool {
	return time.diff(PRESSED_AT[key], time.now()) < time.Millisecond * 50
}

handle_input :: proc() {
	
	raw_input, read_input := read_input()

	if read_input {	
		key := parse_input_to_key(raw_input)
		PRESSED_AT[key] = time.now()

		log_info("Pressed: %s, raw: %i", key, raw_input)
	}
}

parse_input_to_key :: proc (raw_input:[]u8) -> Key{
	input_length := len(raw_input)
	if input_length <= 0 {
		panic("[Input] parse_input_to_key")
	}
	key := Key.UNKNOWN
	switch input_length {
		case 1:
			key = parse_input_1(raw_input)
		case 3: 
			if raw_input[0] == 27 && raw_input[1] == 91{
				switch raw_input[2]{
					case 65: key = .ARROW_UP
					case 66: key = .ARROW_DOWN
					case 67: key = .ARROW_RIGHT
					case 68: key = .ARROW_LEFT
				}
			}
	}
	
	return key
}

@(private = "file")
parse_input_1 :: proc(raw_input:[]u8) -> Key {
	length :: 1

	switch raw_input[0]{
		case 48 ..= 57: return parse_number(raw_input)
		case 27: return .ESCAPE
	}

	return .UNKNOWN
}

@(private = "file")
parse_number :: proc(raw_input:[]u8) -> Key {
	switch raw_input[0]{
		case 48: return .ZERO
		case 49: return .ONE
		case 50: return .TWO
		case 51: return .THREE
		case 52: return .FOUR
		case 53: return .FIVE
		case 54: return .SIX
		case 55: return .SEVEN
		case 56: return .EIGHT
		case 57: return .NINE
	}

	return .UNKNOWN
}
