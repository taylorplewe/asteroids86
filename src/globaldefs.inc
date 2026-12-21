; SCREEN_WIDTH  := 1920
; SCREEN_HEIGHT := 1080

; SCREEN_WIDTH  := 1600
; SCREEN_HEIGHT := 900

; SCREEN_WIDTH  := 1440
; SCREEN_HEIGHT := 810

SCREEN_WIDTH  := 1280
SCREEN_HEIGHT := 720

DIM_ALPHA := 20h


enum Mode
	emem Title
	emem Game
ende

struct FatPtr, _pntr:?, _len:0
	.pntr dq _pntr
	.len  dd _len
ends

; SDL version:
; struct Pixel
; 	r db ?
; 	g db ?
; 	b db ?
; 	a db ?
; ends
; Windows version:
struct Pixel, _r:?, _g:?, _b:?, _a:?
	.b db _b
	.g db _g
	.r db _r
	.a db _a
ends

struct Point, _x:?, _y:?
	.x dd _x
	.y dd _y
ends
struct Point16
	.x dw ?
	.y dw ?
ends
struct Dim, _w:?, _h:?
	.w dd _w
	.h dd _h
ends
struct Rect, _x:?, _y:?, _w:?, _h:?
	.pos Point _x, _y
	.dim Dim   _w, _h
ends

; rotations and line lengths for drawing things
struct BasePoint, _vec:?, _rad:?
	.vec dd _vec
	.rad db _rad ; 256-based radians; 256 = 360 degrees
ends

enum Keys
	emem Boost
	emem Teleport
	emem Left
	emem Right
	emem Fire
	emem Quit
	emem _Pause ; fasm does not like `Pause` and I have no idea why
	emem Other ; for detecting if any key was pressed
ende

struct Input
	.buttons_down     dd ?
	.buttons_pressed  dd ?
	.buttons_released dd ?
	.boost_val        dw ?
ends

enum Event
	emem Fire
	emem ShipDestroy
ende

macro abseax
	push rbx
	mov ebx, eax
	sar ebx, 31 ; 00000000h or 0ffffffffh
	xor eax, ebx
	sub eax, ebx
	pop rbx
end macro

macro saturatingSub32 reg*, val*
	sub reg, val
	cmovs reg, dword [zero64]
end macro

macro brk
	int 3
end macro

macro rand reg*
	local randCheck
	randCheck:
	rdrand reg
	jnc randCheck ; random value ready? (https://www.felixcloutier.com/x86/rdrand#description)
end macro
