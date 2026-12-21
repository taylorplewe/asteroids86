; constants

MSVC_SHADOW_SIZE := 20h

GWL_STYLE = -16

SWP_FRAMECHANGED  = 0020h ; The frame changed: send WM_NCCALCSIZE
SWP_NOOWNERZORDER = 0200h ; Don't do owner Z ordering

MONITOR_DEFAULTTOPRIMARY := 1

DIB_RGB_COLORS := 0 ; color table in RGBs

XINPUT_GAMEPAD_DPAD_UP          := 0001h
XINPUT_GAMEPAD_DPAD_DOWN        := 0002h
XINPUT_GAMEPAD_DPAD_LEFT        := 0004h
XINPUT_GAMEPAD_DPAD_RIGHT       := 0008h
XINPUT_GAMEPAD_START            := 0010h
XINPUT_GAMEPAD_BACK             := 0020h
XINPUT_GAMEPAD_LEFT_THUMB       := 0040h
XINPUT_GAMEPAD_RIGHT_THUMB      := 0080h
XINPUT_GAMEPAD_LEFT_SHOULDER    := 0100h
XINPUT_GAMEPAD_RIGHT_SHOULDER   := 0200h
XINPUT_GAMEPAD_A                := 1000h
XINPUT_GAMEPAD_B                := 2000h
XINPUT_GAMEPAD_X                := 4000h
XINPUT_GAMEPAD_Y                := 8000h

XUSER_MAX_COUNT := 4

; structs

; https://learn.microsoft.com/en-us/windows/win32/api/winuser/ns-winuser-monitorinfo
struct MONITORINFO
    .cb_size    dd   ?
    .rc_monitor windows.RECT
    .rc_work    windows.RECT
    .dw_flags   dd   ?
ends

; https://learn.microsoft.com/en-us/windows/win32/api/wingdi/ns-wingdi-rgbquad
struct RGBQUAD
    .rgb_blue     db ?
    .rgb_green    db ?
    .rgb_red      db ?
    .rgb_reserved db ?
ends

; https://learn.microsoft.com/en-us/windows/win32/api/wingdi/ns-wingdi-bitmapinfo
struct BITMAPINFO
    .bmi_header windows.BITMAPINFOHEADER
    .bmi_colors RGBQUAD
ends

struct XINPUT_GAMEPAD
    .w_buttons       dw ?
    .b_left_trigger  db ?
    .b_right_trigger db ?
    .s_thumb_lx      dw ?
    .s_thumb_ly      dw ?
    .s_thumb_rx      dw ?
    .s_thumb_ry      dw ?
ends

struct XINPUT_STATE
    .dw_packet_number dd             ?
    .gamepad          XINPUT_GAMEPAD
ends

struct XINPUT_VIBRATION
    .w_left_motor_speed  dw ?
    .w_right_motor_speed dw ?
ends

macro callms funcname*
    push rbp
    mov rbp, rsp
    sub rsp, MSVC_SHADOW_SIZE
    call funcname
    add rsp, MSVC_SHADOW_SIZE
    pop rbp
end macro
