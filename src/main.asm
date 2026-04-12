.MODEL small
.STACK 100h

Entry STRUC
    siteName db 32 dup(0)  
    userName db 24 dup(0)  
    password db 24 dup(0)  
Entry ENDS

.DATA

entry1 Entry<'github.com', 'Arsenii', 'qwerty123'>
entry2 Entry<'naukma.edu.ua', 'Vlad', 'pas1234'>
entry3 Entry<'linkedin.com', 'Ihor', 'pas1235'>

found_count dw 0
found_entries db 8000 dup(0)
search_criteria db 32 dup(0)
search_criteria_len dw 0

magic_header db 'PWM', 1Ah
magic_header_buffer db 4 dup(0)
fileName db 'data.txt', 0
fileHandle dw 0
;fileSavingErrorMsg db 'Error: cannot save data to file', 0Dh, 0Ah, '$'
;fileNotFoundErrorMsg db 'Error: file does not exit! Starting program with empty array...', 0Dh, 0Ah, '$'
;fileNotCreatedErrorMsg db 'Error: something wrong with file creation, try again', 0Dh, 0Ah, '$'
;fileReadingErrorMsg db 'Error: something went wrong with file reading', 0Dh, 0Ah, '$'
;noMasterPasError db 'Error: there is no master password provided!', 0Dh, 0Ah, '$'
;corruptedFileErrorMsg db 'Error: the file is corrupted', 0Dh, 0Ah, '$'
;wrong_pass_msg db 'Error: Invalid password or corrupted file!', 0Dh, 0Ah, '$'

fileSavingErrorMsg db 'Error: cannot save data to file', 0
fileNotFoundErrorMsg db 'Error: file does not exit! Starting program with empty array...', 0
fileNotCreatedErrorMsg db 'Error: something wrong with file creation, try again', 0Dh, 0Ah, '$'
fileReadingErrorMsg db 'Error: something went wrong with file reading', 0
noMasterPasError db 'Error: there is no master password provided!', 0
corruptedFileErrorMsg db 'Error: the file is corrupted', 0
wrong_pass_msg db 'Error: Invalid password or corrupted file!', 0

entries db (80 * 100) dup(0) ; here 80 is entry's size and 100 is a max amount

count dw 0 
selected_index DW 0        ; selected row
master_pw db 24 dup(0)
pw_len dw 0

HEADER_ATTRIBUTE   EQU 1Fh  ; White on blue
HEADER2_ATTRIBUTE  EQU 1Eh  ; Yellow on blue
HEADER3_ATTRIBUTE  EQU 13h  ; Teal on blue
LABELS_ATTRIBUTE   EQU 30h  ; Black on teal
SITE_ATTRIBUTE     EQU 0Ah  ; Light-green on black
LOGIN_ATTRIBUTE    EQU 07h  ; Light-grey on black
FILEINFO_ATTRIBUTE EQU 08h  ; Grey on black
STATUS_ATTRIBUTE   EQU 3Fh  ; White on teal
ATTR_FRAME         EQU 0Bh  ; Teal on black 
SELECTED_ATTR      EQU 1Fh  ; White on blue
SELECTED_USER_ATTR EQU 13h  ; Light-blue on blue

REV_LABEL_ATTR   EQU 0Eh  ; yellow
REV_VALUE_ATTR   EQU 0Fh  ; white
REV_USER_ATTR    EQU 03h  ; teal
REV_PASS_ATTR    EQU 0Ah  ; light-green
    
HEADER_ROW    EQU 0   ; Header
LABELS_ROW    EQU 1   ; Names
START_ROW     EQU 2   ; Beginning of list
FILEINFO_ROW  EQU 23  ; Reveal
STATUS_ROW    EQU 24  ; Status

SYMBOLS_IN_PASS EQU 24;

; Headers
; Row 0 - header
    header1  DB '  Password Manager         ', 0
    header2  DB '[0 record(-s)]                                              ', 0
    header3  DB 'XOR encrypted           ', 0

; 1 - fields
    fields       DB '  Site                          Username                Password                 '
; 23 - reveal
    file_info  DB '  File: PWMGR.DAT             Record size: 80 bytes (32+24+24)                   '
; 24 - status
    status_msg   DB '  Add   Edit   Del   Search   Reveal   Quit                                      '
; 2 - 22 - list 
; 0-31 (Site), 32-55 (User), 56-79 (Password)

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

    mp_records       DB 'Records: encrypted (4-byte header PWM\x1A)', 0
    mp_file          DB 'File: PWMGR.DAT', 0

    stars_hidden     DB '********', 0
