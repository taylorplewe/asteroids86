windows:
namespace windows

; include 'win64a.inc'


section '.data' data readable writeable

class_name                 db "asteroids86", 0
window_name                db "Asteroids86", 0
debug_text                 db "Hello this is from asm", 0
xinput_name_1_4_dll        db "xinput1_4.dll", 0
xinput_name_9_1_0_dll      db "xinput9_1_0.dll", 0
xinput_name_1_3_dll        db "xinput1_3.dll", 0
xinput_name_get_state_proc db "XInputGetState", 0
xinput_name_set_state_proc db "XInputSetState", 0


section '.bss' data readable writeable

ticks_start  dq          ?
ticks_end    dq          ?
clock_freq   dq          ?
window_class WNDCLASS    <>
h_instance   dq          ?
hwnd         dq          ?
msg          MSG         <>
monitor_info MONITORINFO <>
paint        PAINTSTRUCT <>
window_rect  RECT        <>
align 16
bitmap_info  BITMAPINFO  <>

is_controller_connected    dd           ?
is_xinput_loaded           dd           ?
xinput_get_state_fn        dq           ?
xinput_set_state_fn        dq           ? ; for vibrating the controller
gamepad_ind                dd           ?
stop_rumble_counter        dd           ?
align 16
xinput_state               XINPUT_STATE     <>
xinput_vibration           XINPUT_VIBRATION <>

macro vibrate_controller motor_val_l*, motor_val_r*, num_frames*
    mov [stop_rumble_counter], num_frames
    mov [xinput_vibration.w_left_motor_speed], motor_val_l
    mov [xinput_vibration.w_right_motor_speed], motor_val_r
    mov ecx, [gamepad_ind]
    lea rdx, [xinput_vibration]
    call [xinput_set_state_fn]
end macro


section '.text' code executable readable

; LRESULT CALLBACK main_window_callback(
;     HWND   h_wnd,
;     UINT   msg,
;     WPARAM w_param,
;     LPARAM l_param
; )
wnd_proc:
    push rbp
    mov rbp, rsp
    sub rsp, 100h
    and rsp, not 8

    cmp edx, WM_CLOSE
    je close
    cmp edx, WM_QUIT
    je close
    cmp edx, WM_KEYDOWN
    je keydown
    cmp edx, WM_KEYUP
    je keyup
    cmp edx, WM_PAINT
    je wm_paint
    cmp edx, WM_SETCURSOR
    je wm_setcursor

    call [DefWindowProcA]
    jmp _end

    keydown:
    cmp [is_controller_connected], 0
    jne keys_end
    cmp r8, 'W'
    jne @f
        bts [input.buttons_down], Keys.Boost
        mov [input.boost_val], 7fffh
        jmp keys_end
    @@:
    cmp r8, 'D'
    jne @f
        bts [input.buttons_down], Keys.Right
        jmp keys_end
    @@:
    cmp r8, 'A'
    jne @f
        bts [input.buttons_down], Keys.Left
        jmp keys_end
    @@:
    cmp r8, 'S'
    jne @f
        bts [input.buttons_down], Keys.Teleport
        jmp keys_end
    @@:
    cmp r8, 'L'
    jne @f
        bts [input.buttons_down], Keys.Fire
        jmp keys_end
    @@:
    cmp r8, VK_ESCAPE
    jne @f
        bts [input.buttons_down], Keys.Pause
        jmp keys_end
    @@:
    jmp keys_end

    keyup:
    cmp r8, 'Q'
    je close
    cmp [is_controller_connected], 0
    jne keys_end
    cmp r8, 'W'
    jne @f
        btc [input.buttons_down], Keys.Boost
        jmp keys_end
    @@:
    cmp r8, 'D'
    jne @f
        btc [input.buttons_down], Keys.Right
        jmp keys_end
    @@:
    cmp r8, 'A'
    jne @f
        btc [input.buttons_down], Keys.Left
        jmp keys_end
    @@:
    cmp r8, 'S'
    jne @f
        btc [input.buttons_down], Keys.Teleport
        jmp keys_end
    @@:
    cmp r8, 'L'
    jne @f
        btc [input.buttons_down], Keys.Fire
        jmp keys_end
    @@:
    cmp r8, VK_ESCAPE
    jne @f
        btc [input.buttons_down], Keys.Pause
        jmp keys_end
    @@:

    keys_end:
    xor rax, rax
    jmp _end

    close:
    mov [is_running], 0
    xor rax, rax
    jmp _end

    wm_setcursor:
    xor ecx, ecx
    call [SetCursor]
    jmp _end

    wm_paint:
    mov rcx, [hwnd]
    lea rdx, [window_rect]
    call [GetClientRect]

    mov rcx, [hwnd]
    lea rdx, [paint]
    call [BeginPaint]

    mov rcx, rax
    call windows.stretch_di_bits

    mov rcx, [hwnd]
    lea rdx, [paint]
    call [EndPaint]

    xor rax, rax
    ; jmp _end

    _end:
    mov rsp, rbp
    pop rbp
    ret

