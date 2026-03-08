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

    call draw_header
    call draw_list
    call draw_reveal
    call draw_status

   
    mov ax, 4C00h
    int 21h

;=== Procedures ===

draw_header PROC
    ret
draw_header ENDP

draw_list PROC
    ret
draw_list ENDP

draw_reveal PROC
    ret
draw_reveal ENDP

draw_status PROC
    ret
draw_status ENDP

input_form PROC
    ret
input_form ENDP

get_master_pw PROC
    ret
get_master_pw ENDP

end start