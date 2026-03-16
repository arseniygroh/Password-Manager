; display.asm
.MODEL small
.STACK 100h

.DATA
HEADER_ATTRIBUTE   EQU 1Fh  ; White on blue
HEADER2_ATTRIBUTE  EQU 1Eh  ; Yellow on blue
HEADER3_ATTRIBUTE  EQU 13h  ; Teal on blue
LABELS_ATTRIBUTE   EQU 30h  ; Black on teal
SITE_ATTRIBUTE     EQU 0Ah  ; Light-green on black
LOGIN_ATTRIBUTE    EQU 07h  ; Light-grey on black
REVEAL_ATTRIBUTE   EQU 08h  ; Grey on black
STATUS_ATTRIBUTE   EQU 3Fh  ; White on teal
ATTR_FRAME         EQU 0Bh  ; Teal on black 
    
HEADER_ROW  EQU 0   ; Header
LABELS_ROW  EQU 1   ; Names
START_ROW   EQU 2   ; Beginning of list
REVEAL_ROW  EQU 23  ; Reveal
STATUS_ROW  EQU 24  ; Status

; Headers
; Row 0 - header
    header1  DB '  Password Manager         ', 0
    header2  DB '[1 record]                                              ', 0
    header3  DB 'XOR encrypted           ', 0

; 1 - fields
    fields       DB '  Site                          Username                Password                 '
; 23 - reveal
    reveal_line  DB '  File: PWMGR.DAT             Record size: 80 bytes (32+24+24)                   '
; 24 - status
    status_msg   DB '  Add   Edit   Del   Search   Reveal   Quit                                      '
; 2 - 22 - list 
    ; 0-31 (Site), 32-55 (User), 56-79 (Password)
    sample_site   DB 'ukma.edu.ua', 0
    sample_login  DB 'ip2345', 0
    sample_pass   DB '********', 0

; master password
    header_left      DB 'Password Manager v1.0                                   ', 0
    header_right     DB 'TASM/DOSBox             ', 0
    bot_left         DB 'XOR Cipher Password Manager                          ', 0
    bot_right        DB 'NaUKMA CSA 2026               ', 0

    msg_master       DB ' Master Password ', 0
    msg_locked       DB '[  LOCKED  ]', 0
    msg_prompt       DB 'Enter master password:', 0
    msg_continue     DB 'Press ENTER to continue', 0
    msg_exit         DB 'Press ESC to exit', 0

    mp_records          DB 'Records: encrypted (4-byte header PWM\x1A)', 0
    mp_file             DB 'File: PWMGR.DAT', 0

    pass_buffer         DB 20 dup(0)

.CODE
start:
    mov ax, @data
    mov ds, ax
    mov ax, 0B800h
    mov es, ax

; Master password window
    call draw_mp_window
    call get_master_pw

    cmp al, 0
    je @exit_program

    call clears

; Main window

    mov ah, 02h
    mov dl, 15
    mov dh, 12
    mov bh, 0
    int 10h
    call draw_header
    call draw_list
    call draw_reveal
    call draw_status
    call draw_lines_main

    mov ah, 00h
    int 16h

@exit_program:
    call clears
    mov ax, 4C00h
    int 21h

;=== Procedures ===
print_vram proc
    push si
    push di

  next_char:
    lodsb
    cmp al, 0
    je exit
    mov es:[di], ax
    add di, 2
    jmp next_char

  exit:
    pop di
    pop si
    ret
print_vram endp

clears PROC
    ; === Clear screen ===
    xor di, di
    mov cx, 80 * 25
    mov ax, 0720h

@cls:
    mov es:[di], ax
    add di, 2
    loop @cls
    ret

    clears ENDP

draw_header PROC
    ; Header
    mov di, (HEADER_ROW * 80 + 0) * 2
    mov si, offset header1
    mov ah, HEADER_ATTRIBUTE
    call print_vram

    mov di, (HEADER_ROW * 80 + 25) * 2
    mov si, offset header2
    mov ah, HEADER2_ATTRIBUTE
    call print_vram

    mov di, (HEADER_ROW * 80 + 56) * 2
    mov si, offset header3
    mov ah, HEADER3_ATTRIBUTE
    call print_vram

    ret
draw_header ENDP

draw_list PROC
    ; === Fields ===
    mov di, (LABELS_ROW * 80 + 0) * 2
    mov si, offset fields
    mov ah, LABELS_ATTRIBUTE
    mov cx, 80

@labels:
    lodsb
    mov es:[di], ax
    add di, 2
    loop @labels

    ; === List ===
    mov di, ((START_ROW + 1) * 80 + 2) * 2
    mov si, offset sample_site
    mov ah, SITE_ATTRIBUTE
    call print_vram

    mov di, ((START_ROW + 1) * 80 + 32) * 2
    mov si, offset sample_login
    mov ah, LOGIN_ATTRIBUTE
    call print_vram

    mov di, ((START_ROW + 1) * 80 + 56) * 2
    mov si, offset sample_pass
    mov ah, REVEAL_ATTRIBUTE
    call print_vram

    ret
draw_list ENDP

draw_reveal PROC
    ; === Reveal ===
    mov di, (REVEAL_ROW * 80 + 0) * 2
    mov si, offset reveal_line
    mov ah, REVEAL_ATTRIBUTE
    mov cx, 80

@reveal:
    lodsb
    mov es:[di], ax
    add di, 2
    loop @reveal

    ret
draw_reveal ENDP

