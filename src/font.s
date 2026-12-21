; TODO: put these under the font scope and remove `FONT_` from each one
FONT_SM_CHAR_WIDTH    := 16
FONT_SM_CHAR_HEIGHT   := 25
FONT_LG_CHAR_WIDTH    := 40
FONT_LG_CHAR_HEIGHT   := 51
FONT_DIGIT_WIDTH      := 32
FONT_DIGIT_HEIGHT     := 50
FONT_DIGIT_KERNING    := FONT_DIGIT_WIDTH + 8
FONT_SM_W_WIDTH       := 32
FONT_SM_W_HEIGHT      := FONT_SM_CHAR_HEIGHT
FONT_COPYRIGHT_WIDTH  := 16
FONT_COPYRIGHT_HEIGHT := FONT_COPYRIGHT_WIDTH

FONT_LG_X_S := FONT_LG_CHAR_WIDTH * 0
FONT_LG_X_T := FONT_LG_CHAR_WIDTH * 1
FONT_LG_X_A := FONT_LG_CHAR_WIDTH * 2
FONT_LG_X_R := FONT_LG_CHAR_WIDTH * 3
FONT_LG_X_G := FONT_LG_CHAR_WIDTH * 4
FONT_LG_X_M := FONT_LG_CHAR_WIDTH * 5
FONT_LG_X_E := FONT_LG_CHAR_WIDTH * 6
FONT_LG_X_O := FONT_LG_CHAR_WIDTH * 7
FONT_LG_X_V := FONT_LG_CHAR_WIDTH * 8

; TODO: see if you can get this to work without resource system, just incbin everything
; macro font_loadSprData resource_name*, dest_spr_data*
; 	xor rcx, rcx
; 	lea rdx, [resource_name]
; 	lea r8, [bin_resource_type]
; 	call FindResourceA
; 	xor rcx, rcx
; 	mov rdx, rax
; 	call LoadResource
; 	mov rcx, rax
; 	call LockResource
; 	mov [dest_spr_data], rax
; end macro


section '.data' data readable writeable

font_char_rect               Rect 0, 0, FONT_DIGIT_WIDTH, FONT_DIGIT_HEIGHT
font_comma_rect              Rect 0, 0, 8, 15

font_digits_spr_data    file '../resources/font-digits.bin'
font_yr_digits_spr_data file '../resources/font-year-digits.bin'
font_large_spr_data     file '../resources/font-big.bin'
font_small_spr_data     file '../resources/font-small.bin'
font_small_w_spr_data   file '../resources/font-small-w.bin'
font_comma_spr_data     file '../resources/comma.bin'
font_copyright_spr_data file '../resources/copyright.bin'


section '.bss' data readable writeable

font_current_char_pos   Point
font_current_char_rect  Rect
