if ~ defined globaldefs
globaldefs:
namespace globaldefs

include 'enum.inc'
include 'struct.inc'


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

struct FatPtr
	.pntr qword ?
	.len  dd    ?
ends

; SDL version:
; struct Pixel
; 	r db ?
; 	g db ?
; 	b db ?
; 	a db ?
; ends
; Windows version:
struct Pixel
	.b db ?
	.g db ?
	.r db ?
	.a db ?
ends

struct Point
	.x dd ?
	.y dd ?
ends
struct Point16
	.x dw ?
	.y dw ?
ends
Vector typedef Point ; ??
struct Dim
	.w dd ?
	.h dd ?
ends
struct Rect
	.pos Point <>
	.dim Dim   <>
ends

; rotations and line lengths for drawing things
struct BasePoint
	.vec dd ?
	.rad db ? ; 256-based radians; 256 = 360 degrees
ends

enum Keys
	emem Boost
	emem Teleport
	emem Left
	emem Right
	emem Fire
	emem Quit
	emem Pause
	emem Other ; for detecting if any key was pressed
ende

struct Input
	.buttons_down     Keys ?
	.buttons_pressed  Keys ?
	.buttons_released Keys ?
	.boost_val        dw   ?
ends

enum Event
	emem Fire
	emem ShipDestroy
ende

abseax macro
	push rbx
	mov ebx, eax
	sar ebx, 31 ; 00000000h or 0ffffffffh
	xor eax, ebx
	sub eax, ebx
	pop rbx
endm

saturatingSub32 macro reg:req, val:req
	sub reg, val
	cmovs reg, dword ptr [zero64]
endm

brk macro
	int 3
endm

rand macro reg:req
	local randCheck
	randCheck:
	rdrand reg
	jnc randCheck ; random value ready? (https://www.felixcloutier.com/x86/rdrand#description)
endm


end namespace
end if
