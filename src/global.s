if ~ defined global_h
global_h:

include globaldefs.inc


GAMEOVER_TIMER_AMT := 60 * 4


.data

zero64            db    64 dup (0)
fg_color          Pixel <0ffh, 0ffh, 0ffh, 000h>
gray_color        Pixel <050h, 050h, 050h, 000h>
dim_color         Pixel <030h, 030h, 030h, 000h>
evil_color        Pixel <080h, 0a0h, 0ffh, 000h>
; evil_color        Pixel <0ffh, 0a0h, 080h, 0ffh>
bin_resource_type db    "BIN", 0


.data?

frame_counter       qword ?
mode                Mode  ?
event_bus           Event ?
flash_color         Pixel <>
num_flashes_left    dd    ?
score               dd    ?
lives               dd    ?
gameover_timer      dd    ?
gameover_visibility dd    ?
is_in_gameover      dd    ?
input               Input <>
keys_prev           Keys  ?
is_running          dd    ?

end if
