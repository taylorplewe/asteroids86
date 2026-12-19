if ~ defined bullet
bullet:
namespace bullet

include 'globaldefs.inc'

include 'common.s'
include 'global.s'
include 'array.s'
include 'screen.s'


struct Bullet
	.pos           Point  ? ; 16.16 fixed point x and y
	.velocity      Vector ? ; 16.16 fixed point x and y
	.ticks_to_live dd     ?
	.is_evil       dd     ?
ends

NUM_BULLETS          := 5
BULLET_SPEED         := 10
BULLET_TICKS_TO_LIVE := 60


section '.data' data readable writeable

bullets_arr Array { { bullets, 0 }, NUM_BULLETS, sizeof Bullet }


section '.bss' data readable writeable

bullets Bullet NUM_BULLETS dup (<>)


section '.text' code executable readable

; in:
	; r8d  - X 16.16 fixed point
	; r9d  - Y 16.16 fixed point
	; r10b - rotation in 256-based radians
	; r11  - is_evil
create:
	push rcx
	push rsi

	lea rsi, bullets_arr
	call array.push
	test rax, rax
	je _end

	mov rsi, rax
	mov [rsi].Bullet.ticks_to_live, BULLET_TICKS_TO_LIVE
	mov [rsi].Bullet.pos.x, r8d
	mov [rsi].Bullet.pos.y, r9d
	mov [rsi].Bullet.is_evil, r11d

	mov ecx, BULLET_SPEED
	call getVelocityFromRotAndSpeed
	mov qword [rsi].Bullet.velocity, rax

	_end:
	pop rsi
	pop rcx
	ret

updateAll:
	lea rsi, bullets_arr
	lea r8, bullet_update
	jmp array_forEach

; Callback routine
; in:
	; rdi - pointer to bullet
; out:
	; eax - 1 if bullet was deleted, 0 otherwise
update:
	push rsi

	mov eax, [rdi].Bullet.velocity.x
	add [rdi].Bullet.pos.x, eax
	mov eax, [rdi].Bullet.velocity.y
	sub [rdi].Bullet.pos.y, eax

	; wrap around screen
	lea rsi, [rdi].Bullet.pos
	call wrapPointAroundScreen

	dec [rdi].Bullet.ticks_to_live
	jne normalEnd

	; destroy bullet
	mov eax, ecx
	lea rsi, bullets_arr
	call array.removeAt
	mov eax, 1
	jmp _end

	normalEnd:
	xor eax, eax

	_end:
	pop rsi
	ret

drawAll:
	mov r14d, SCREEN_WIDTH
	mov r15d, SCREEN_HEIGHT

	lea rsi, bullets_arr
	lea r8, bullet_draw
	jmp array_forEach

; Callback routine
; in:
	; rdi - pointer to bullet
; out:
	; eax - 0
draw:
	push rbx
	push rcx
	push r8

	xor ebx, ebx ; clear upper bits
	xor ecx, ecx ; clear upper bits
	mov bx, word [rdi].Bullet.pos.x + 2
	mov cx, word [rdi].Bullet.pos.y + 2

	cmp [rdi].Bullet.is_evil, 0
	je @f
		mov r8d, [evil_color]
		jmp decideColorEnd
	@@:
		mov r8d, [fg_color]
	decideColorEnd:

	mov edx, 4

	call screen.drawCircle

	xor eax, eax ; bullet was not destroyed
	pop r8
	pop rcx
	pop rbx
	ret


end namespace
end if