; creates the window
init:
    push rbp
    mov rbp, rsp
    sub rsp, 200h ; random number that should be plenty

    lea rcx, [clock_freq]
    call [QueryPerformanceFrequency]

    ; set timer granularity
    mov rcx, 1
    call [timeBeginPeriod]

    ; load xinput
    mov [is_controller_connected], 0
    mov [is_xinput_loaded], 0
    ; try xinput1_4.dll
    lea rcx, [xinput_name_1_4_dll]
    call [LoadLibraryA]
    test rax, rax
    jne xinput_get_fns
    ; try xinput9_1_0.dll
    lea rcx, [xinput_name_9_1_0_dll]
    call [LoadLibraryA]
    test rax, rax
    jne xinput_get_fns
    ; try xinput1_3.dll
    lea rcx, [xinput_name_1_3_dll]
    call [LoadLibraryA]
    test rax, rax
    je xinput_load_end ; well we tried (could log error here)
    xinput_get_fns:
    inc [is_xinput_loaded]
    mov rcx, rax ; HMODULE of loaded xinput DLL
    mov [rsp + MSVC_SHADOW_SIZE], rcx
    lea rdx, [xinput_name_get_state_proc]
    call [GetProcAddress]
    mov [xinput_get_state_fn], rax
    mov rcx, [rsp + MSVC_SHADOW_SIZE]
    lea rdx, [xinput_name_set_state_proc]
    call [GetProcAddress]
    mov [xinput_set_state_fn], rax
    xinput_load_end:

    mov [bitmap_info.bmi_header.bi_size], sizeof BITMAPINFOHEADER
    mov [bitmap_info.bmi_header.bi_width], SCREEN_WIDTH
    mov [bitmap_info.bmi_header.bi_height], -SCREEN_HEIGHT ; TODO: flip this and see if it un-breaks stuff
    mov [bitmap_info.bmi_header.bi_planes], 1
    mov [bitmap_info.bmi_header.bi_bit_count], 32
    mov [bitmap_info.bmi_header.bi_compression], BI_RGB
    mov [bitmap_info.bmi_header.bi_size_image], 0
    mov [bitmap_info.bmi_header.bi_x_pels_per_meter], 0
    mov [bitmap_info.bmi_header.bi_y_pels_per_meter], 0
    mov [bitmap_info.bmi_header.bi_clr_used], 0
    mov [bitmap_info.bmi_header.bi_clr_important], 0

    xor rcx, rcx
    call [GetModuleHandleA]
    mov [h_instance], rax

    mov [window_class.style], CS_OWNDC or CS_HREDRAW or CS_VREDRAW
    mov dword [window_class.WNDCLASS.style + 4], 0
    lea rax, [wnd_proc]
    mov [window_class.lpfn_wnd_proc], rax
    lea rax, [class_name]
    mov [window_class.lpsz_class_name], rax
    mov [window_class.h_instance], rcx
    mov [window_class.cb_cls_extra], 0
    mov [window_class.cb_wnd_extra], 0
    mov [window_class.h_icon], 0
    mov [window_class.h_cursor], 0
    mov [window_class.hbr_bg], 0
    mov [window_class.lpsz_menu_name], 0

    lea rcx, [window_class]
    call [RegisterClassA]
    test eax, eax
    je _end

    xor ecx, ecx
    lea rdx, [class_name]
    lea r8, [window_name]
    ; mov r9d, WS_OVERLAPPEDWINDOW
    xor r9, r9
    mov qword [rsp + MSVC_SHADOW_SIZE + 38h], 0
    mov rax, [h_instance]
    mov qword [rsp + MSVC_SHADOW_SIZE + 30h], rax
    mov qword [rsp + MSVC_SHADOW_SIZE + 28h], 0
    mov qword [rsp + MSVC_SHADOW_SIZE + 20h], 0
    mov dword [rsp + MSVC_SHADOW_SIZE + 18h], CW_USEDEFAULT
    mov dword [rsp + MSVC_SHADOW_SIZE + 10h], CW_USEDEFAULT
    mov dword [rsp + MSVC_SHADOW_SIZE + 08h], CW_USEDEFAULT
    mov dword [rsp + MSVC_SHADOW_SIZE],       CW_USEDEFAULT
    call [CreateWindowExA]
    mov [hwnd], rax
    test rax, rax
    je win_error

    ; fullscreen
    mov [monitor_info.cb_size], sizeof MONITORINFO

    mov rcx, [hwnd]
    mov edx, MONITOR_DEFAULTTOPRIMARY
    callms MonitorFromWindow

    mov rcx, rax
    lea rdx, [monitor_info]
    call [GetMonitorInfoA]
    test rax, rax
    je fullscreen_end

    mov rcx, [hwnd]
    mov edx, GWL_STYLE
    mov r8d, WS_VISIBLE
    ; xor r8, r8
    callms SetWindowLongA

    mov rcx, [hwnd]
    mov rdx, HWND_TOP
    mov r8d, [monitor_info.rc_monitor.left]
    mov r9d, [monitor_info.rc_monitor.top]
    mov eax, [monitor_info.rc_monitor.right]
    sub eax, [monitor_info.rc_monitor.left]
    mov qword [rsp + MSVC_SHADOW_SIZE + 00h], rax
    mov eax, [monitor_info.rc_monitor.bottom]
    sub eax, [monitor_info.rc_monitor.top]
    mov qword [rsp + MSVC_SHADOW_SIZE + 08h], rax
    mov qword [rsp + MSVC_SHADOW_SIZE + 10h], SWP_FRAMECHANGED or SWP_NOOWNERZORDER
    call [SetWindowPos]

    fullscreen_end:

    mov rcx, [hwnd]
    mov edx, SW_MAXIMIZE
    call [ShowWindow]

    mov rcx, [hwnd]
    call [UpdateWindow]

    _end:
    mov rsp, rbp
    pop rbp
    ret

    win_error:
    mov rsp, rbp
    pop rbp
    ret

