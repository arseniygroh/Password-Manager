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

.CODE
start:
    mov ax, @data
    mov ds, ax
    mov ax, 0B800h
    mov es, ax

    ; === Clear screen ===
    xor di, di
    mov cx, 80 * 25
    mov ax, 0720h

@cls:
    mov es:[di], ax
    add di, 2
    loop @cls

; Main window
    call draw_header
    call draw_list
    call draw_reveal
    call draw_status
    call draw_lines_main
    
    mov ah, 00h
    int 16h

    xor di, di
    mov cx, 80 * 25
    mov ax, 0720h

@cls_end:
    mov es:[di], ax
    add di, 2
    loop @cls_end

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

input_form PROC
    ret
input_form ENDP

get_master_pw PROC
    ret
get_master_pw ENDP

end start