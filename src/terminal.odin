package main

import "core:fmt"
import "core:sys/linux"
import "core:sys/posix"

INPUT_CAP :: 128
input_buf : [INPUT_CAP]u8
bytes_read : int

begin_terminal_mode :: proc () -> (posix.termios, bool) {
	termios, ok := enable_raw_mode()

	if !ok {
		return termios, false
	}

	enable_alternate_screen()
	hide_cursor()

	return termios, true
} 

end_terminal_mode :: proc (termios: ^posix.termios) {
	show_cursor()
	disable_alternate_screen()
	disable_raw_mode(termios)
}

enable_raw_mode :: proc() -> (old_termios: posix.termios, ok: bool) {
    fd: posix.FD = 0
    if posix.tcgetattr(fd, &old_termios) == .FAIL do return old_termios, false
    t := old_termios

    // Local flags
    t.c_lflag &~= bit_set[posix.CLocal_Flag_Bits;posix.tcflag_t]{
        posix.CLocal_Flag_Bits.ICANON, // canonical (line) mode
        posix.CLocal_Flag_Bits.ECHO,   // echo
        posix.CLocal_Flag_Bits.ISIG,   // INTR/Quit/Susp signals (Ctrl-C/Z)
        posix.CLocal_Flag_Bits.IEXTEN, // implementation-defined extensions
    }

    // Input flags: no translations / flow control
    t.c_iflag &~= bit_set[posix.CInput_Flag_Bits;posix.tcflag_t]{
        posix.CInput_Flag_Bits.IXON,   // Ctrl-S/Ctrl-Q
        posix.CInput_Flag_Bits.ICRNL,  // \r -> \n
        posix.CInput_Flag_Bits.BRKINT,
        posix.CInput_Flag_Bits.INPCK,
        posix.CInput_Flag_Bits.ISTRIP,
    }

    // Output flags: no post-processing
    t.c_oflag &~= bit_set[posix.COutput_Flag_Bits;posix.tcflag_t]{ posix.COutput_Flag_Bits.OPOST }

    // Control chars: let reads return quickly so we can assemble ESC sequences
    t.c_cc[posix.Control_Char.VMIN]  = 0
    t.c_cc[posix.Control_Char.VTIME] = 1 // 100ms timeout to disambiguate lone ESC vs sequence

    if posix.tcsetattr(fd, .TCSANOW, &t) == .FAIL do return old_termios, false

    // optional: nonblocking
    flags := posix.fcntl(fd, .GETFL, 0)
    if flags != -1 do _ = posix.fcntl(fd, .SETFL, flags | posix.O_NONBLOCK)

    return old_termios, true
}

// Restore terminal settings
disable_raw_mode :: proc(old_termios: ^posix.termios) {
	posix.tcsetattr(0, .TCSANOW, old_termios)
}

enable_alternate_screen :: proc() {
	fmt.print("\x1b[?1049h")
}

disable_alternate_screen :: proc() {
	//fmt.print("\x1b[0m") // Reset all text formatting
	//fmt.print("\x1b[2J") // clear screen
	//fmt.print("\x1b[H") // move cursor to home
	fmt.print("\x1b[?1049l")
}

hide_cursor :: proc() {
	fmt.print("\033[?25l")
}

show_cursor :: proc() {
	fmt.println("\033[?25h")
}

// Read a single keypress non-blockingly
read_input :: proc() -> ([]u8, bool) {
	tmp: [64]u8
	bytes_read = 0
	for {
		n := posix.read(0, &tmp[0], len(tmp))
		if n <= 0 { break }
		copy(input_buf[bytes_read:bytes_read + n], tmp[:n])
		if bytes_read == len(input_buf) {
			panic("[Terminal] read_input: wants to read more then INPUT_CAP")
		}
		bytes_read += n
	}

    return input_buf[:bytes_read], bytes_read > 0
}

WinSize :: struct {
	rows, cols, xPixel, yPixel: u16,
}

get_size :: proc() -> (width: int, height: int) {
	TIOCGWINSZ: u32 : 0x5413 //Request number from ioctl.h
	ws := WinSize{}

	result := linux.ioctl(linux.Fd(0), TIOCGWINSZ, uintptr(&ws))

	return int(ws.cols), int(ws.rows)
}
