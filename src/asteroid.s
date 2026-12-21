struct Asteroid
	.pos       Point    ; 16.16 fixed point
	.velocity  Point    ; 16.16 fixed point
	.mass      dd     ? ; 0 when dead ; 'size' is a reserved word
	.shape_ptr dq     ?
	.dir       db     ? ; which way this asteroid is flying, in 256-based radians
	.rot       db     ?
	.rot_speed db     ?
ends

MAX_NUM_ASTEROIDS := 64


section '.data' data readable writeable

asteroids_arr           Array    asteroids, MAX_NUM_ASTEROIDS, sizeof Asteroid

asteroid_shapes:
    ._0 FatPtr asteroid_shape1, asteroid_shape1_len
    ._1 FatPtr asteroid_shape2, asteroid_shape2_len
    ._2 FatPtr asteroid_shape3, asteroid_shape3_len
asteroid_shapes_end:

asteroid_shape1:
    ._0  BasePoint 48, 08h
    ._1  BasePoint 48, 1eh
    ._2  BasePoint 35, 28h
    ._3  BasePoint 42, 42h
    ._4  BasePoint 48, 58h
    ._5  BasePoint 30, 72h
    ._6  BasePoint 40, 87h
    ._7  BasePoint 46, 9eh
    ._8  BasePoint 32, 0bch
    ._9  BasePoint 43, 0c5h
    ._10 BasePoint 46, 0deh
    ._11 BasePoint 37, 0eeh
asteroid_shape1_len = ($ - asteroid_shape1) / sizeof BasePoint

asteroid_shape2:
    ._0  BasePoint 30, 00h
    ._1  BasePoint 40, 1eh
    ._2  BasePoint 48, 37h
    ._3  BasePoint 44, 53h
    ._4  BasePoint 32, 68h
    ._5  BasePoint 48, 78h
    ._6  BasePoint 49, 8dh
    ._7  BasePoint 46, 0a6h
    ._8  BasePoint 32, 0bbh
    ._9  BasePoint 43, 0c5h
    ._10 BasePoint 49, 0e0h
    ._11 BasePoint 46, 0f4h
asteroid_shape2_len = ($ - asteroid_shape2) / sizeof BasePoint

asteroid_shape3:
    ._0  BasePoint 48, 10h
    ._1  BasePoint 39, 20h
    ._2  BasePoint 54, 33h
    ._3  BasePoint 35, 41h
    ._4  BasePoint 46, 60h
    ._5  BasePoint 32, 73h
    ._6  BasePoint 45, 88h
    ._7  BasePoint 46, 0a8h
    ._8  BasePoint 28, 0c6h
    ._9  BasePoint 43, 0c6h
    ._10 BasePoint 51, 0e0h
    ._11 BasePoint 35, 0e8h
asteroid_shape3_len = ($ - asteroid_shape3) / sizeof BasePoint

ASTEROID_MASS1 = 32
ASTEROID_MASS2 = 50
ASTEROID_MASS3 = 70
ASTEROID_MASS4 = 75 ; for checking collision in a bigger area
asteroid_masses       dd 0, ASTEROID_MASS1,                ASTEROID_MASS2,                ASTEROID_MASS3
asteroid_r_squareds   dd 0, ASTEROID_MASS1*ASTEROID_MASS1, ASTEROID_MASS2*ASTEROID_MASS2, ASTEROID_MASS3*ASTEROID_MASS3, ASTEROID_MASS4*ASTEROID_MASS4
asteroid_mass_factors dd 0, 00008000h,                     00010000h,                     00018000h
asteroid_speed_shifts db 0, 2,                             1,                             0
asteroid_score_adds   dd 0, 100,                           50,                            20


section '.bss' data readable writeable

asteroids               db MAX_NUM_ASTEROIDS * sizeof Asteroid dup (?)
asteroid_current_points db 2 * sizeof Point                    dup (?) ; for drawing