; execute message loop for window & get input
update:
    push rbp
    mov rbp, rsp
    sub rsp, 100h
    and rsp, not 8h

    ; rdtsc
    ; shl rdx, 20h
    ; or rdx, rax
    ; mov [ticks_start], rdx

    lea rcx, [ticks_start]
    call [QueryPerformanceCounter]

    ; message loop
    _loop:
        lea rcx, [msg]
        xor rdx, rdx
        xor r8, r8
        xor r9, r9
        mov dword [rsp + MSVC_SHADOW_SIZE], PM_REMOVE
        call [PeekMessageA]
        test rax, rax ; _Out_ LPMSG lpMsg
        je loop_end

        cmp [msg.message], WM_QUIT
        jne @f
            mov [is_running], 0
            jmp loop_end
        @@:

        lea rcx, [msg]
        call [TranslateMessage]

        lea rcx, [msg]
        call [DispatchMessageA]

        jmp _loop
    loop_end:

    ; TODO: can probably get rid of is_controller_connected and just zero buttons_down if any buttons on the controller are pressed
    cmp [is_controller_connected], 0
    je @f
        mov [input.buttons_down], 0
    @@:
    cmp [is_xinput_loaded], 0
    je xinput_controller_poll_loop_end
    mov ecx, XUSER_MAX_COUNT - 1
    ; brk
    xinput_controller_poll_loop:
        ; brk
        mov [rsp + MSVC_SHADOW_SIZE], rcx
        mov [gamepad_ind], ecx

        lea rdx, [xinput_state]
        call [xinput_get_state_fn]
        test eax, eax
        jne xinput_controller_poll_loop_next

        ; buttons
        mov ax, [xinput_state.gamepad.w_buttons]
        test ax, ax
        je axis
        mov [is_controller_connected], 1

        test ax, XINPUT_GAMEPAD_A or XINPUT_GAMEPAD_B
        je @f
            bts [input.buttons_down], Keys.Fire
            ; rumble gamepad
        @@:

        test ax, XINPUT_GAMEPAD_X or XINPUT_GAMEPAD_Y or XINPUT_GAMEPAD_DPAD_DOWN
        je @f
            bts [input.buttons_down], Keys.Teleport
        @@:

        test ax, XINPUT_GAMEPAD_DPAD_UP
        je @f
            bts [input.buttons_down], Keys.Boost
            mov [input.boost_val], 7fffh
        @@:

        test ax, XINPUT_GAMEPAD_DPAD_LEFT
        je @f
            bts [input.buttons_down], Keys.Left
        @@:

        test ax, XINPUT_GAMEPAD_DPAD_RIGHT
        je @f
            bts [input.buttons_down], Keys.Right
        @@:

        test ax, XINPUT_GAMEPAD_START
        je @f
            bts [input.buttons_down], Keys.Pause
        @@:

        axis:
        STICK_TURN_DEADZONE_ABS := 6000h
        mov ax, [xinput_state.gamepad.s_thumb_lx]
        cmp ax, STICK_TURN_DEADZONE_ABS
        jl @f
            bts [input.buttons_down], Keys.Right
            jmp stick_turn_end
        @@:
        cmp ax, -STICK_TURN_DEADZONE_ABS
        jg stick_turn_end
            bts [input.buttons_down], Keys.Left
        stick_turn_end:

        TRIGGER_DEADZONE := 32
        movzx eax, [xinput_state.gamepad.b_right_trigger]
        cmp eax, TRIGGER_DEADZONE
        jb @f
            bts [input.buttons_down], Keys.Boost
            mov [is_controller_connected], 1
            imul eax, 128
            mov [input.boost_val], ax
        @@:

        jmp xinput_controller_poll_loop_end

        xinput_controller_poll_loop_next:
        mov rcx, [rsp + MSVC_SHADOW_SIZE]
        dec rcx
        jns xinput_controller_poll_loop
    xinput_controller_poll_loop_end:

    ; end rumble timer
    cmp [stop_rumble_counter], 0
    je rumble_end
    dec [stop_rumble_counter]
    jne rumble_end
        vibrate_controller 0, 0, 0
    rumble_end:

    _end:
    mov rsp, rbp
    pop rbp
    ret

