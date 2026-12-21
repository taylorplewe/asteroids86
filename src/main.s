include enum.inc
include globaldefs.inc
include global.s

include windows\defs.inc
include windows\platform.s

include data\flicker-alphas.inc
include data\shake-offsets.inc
include data\sintab.inc
include data\shrink-vals.inc
include data\title-points.inc

include common.s
include font.s
include array.s
include screen.s

include fx\shard.s
include fx\ship-shard.s
include fx\fire.s
include fx\star.s
include bullet.s
include ship.s
include ufo.s
include asteroid.s

include game.s
include title.s



.data

window_title byte "asteroids86", 0
icon_path    byte "art\asteroid_512.bmp", 0


.data?

ticks     dq    ?
is_paused dd    ?


.code

main proc
	push rbp
	mov rbp, rsp
	sub rsp, 200h
	and rsp, not 8h

	call screen_clearPixelBuffer
	call star_generateAll
	call font_initSprData
	call ufo_initSprData
	call game_setShipLivesPoints
	call title_init
	mov [mode], Mode_Title

	call windows_init

	mov [frame_counter], 0
	mov [is_running], 1

	main_loop:
		call windows_update
		cmp [is_running], 0
		je quit

		; set pressed & released keys
		; pressed = (down ^ prev) & down
		; released = (down ^ prev) & prev
		mov eax, [input].buttons_down
		mov ebx, [keys_prev]
		xor ebx, eax
		mov ecx, ebx
		and ecx, [keys_prev]
		mov [input].buttons_released, ecx
		and ebx, [input].buttons_down
		mov [input].buttons_pressed, ebx
		mov [keys_prev], eax

		bt [input].buttons_pressed, Keys_Pause
		jnc @f
			xor [is_paused], 1
		@@:

		mov [event_bus], 0

		lea rdi, input
		cmp [mode], Mode_Game
		je doGameTick
			call title_tick
			jmp ticksEnd
		doGameTick:
			call game_tick
		ticksEnd:

		call windows_process_event_bus

		call draw

		call windows_throttle

		inc [frame_counter]
		jmp main_loop

	quit:

	call windows_exit

	mov rsp, rbp
	pop rbp
	xor eax, eax
	ret
main endp

draw proc
	call screen_clearPixelBuffer

	call star_drawAll

	cmp [mode], Mode_Game
	je doGameDraw
		call title_draw
		jmp drawsEnd
	doGameDraw:
		call game_draw
	drawsEnd:

	call windows_draw

	ret
draw endp


end