section '.text' code executable readable
asteroid:
namespace asteroid

; in:
	; rsi  - pointer to asteroid
	; r10b - asteroid's dir
setVelocity:
	push rcx

	mov ecx, 1
	call getVelocityFromRotAndSpeed
	mov qword [rsi + Asteroid.velocity], rax

	; smaller asteroids double their velocity a few times
	mov ecx, [rsi + Asteroid.mass]
	lea rax, [asteroid_speed_shifts]
	add rax, rcx
	mov cl, byte [rax]
	shl [rsi + Asteroid.velocity.x], cl
	shl [rsi + Asteroid.velocity.y], cl

	pop rcx
	ret

; in:
	; rbx  - pos
	; ecx  - mass
	; rdi  - shape_ptr
	; r10b - dir (will be used for its velocity as well)
	; r9b  - rot_speed
create:
	push rsi

	lea rsi, [asteroids_arr]
	call array.append
	test rax, rax
	je .end

	mov rsi, rax

	mov qword [rsi + Asteroid.pos], rbx
	mov [rsi + Asteroid.mass], ecx
	mov [rsi + Asteroid.shape_ptr], rdi
	mov [rsi + Asteroid.dir], r10b
	mov [rsi + Asteroid.rot_speed], r9b

	call setVelocity

	.end:
	pop rsi
	ret

; in:
	; ecx - mass
	; rdi - shape ptr
createRand:
	push rbx
	push r9
	push r10

	call getRandomOnscreenFixedPointPos
	mov rbx, rax

	; rot_speed
	rand r9d
	mov r10b, r9b
	shr r9d, 8 ; ensure rot_speed is unrelated to rot
	and r9d, 1

	call create

	pop r10
	pop r9
	pop rbx
	ret

; in:
	; rdi - pointer to asteroid
addToScore:
	push rsi

	; add to score
	mov eax, [rdi + Asteroid.mass]
	shl eax, 2
	lea rsi, [asteroid_score_adds]
	mov eax, dword [rsi + rax]
	add [score], eax

	pop rsi
	ret

; If this asteroid has a mass greater than 1, destroy this asteroid and spawn 2 smaller ones in its place.
; Otherwise, just destroy it.
; in:
	; rdi - pointer to asteroid just hit
onHit:
	push rbx
	push rcx
	push rsi
	push rdi
	push r9
	push r10

	; create burst of dust
	mov rbx, qword [rdi + Asteroid.pos]
	mov rcx, qword [rdi + Asteroid.velocity]
	call shard.createBurst

	cmp [rdi + Asteroid.mass], 1
	je .destroy

	xor r10, r10

	dec [rdi + Asteroid.mass]
	add [rdi + Asteroid.rot_speed], 1
	; replace this asteroid with a smaller one...
	add [rdi + Asteroid.shape_ptr], sizeof FatPtr
	lea rax, [asteroid_shapes_end]
	cmp [rdi + Asteroid.shape_ptr], rax
	jb @f
	lea rax, [asteroid_shapes]
	mov [rdi + Asteroid.shape_ptr], rax
	@@:

	; (set velocity of that one)
	sub [rdi + Asteroid.dir], 20
	mov r10b, [rdi + Asteroid.dir]
	mov rsi, rdi
	call setVelocity

	; ...and then add another one
	mov rbx, qword [rdi + Asteroid.pos]
	mov ecx, [rdi + Asteroid.mass]
	add r10b, 40
	mov r9b, [rdi + Asteroid.rot_speed]
	mov rdi, [rdi + Asteroid.shape_ptr]
	; replace this asteroid with a smaller one...
	add rdi, sizeof FatPtr
	lea rax, [asteroid_shapes_end]
	cmp rdi, rax
	jb @f
	lea rax, [asteroid_shapes]
	mov rdi, rax
	@@:
	call create

	jmp .end

	.destroy:
	lea rsi, [asteroids_arr]
	call array.removeEl

	.end:
	pop r10
	pop r9
	pop rdi
	pop rsi
	pop rcx
	pop rbx
	ret

