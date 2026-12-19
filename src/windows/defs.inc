if ~ defined windows_defs
windows_defs:


; constants

MSVC_SHADOW_SIZE := 20h

; Application-defined resource (raw data). (https://learn.microsoft.com/en-us/windows/win32/menurc/resource-types)
RT_RCDATA := 10

CS_HREDRAW := 02h
CS_VREDRAW := 01h
CS_OWNDC   := 20h

WS_BORDER	        = 00800000h
WS_CAPTION	        = 00c00000h
WS_CHILD	        = 40000000h
WS_CHILDWINDOW	    = 40000000h
WS_CLIPCHILDREN	    = 02000000h
WS_CLIPSIBLINGS	    = 04000000h
WS_DISABLED	        = 08000000h
WS_DLGFRAME	        = 00400000h
WS_GROUP	        = 00020000h
WS_HSCROLL	        = 00100000h
WS_ICONIC	        = 20000000h
WS_MAXIMIZE	        = 01000000h
WS_MAXIMIZEBOX	    = 00010000h
WS_MINIMIZE	        = 20000000h
WS_MINIMIZEBOX	    = 00020000h
WS_OVERLAPPED	    = 00000000h
WS_OVERLAPPEDWINDOW	= (WS_OVERLAPPED or WS_CAPTION or WS_SYSMENU or WS_THICKFRAME or WS_MINIMIZEBOX or WS_MAXIMIZEBOX)
WS_POPUP	        = 80000000h
WS_POPUPWINDOW	    = (WS_POPUP or WS_BORDER or WS_SYSMENU)
WS_SIZEBOX	        = 00040000h
WS_SYSMENU	        = 00080000h
WS_TABSTOP	        = 00010000h
WS_THICKFRAME	    = 00040000h
WS_TILED	        = 00000000h
WS_TILEDWINDOW	    = (WS_OVERLAPPED or WS_CAPTION or WS_SYSMENU or WS_THICKFRAME or WS_MINIMIZEBOX or WS_MAXIMIZEBOX)
WS_VISIBLE	        = 10000000h
WS_VSCROLL	        = 00200000h

WM_PAINT     := 000fh
WM_CLOSE     := 0010h
WM_QUIT      := 0012h
WM_SETCURSOR := 0020h
WM_KEYDOWN   := 0100h
WM_KEYUP     := 0101h

VK_ESCAPE := 1bh

CW_USEDEFAULT := 80000000h

PM_REMOVE := 1

SW_MAXIMIZE := 3

MONITOR_DEFAULTTOPRIMARY := 1

GWL_STYLE := -16

HWND_TOP := 0

SWP_FRAMECHANGED  := 0020h ; The frame changed: send WM_NCCALCSIZE
SWP_NOOWNERZORDER := 0200h ; Don't do owner Z ordering

DIB_RGB_COLORS := 0 ; color table in RGBs

SRCCOPY := 00cc0020h ; dest = source

BI_RGB := 0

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

; https://learn.microsoft.com/en-us/windows/win32/api/winuser/ns-winuser-wndclassa
struct WNDCLASS
    .style           dd ?
                     dd ?
    .lpfn_wnd_proc   dq ?
    .cb_cls_extra    dd ?
    .cb_wnd_extra    dd ?
    .h_instance      dq ?
    .h_icon          dq ?
    .h_cursor        dq ?
    .hbr_bg          dq ?
    .lpsz_menu_name  dq ?
    .lpsz_class_name dq ?
ends

; https://learn.microsoft.com/en-us/windows/win32/api/windef/ns-windef-point
struct POINT
    .x dd ?
    .y dd ?
ends

; https://learn.microsoft.com/en-us/windows/win32/api/windef/ns-windef-rect
struct RECT
    .left   dd ?
    .top    dd ?
    .right  dd ?
    .bottom dd ?
ends

; https://learn.microsoft.com/en-us/windows/win32/api/winuser/ns-winuser-msg
struct MSG
    .h_wnd     dq    ?
    .message   dd    ?
               dd    ?
    .w_param   dq    ?
    .l_param   dq    ?
    .time      dd    ?
    .pt        POINT <?>
    .l_private dd    ?
ends

; https://learn.microsoft.com/en-us/windows/win32/api/winuser/ns-winuser-monitorinfo
struct MONITORINFO
    .cb_size    dd   ?
    .rc_monitor RECT <?>
    .rc_work    RECT <?>
    .dw_flags   dd   ?
ends

; https://learn.microsoft.com/en-us/windows/win32/api/winuser/ns-winuser-paintstruct
struct PAINTSTRUCT
    .hdc          dq   ?
    .f_erase      dd   ?
    .rc_paint     RECT <?>
    .f_restore    dd   ?
    .f_inc_update dd   ?
    .rgb_reserved db   32  dup (?)
ends

; https://learn.microsoft.com/en-us/windows/win32/api/wingdi/ns-wingdi-bitmapinfoheader
struct BITMAPINFOHEADER
    .bi_size             dd ?
    .bi_width            dd ?
    .bi_height           dd ?
    .bi_planes           dw ?
    .bi_bit_count        dw ?
    .bi_compression      dd ?
    .bi_size_image       dd ?
    .bi_x_pels_per_meter dd ?
    .bi_y_pels_per_meter dd ?
    .bi_clr_used         dd ?
    .bi_clr_important    dd ?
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
    .bmi_header BITMAPINFOHEADER <?>
    .bmi_colors RGBQUAD          <?>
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
    .gamepad          XINPUT_GAMEPAD <?>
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


end if