;reveal
    reveal_mode      DB 0 ; 0 - hidden, 1 - shown
    msg_rev_label    DB 'REVEALED: ', 0
    msg_rev_slash    DB '  /  ', 0
    msg_rev_arrow    DB '  =>  ', 0
    msg_rev_hint     DB 'Press any key to hide password...', 0
;add
    msg_add_title    DB ' [ Add New Record ] ', 0
    msg_site_lbl     DB 'Site:     ', 0
    msg_login_lbl    DB 'Login:    ', 0
    msg_pass_lbl     DB 'Password: ', 0
    msg_add_hint     DB '[ENTER] Save   [ESC] Cancel', 0

    msg_edit_title    DB ' [ Edit Record ]         ', 0
;search
    is_searching     db 0            ; 1 if active
    search_matches   db 100 dup(0)   ; results
    msg_search_title db ' [ Search Site ] ', 0
    msg_search_hint  db ' [ENTER] Search   [ESC] Clear ', 0
    
    SEARCH_HIGHLIGHT_ATTR equ 0EFh    ; black on yellow
;delete
    msg_del          db ' [ DELETE RECORD? ] ', 0
    msg_del_hint     db ' [ENTER] Confirm    [ESC] Cancel ', 0

    pass_buffer         DB 20 dup(0)
    temp_entry          DB 80 dup(' ')
    buf_entry           DB 40, 0, 40 dup(0)
    ; 40 - max length, 0 - actual input string length, 40 dup 0 - symbols 

.CODE
start:
    ; === Your code here ===
    mov ax, @data
    mov ds, ax
    mov ax, 0B800h
    mov es, ax
    xor ax, ax

    call draw_mp_window     
    call get_master_pw
    
    cmp al, 0
    jne @start_main_loop
    jmp @finish


@start_main_loop:
call load_file
main_ui_loop:
    call clears
    call draw_header
    call draw_lines_main
    call draw_list
    call draw_file_info
    call draw_status
    
    mov ah, 00h
    int 16h

    cmp al, 'r'
    je @is_reveal
    cmp al, 'R'
    je @is_reveal
    jmp @not_reveal

@is_reveal:
    jmp do_reveal

@not_reveal:
    cmp al, 'a'
    je @is_add
    cmp al, 'A'
    jne @not_add

@is_add:
    call input_form
    jmp main_ui_loop 

@not_add:
    cmp al, 'e'
    je @is_edit
    cmp al, 'E'
    je @is_edit
    jmp @not_edit

@is_edit:
    call edit_form
    jmp main_ui_loop

@not_edit:

    cmp al, 'd'
    je @is_delete
    cmp al, 'D'
    jne @not_delete
@is_delete:
    call delete_form
    jmp main_ui_loop
@not_delete:

    cmp al, 's'
    je @is_search
    cmp al, 'S'
    jne @not_search

@is_search:
    call search_form
    jmp main_ui_loop

@not_search:

    cmp al, 'q'
    je @is_quit
    cmp al, 'Q'
    jne @not_quit

@is_quit:
    jmp @finish

@not_quit:
    cmp al, 1Bh         ; Esc -> exit
    jne @not_esc
    jmp @finish
@not_esc:
    cmp ah, 48h         ; up
    je move_up
    cmp ah, 50h         ; down 
    je move_down
    jmp main_ui_loop


@ui_loop_jump:
    jmp main_ui_loop    

move_up:
    cmp selected_index, 0
    je @ui_loop_jump
    dec selected_index
    jmp main_ui_loop

move_down:
    mov ax, [count]
    dec ax
    cmp selected_index, ax
    je @ui_loop_jump
    inc selected_index
    jmp main_ui_loop

do_reveal:
    mov [reveal_mode], 1
    
    call draw_list
    call draw_reveal
    
    mov ah, 00h                ; wait for any key to exit
    int 16h
    
    mov[reveal_mode], 0
    jmp main_ui_loop    
      

    ;mov search_criteria[0], 'n'
    ;mov search_criteria[1], 'a'
    ;mov search_criteria[2], 'u'
    ;mov search_criteria[3], 'k'
    ;mov search_criteria[4], 'm'
    ;mov search_criteria[5], 'a'
    ;mov search_criteria_len, 6

    ;call search_entries
    jmp @finish

    INCLUDE data.asm
    INCLUDE crypto.asm
    INCLUDE display.asm

; === End of your code ===

@finish:
    call clears
    mov ah, 4Ch
    int 21h
end start