draw_status PROC
    ; === Status ===
    mov di, (STATUS_ROW * 80 + 0) * 2
    mov si, offset status_msg
    mov ah, STATUS_ATTRIBUTE
    mov cx, 80

@status:
    lodsb
    mov es:[di], ax
    add di, 2
    loop @status
    ret
draw_status ENDP

draw_lines_main PROC
    ; horizontal
    mov di, (START_ROW * 80 + 0) * 2
    mov ax, 07C4h
    mov cx, 80

@draw_hline1:
    mov es:[di], ax
    add di, 2
    loop @draw_hline1

    mov di, (22 * 80 + 0) * 2
    mov ax, 07C4h
    mov cx, 80

@draw_hline2:
    mov es:[di], ax
    add di, 2
    loop @draw_hline2

    ; vertical
    mov cx, 10
    mov di, (3 * 80 + 31) * 2
    mov ax, 07B3h

@draw_vline:
    mov es:[di], ax
    mov es:[di + (55-31)*2], ax
    add di, 160
    loop @draw_vline

    ; T
    mov cx, 1
    mov di, (START_ROW * 80 + 31) * 2
    mov ax, 07C2h

@draw_T:
    mov es:[di], ax
    mov es:[di + (55-31)*2], ax
    add di, 160
    loop @draw_T

ret
draw_lines_main ENDP

draw_header_mp PROC
    call clears
    ; Header
    mov di, (HEADER_ROW * 80 + 0) * 2
    mov si, offset header_left
    mov ah, LABELS_ATTRIBUTE
    call print_vram

    mov di, (HEADER_ROW * 80 + 56) * 2
    mov si, offset header_right
    mov ah, LABELS_ATTRIBUTE
    call print_vram

    mov di, (STATUS_ROW * 80 + 0) * 2
    mov si, offset bot_left
    mov ah, LABELS_ATTRIBUTE
    call print_vram

    mov di, (STATUS_ROW * 80 + 50) * 2
    mov si, offset bot_right
    mov ah, LABELS_ATTRIBUTE
    call print_vram

    ret
draw_header_mp ENDP

draw_mp_window proc
    call draw_header_mp
    ; Top part of frames
    mov di, (7 * 80 + 12) * 2
    mov ah, ATTR_FRAME
    mov al, 0C9h             ; ╔
    mov es:[di], ax
    add di, 2

    mov cx, 67 - 12 - 1
    mov al, 0CDh             ; ═
@top:
    mov es:[di], ax
    add di, 2
    loop @top

    mov al, 0BBh             ; ╗
    mov es:[di], ax

; Sides
    mov di, (8 * 80 + 12) * 2
    mov cx, 18 - 7 - 1
    mov al, 0BAh             ; ║
@sides:
    mov es:[di], ax                          ; left
    mov es:[di + (67 - 12) * 2], ax          ; right
    add di, 160
    loop @sides

    mov di, (18 * 80 + 12) * 2
    mov al, 0C8h             ; ╚
    mov es:[di], ax
    add di, 2

    mov cx, 67 - 12 - 1
    mov al, 0CDh             ; ═
@bottom:
    mov es:[di], ax
    add di, 2
    loop @bottom

    mov al, 0BCh             ; ╝
    mov es:[di], ax

    ; Texts
    ; header
    mov di, (7 * 80 + 32) * 2
    mov si, offset msg_master
    mov ah, 0Eh ; Yellow
    call print_vram

    ; locked 
    mov di, (9 * 80 + 34) * 2
    mov si, offset msg_locked
    mov ah, ATTR_FRAME
    call print_vram

    ; prompt
    mov di, (11 * 80 + 15) * 2
    mov si, offset msg_prompt
    mov ah, 07h ; Grey
    call print_vram
    
    ; hints
    mov di, (15 * 80 + 15) * 2
    mov si, offset msg_continue
    mov ah, 08h ; Dark grey
    call print_vram

    mov di, (16 * 80 + 15) * 2
    mov si, offset msg_exit
    mov ah, 08h ; Dark grey
    call print_vram

    ; info
    mov di, (20 * 80 + 18) * 2
    mov si, offset mp_file
    mov ah, 08h ; Dark grey
    call print_vram

    mov di, (21 * 80 + 18) * 2
    mov si, offset mp_records
    mov ah, 08h ; Dark grey
    call print_vram

    ret
    draw_mp_window endp

input_form PROC
    ret
input_form ENDP

get_master_pw PROC
    xor cx, cx
    mov di, (12 * 80 + 15) * 2
    mov dl, 15

@pw_loop:
    mov ah, 02h
    mov dh, 12
    mov bh, 0
    int 10h

    mov ah, 00h
    int 16h

    cmp al, 0Dh ; Enter
    je @pw_cont
    cmp al, 1Bh ; Esc
    je @pw_exit
    cmp al, 08h ; Backspace
    je @read_bs

    cmp cx, 15
    jge @pw_loop
    
    ; save into buffer
    mov bx, cx
    mov pass_buffer[bx], al
    inc cx
    
    mov al, '*'
    mov ah, 0Ah 
    mov es:[di], ax
    add di, 2
    inc dl
    jmp @pw_loop

@read_bs:
    jcxz @pw_loop
    dec cx
    sub di, 2
    mov ax, 0720h ; change for space
    mov es:[di], ax
    dec dl
    jmp @pw_loop

@pw_cont:
    mov al, 1
    ret

@pw_exit:
    mov al, 0
    ret
get_master_pw ENDP

end start