; in:
	; rdi - pointer to current asteroid
; out:
	; eax - 1 if hit, 0 else
checkBullets:
	push rbx
	push rcx
	push rsi
	push r8
	push r9

	mov eax, [bullets_arr.data.len]
	test eax, eax
	je .noHit
	xor ecx, ecx
	lea rsi, [bullets]
	.mainLoop:
		; check if bullet is inside this asteroid's circular hitbox, dictacted by it's 'mass'
		; hit if (dx^2 + dy^2) <= r^2
		xor eax, eax ; clear upper bits
		mov ax, word [rsi + Bullet.pos.x + 2]
		sub ax, word [rdi + Asteroid.pos.x + 2]
		cwde
		imul eax, eax
		mov r8d, eax
		mov ax, word [rsi + Bullet.pos.y + 2]
		sub ax, word [rdi + Asteroid.pos.y + 2]
		cwde
		imul eax, eax
		mov r9d, eax

		add r8d, r9d
		lea r9, [asteroid_r_squareds]
		mov ebx, [rdi + Asteroid.mass]
		shl ebx, 2 ; dwords
		cmp r8d, [r9 + rbx]
		jg .next

		; hit!
		push rsi
		lea rsi, [bullets_arr]
		mov eax, ecx
		call array.removeAt
		pop rsi
		cmp [rsi + Bullet.is_evil], 0
		jne @f
			call addToScore
		@@:
		call onHit
		mov eax, 1
		jmp .end

		.next:
		add rsi, sizeof Bullet
		inc ecx
		cmp ecx, [bullets_arr.data.len]
		jb .mainLoop

	.noHit:
	xor eax, eax
	.end:
	pop r9
	pop r8
	pop rsi
	pop rcx
	pop rbx
	ret

; in:
	; rdi - pointer to current asteroid
; out:
	; eax - 1 if hit, 0 else
checkUfos:
	push rbx
	push rcx
	push rsi
	push r8
	push r9

	mov eax, [ufos_arr.data.len]
	test eax, eax
	je .noHit
	xor ecx, ecx
	lea rsi, [ufos]
	.mainLoop:
		; check if bullet is inside this asteroid's circular hitbox, dictacted by it's 'mass'
		; hit if (dx^2 + dy^2) <= r^2
		xor eax, eax ; clear upper bits
		mov ax, word [rsi + Ufo.pos.x + 2]
		sub ax, word [rdi + Asteroid.pos.x + 2]
		cwde
		imul eax, eax
		mov r8d, eax
		mov ax, word [rsi + Ufo.pos.y + 2]
		sub ax, word [rdi + Asteroid.pos.y + 2]
		cwde
		imul eax, eax
		mov r9d, eax

		add r8d, r9d
		lea r9, [asteroid_r_squareds]
		mov ebx, [rdi + Asteroid.mass]
		shl ebx, 2 ; dwords
		cmp r8d, [r9 + rbx]
		jg .next

		; hit!
		push rdi
		mov rdi, rsi
		call ufo.destroy
		pop rdi
		call onHit
		mov eax, 1
		jmp .end

		.next:
		add rsi, sizeof Ufo
		inc ecx
		cmp ecx, [ufos_arr.data.len]
		jb .mainLoop

	.noHit:
	xor eax, eax
	.end:
	pop r9
	pop r8
	pop rsi
	pop rcx
	pop rbx
	ret

; in:
	; rdi - pointer to Asteroid
	; rbx - Asteroid's mass (this is a param so you could check for bigger radii if you wanted)
; out:
	; eax - 0 if no collision, -1 otherwise
