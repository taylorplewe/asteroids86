; 2026 Taylor Plewe
;
; Re-writing asteroids86 in fasmg for research.
;
; Build with:
;  fasmg src/main.s bin/asteroids86.exe -i "include 'fasm2.inc'"

format PE64 GUI
entry main

include 'enum.inc'
include 'struct.inc'
include 'globaldefs.inc'
include 'global.s'

include 'windows\defs.inc'
include 'windows\platform.s'

include 'data\flicker-alphas.inc'
include 'data\shake-offsets.inc'
include 'data\sintab.inc'
include 'data\shrink-vals.inc'
include 'data\title-points.inc'

include 'common.s'
include 'font.s'
include 'array.s'
include 'screen.s'

include 'fx\shard.s'
include 'fx\ship-shard.s'
include 'fx\fire.s'
include 'fx\star.s'
include 'bullet.s'
include 'ship.s'
include 'ufo.s'
include 'asteroid.s'

include 'game.s'
include 'title.s'


section '.data' data readable writeable

window_title db "asteroids86", 0
icon_path    db "art\asteroid_512.bmp", 0


section '.bss' data readable writeable

ticks     dq    ?
is_paused dd    ?


section '.text' code executable readable

main:
	push rbp
	mov rbp, rsp
	sub rsp, 200h
	and rsp, not 8h

	call screen.clearPixelBuffer
	call star.generateAll
	call font.initSprData
	call ufo.initSprData
	call game.setShipLivesPoints
	call title.init
	mov [mode], Mode.Title

	call windows.init

	mov [frame_counter], 0
	mov [is_running], 1

	.main_loop:
		call windows.update
		cmp [is_running], 0
		je .quit

		; set pressed & released keys
		; pressed = (down ^ prev) & down
		; released = (down ^ prev) & prev
		mov eax, [input.buttons_down]
		mov ebx, [keys_prev]
		xor ebx, eax
		mov ecx, ebx
		and ecx, [keys_prev]
		mov [input.buttons_released], ecx
		and ebx, [input.buttons_down]
		mov [input.buttons_pressed], ebx
		mov [keys_prev], eax

		bt [input.buttons_pressed], Keys._Pause
		jnc @f
			xor [is_paused], 1
		@@:

		mov [event_bus], 0

		lea rdi, [input]
		cmp [mode], Mode.Game
		je .doGameTick
			call title.tick
			jmp .ticksEnd
		.doGameTick:
			call game.tick
		.ticksEnd:

		call windows.process_event_bus

		call draw

		call windows.throttle

		inc [frame_counter]
		jmp .main_loop

	.quit:

	call windows.exit

	mov rsp, rbp
	pop rbp
	xor eax, eax
	ret

draw:
	call screen.clearPixelBuffer

	call star.drawAll

	cmp [mode], Mode.Game
	je .doGameDraw
		call title.draw
		jmp .drawsEnd
	.doGameDraw:
		call game.draw
	.drawsEnd:

	call windows.draw

	ret


end