throttle:
    ; NOTE: Windows documentation "strongly recommends" you use QueryPerformanceCounter() instead of the raw `rdtsc[p]` instruction
    ; rdtsc
    ; shl rdx, 20h
    ; or rdx, rax
    ; ticks_end in rdx
    lea rcx, [ticks_end]
    callms QueryPerformanceCounter
    mov rax, [ticks_end]

    sub rax, [ticks_start]
    imul rax, 1000 ; milliseconds
    cqo
    idiv [clock_freq]

    mov rcx, 1000 / 60
    cmp rcx, rax
    jb _end
    sub rcx, rax

    callms Sleep

    _end:
    ret

; draw pixels to screen
draw:
    push rbp
    mov rbp, rsp
    sub rsp, 80h
    and rsp, not 8

    mov rcx, [hwnd]
    lea rdx, [window_rect]
    call [GetClientRect]

    mov rcx, [hwnd]
    call [GetDC]
    push rax

    mov rcx, rax
    call windows.stretch_di_bits

    mov rcx, [hwnd]
    pop rdx
    call [ReleaseDC]

    mov rsp, rbp
    pop rbp
    ret

; in:
    ; rcx - HDC
stretch_di_bits:
    push rbp
    mov rbp, rsp
    sub rsp, 98h
    and rsp, not 8 ; align stack (StretchDIBits does a "movaps xmmword ptr" off of a stack offset so it must be aligned)

    ; rcx (HDC) = param
    xor edx, edx
    xor r8d, r8d
    mov r9d, [window_rect.right]
    sub r9d, [window_rect.left]
    mov r10d, [window_rect.bottom]
    sub r10d, [window_rect.top]
    mov dword [rsp + MSVC_SHADOW_SIZE + 00h], r10d
    mov dword [rsp + MSVC_SHADOW_SIZE + 08h], 0
    mov dword [rsp + MSVC_SHADOW_SIZE + 10h], 0
    mov dword [rsp + MSVC_SHADOW_SIZE + 18h], SCREEN_WIDTH
    mov dword [rsp + MSVC_SHADOW_SIZE + 20h], SCREEN_HEIGHT
    lea rax, [pixels]
    mov qword [rsp + MSVC_SHADOW_SIZE + 28h], rax
    lea rax, [bitmap_info]
    mov qword [rsp + MSVC_SHADOW_SIZE + 30h], rax
    mov dword [rsp + MSVC_SHADOW_SIZE + 38h], DIB_RGB_COLORS
    mov dword [rsp + MSVC_SHADOW_SIZE + 40h], SRCCOPY
    call [StretchDIBits]

    mov rsp, rbp
    pop rbp

    ret