checkShip:
	push rbx
	push r8
	push r9

	; hit if (dx^2 + dy^2) <= r^2
	xor eax, eax ; clear upper bits
	mov ax, word [ship.ship.x + 2]
	sub ax, word [rdi + Asteroid.pos.x + 2]
	cwde
	imul eax, eax
	mov r8d, eax
	mov ax, word [ship.ship.y + 2]
	sub ax, word [rdi + Asteroid.pos.y + 2]
	cwde
	imul eax, eax
	mov r9d, eax

	add r8d, r9d
	lea r9, [asteroid_r_squareds]
	shl ebx, 2 ; dwords
	xor eax, eax
	cmp r8d, [r9 + rbx]
	setg al
	dec eax ; -1 if hit, 0 else

	pop r9
	pop r8
	pop rbx
	ret

; Check for collision with ship, destroy it if so
checkAndDestroyShip:
	cmp [ship.ship.respawn_counter], 0
	jne .noHit
	cmp [is_in_gameover], 0
	jne .noHit
	cmp [num_flashes_left], 0
	jne .noHit
	cmp [ship.ship_num_flashes_left], 0
	jne .noHit
	jmp .check
	.noHit:
		xor eax, eax
		ret
	.check:

	push rbx
	mov ebx, [rdi + Asteroid.mass]
	call checkShip
	pop rbx
	test eax, eax
	je .end

	; hit!
	call ship.destroy
	call addToScore
	call onHit
	mov eax, 1

	.end:
	ret

updateAll:
	lea rsi, [asteroids_arr]
	lea r8, [update]
	jmp array.forEach

; Callback routine
; in:
	; rdi - pointer to asteroid
; out:
	; eax - 1 if asteroid was deleted, 0 otherwise
update:
	push rsi

	; rotate asteroid
	mov al, [rdi + Asteroid.rot_speed]
	add [rdi + Asteroid.rot], al

	; move asteroid
	mov eax, [rdi + Asteroid.velocity.x]
	add [rdi + Asteroid.pos.x], eax
	mov eax, [rdi + Asteroid.velocity.y]
	add [rdi + Asteroid.pos.y], eax

	; wrap position
	lea rsi, [rdi + Asteroid.pos]
	call wrapPointAroundScreen

	call checkBullets ; returns 1 if hit, 0 else
	test eax, eax
	jne .end
	call checkUfos    ; returns 1 if hit, 0 else
	test eax, eax
	jne .end
	call checkAndDestroyShip    ; returns 1 if hit, 0 else

	.end:
	pop rsi
	ret

drawAll:
	lea rsi, [asteroids_arr]
	lea r8, [draw]
	jmp array.forEach

; in:
	; rdi - pointer to current asteroid
; out:
	; eax - 0 (asteroid not destroyed)
draw:
	push rcx
	push rsi
	push r8
	push r12

	; for shrinking the asteroids based on their mass
	lea r12, [asteroid_mass_factors]
	mov eax, [rdi + Asteroid.mass]
	shl eax, 2 ; dwords
	mov r12d, [r12 + rax]
	; draw all the points of this asteroid's shape
	mov rax, [rdi + Asteroid.shape_ptr]
	mov ecx, [rax + FatPtr.len]
	mov r8, [rax + FatPtr.pntr]
	mov rsi, r8
	.loop:
		lea r10, [rdi + Asteroid.pos]
		mov r11b, [rdi + Asteroid.rot]
		lea r9, [asteroid_current_points]
		push rcx
		call applyBasePointToPoint
		pop rcx

		add r8, sizeof BasePoint
		cmp rcx, 1
		cmove r8, rsi ; on the last one, wrap back to first point to finish the shape

		lea r9, [asteroid_current_points + sizeof Point]
		push rcx
		call applyBasePointToPoint
		pop rcx

		push rdi
		push rcx
		push r8
		mov r8d, [flash_color]
		screen.mDrawLine asteroid_current_points, asteroid_current_points + sizeof Point
		pop r8
		pop rcx
		pop rdi

		.next:
		loop .loop

	pop r12
	pop r8
	pop rsi
	pop rcx
	xor eax, eax
	ret


end namespace