process_event_bus:
    push rbp
    mov rbp, rsp
    sub rsp, 100h
    and rsp, not 8

	; rumble gamepad for events that happened this frame
	bt [event_bus], Event.Fire
	jnc @f
        vibrate_controller 8000h, 0, 4
	@@:
	bt [event_bus], Event.ShipDestroy
	jnc @f
	    vibrate_controller 3fffh, 0afffh, 43
	@@:

    mov rsp, rbp
    pop rbp
    ret

exit:
    xor ecx, ecx
    call [ExitProcess]
    ret ; I don't think this gets reached


section '.rdata' data readable

align 8
data import
    library\
        kernel, 'kernel32.dll',\
        user,   'user32.dll',\
        gdi,    'gdi32.dll',\
        winmm,  'winmm.dll'

    import kernel,\
        ExitProcess,               'ExitProcess',\
        LoadLibraryA,              'LoadLibraryA',\
        GetProcAddress,            'GetProcAddress',\
        QueryPerformanceCounter,   'QueryPerformanceCounter',\
        QueryPerformanceFrequency, 'QueryPerformanceFrequency',\
        Sleep,                     'Sleep',\
        ;FindResourceA ; may not be needed with `file`\
        ;LoadResource ; may not be needed with `file`\
        ;LockResource ; may not be needed with `file`\
        GetModuleHandleA,          'GetModuleHandleA',\
        GetLastError,              'GetLastError'

    import user,\
        SetCursor,         'SetCursor',\
        RegisterClassA,    'RegisterClassA',\
        CreateWindowExA,   'CreateWindowExA',\
        PeekMessageA,      'PeekMessageA',\
        TranslateMessage,  'TranslateMessage',\
        DispatchMessageA,  'DispatchMessageA',\
        DefWindowProcA,    'DefWindowProcA',\
        MessageBoxA,       'MessageBoxA',\
        ShowWindow,        'ShowWindow',\
        UpdateWindow,      'UpdateWindow',\
        SetWindowLongA,    'SetWindowLongA',\
        SetWindowPos,      'SetWindowPos',\
        BeginPaint,        'BeginPaint',\
        EndPaint,          'EndPaint',\
        GetDC,             'GetDC',\
        ReleaseDC,         'ReleaseDC',\
        GetClientRect,     'GetClientRect',\
        GetMonitorInfoA,   'GetMonitorInfoA',\
        MonitorFromWindow, 'MonitorFromWindow'

    import gdi,\
        StretchDIBits, 'StretchDIBits'

    import winmm,\
        timeBeginPeriod, 'timeBeginPeriod'

end data


end namespace
