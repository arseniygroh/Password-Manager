;=== Procedures of display ===

; fields
draw_list PROC
    mov di, (LABELS_ROW * 80 + 0) * 2
    mov si, offset fields
    mov ah, LABELS_ATTRIBUTE
    mov cx, 80

@draw_fields:
    lodsb
    mov es:[di], ax
    add di, 2
    loop @draw_fields

    ; Check if entries are present
    mov cx, [count]
    jcxz @list_done         ; if count = 0, exit

    xor cx, cx              ; cx - index counter

@entries_loop:
    push cx

    ; SI = entries + (cx * 80)
    mov ax, cx
    mov bl, 80
    mul bl
    mov si, offset entries
    add si, ax              ; begining Entry (siteName)

    ; AX - index, SI - site offset, BX - user offset, DX - password offset
    mov ax, cx                               ; AX = currrent index
    mov bx, si
    add bx, 32                               ; BX = SI + 32 offset to username

    mov dx, si
    add dx, 56                               ; DX = SI + 56

    call draw_single_row

    pop cx
    inc cx
    cmp cx, [count]         ; check if end of list
    jl @entries_loop

@list_done:
    ret
draw_list ENDP

draw_single_row PROC
    push ax     ; AX = index
    push bx     ; BX = login offset
    push dx     ; DX = pass offset

    ; temp storage
    mov bp, ax 

    ; di = (START_ROW + 1 + index) * 160
    add ax, START_ROW + 1
    mov cx, 160
    mul cx
    mov di, ax

    push di
    mov ah, 07h             ; grey on black
    mov al, 0B3h
    mov es:[di + 31*2], ax
    mov es:[di + 55*2], ax
    pop di

    mov ax, [selected_index]
    cmp bp, ax
    jne @no_bg_highlight

    push di                 ; save row beginning address
    mov ah, SELECTED_ATTR   ; attr
    mov al, ' '
    mov cx, 80              ; fill the whole row
    
@bg_fill_loop:
    mov es:[di], ax
    add di, 2
    loop @bg_fill_loop
    pop di                  ; return to begging of row

    push di
    mov ah, 17h             ; keep blue
    mov al, 0B3h            ; |
    mov es:[di + 31*2], ax  ; between site and username
    mov es:[di + 55*2], ax  ; between username and password
    pop di

@no_bg_highlight:
    pop dx      ; DX = pass
    pop bx      ; BX = login
    pop ax      ; AX = index

    ; Site
    mov ah, SITE_ATTRIBUTE 

    cmp [is_searching], 1
    jne @no_search_site
    push bx
    mov bx, bp
    mov al, search_matches[bx]
    pop bx
    cmp al, 1
    jne @no_search_site
    mov ah, SEARCH_HIGHLIGHT_ATTR             ; change for white on yellow

@no_search_site:
    cmp bp, [selected_index]
    jne @skip_site_high
    mov ah, SELECTED_ATTR
    
@skip_site_high:
    push di
    add di, 4               ; 2 column
    call print_vram_with_attr
    pop di

    ; username
    mov ah, LOGIN_ATTRIBUTE
    cmp bp, [selected_index]    ; cmp current with selected
    jne @skip_login_high
    mov ah, SELECTED_USER_ATTR ; if same change for blue

@skip_login_high: 
    push si
    push di
    add di, 64              ; 32 column
    mov si, bx              ; login offset
    call print_vram_with_attr
    pop di
    pop si

    ; Password
    mov ah, FILEINFO_ATTRIBUTE
    cmp bp, [selected_index]
    jne @skip_pass_high
    mov ah, SELECTED_ATTR

@skip_pass_high:
    push si
    ; check if reveal mode
    cmp [reveal_mode], 1
    jne @show_stars
 
    cmp bp, [selected_index]
    je @show_real_pass

@show_stars:
    mov si, offset stars_hidden
    jmp @print_pass

@show_real_pass:
    mov ah, 1Ah
    mov si, dx              ; pass offset

@print_pass:
    push di
    add di, 112             ; 56 column
    call print_vram_with_attr
    pop di
    pop si

    ret
draw_single_row ENDP

draw_file_info proc
    mov di, (FILEINFO_ROW * 80 + 0) * 2
    mov si, offset file_info
    mov ah, FILEINFO_ATTRIBUTE
    mov cx, 80

@fileinfo_loop:
    lodsb
    mov es:[di], ax
    add di, 2
    loop @fileinfo_loop
    ret
draw_file_info endp

draw_reveal PROC
    ; clear 20nd and 21rd rows
    mov ax, 0720h
    mov di, (20 * 80) * 2
    mov cx, 80 * 2

@clear_rev:
    mov es:[di], ax
    add di, 2
    loop @clear_rev

    mov ax, 07C4h
    mov di, (19 * 80) * 2
    mov cx, 80
    @draw_hline2:
    mov es:[di], ax
    add di, 2
    loop @draw_hline2
    
    mov di, (22 * 80) * 2
    mov cx, 80
    @draw_hline3:
    mov es:[di], ax
    add di, 2
    loop @draw_hline3

    ; offset
    mov ax, [selected_index]
    mov bl, 80
    mul bl
    mov si, offset entries
    add si, ax

    ; print "REVEALED: "
    mov di, (20 * 80 + 2) * 2
    push si
    mov si, offset msg_rev_label
    mov ah, REV_LABEL_ATTR
    call print_vram_with_attr
    pop si

    ; print site name
    mov ah, REV_VALUE_ATTR
    call print_vram_with_attr

    ; print "/"
    mov ah, FILEINFO_ATTRIBUTE
    push si
    mov si, offset msg_rev_slash
    call print_vram_with_attr
    pop si

    ; print username
    add si, 32
    mov ah, REV_USER_ATTR
    call print_vram_with_attr

    ; Print" => "
    mov ah, FILEINFO_ATTRIBUTE
    push si
    mov si, offset msg_rev_arrow
    call print_vram_with_attr
    pop si

    ; print password
    add si, 24
    mov ah, REV_PASS_ATTR
    call print_vram_with_attr

    ; print hint "Press any key..."
    mov di, (21 * 80 + 2) * 2
    mov si, offset msg_rev_hint
    mov ah, FILEINFO_ATTRIBUTE
    call print_vram
    
    ret
draw_reveal ENDP

; print (si) row with attr
print_vram_with_attr proc
    push si
  @next_cycle:
    lodsb
    cmp al, 0
    je @done_cycle
    mov es:[di], ax
    add di, 2
    jmp @next_cycle
  @done_cycle:
    pop si
    ret
print_vram_with_attr endp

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

    mov di, (HEADER_ROW * 80 + 26) * 2
    mov ax, [count]
    add al, 30h
    mov ah, HEADER2_ATTRIBUTE
    mov es:[di], ax 

    mov di, (HEADER_ROW * 80 + 56) * 2
    mov si, offset header3
    mov ah, HEADER3_ATTRIBUTE
    call print_vram

    ret
draw_header ENDP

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

    mov di, (STATUS_ROW * 80 + 2) * 2
    mov si, offset Add_letter
    mov ah, 3Eh
    mov cx, 1
  
  @status_a:
    lodsb
    mov es:[di], ax
    add di, 2
    loop @status_a

    mov di, (STATUS_ROW * 80 + 8) * 2
    mov si, offset Edit_letter
    mov ah, 3Eh
    mov cx, 1

@status_e:
    lodsb
    mov es:[di], ax
    add di, 2
    loop @status_e

    mov di, (STATUS_ROW * 80 + 15) * 2
    mov si, offset Delete_letter
    mov ah, 3Eh
    mov cx, 1

@status_d:
    lodsb
    mov es:[di], ax
    add di, 2
    loop @status_d

    mov di, (STATUS_ROW * 80 + 24) * 2
    mov si, offset Search_letter
    mov ah, 3Eh
    mov cx, 1

@status_s:
    lodsb
    mov es:[di], ax
    add di, 2
    loop @status_s

    mov di, (STATUS_ROW * 80 + 33) * 2
    mov si, offset Reveal_letter
    mov ah, 3Eh
    mov cx, 1

@status_r:
    lodsb
    mov es:[di], ax
    add di, 2
    loop @status_r

    mov di, (STATUS_ROW * 80 + 42) * 2
    mov si, offset Quit_letter
    mov ah, 3Eh
    mov cx, 1

@status_q:
    lodsb
    mov es:[di], ax
    add di, 2
    loop @status_q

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

    cmp cx, SYMBOLS_IN_PASS
    jge @pw_loop
    
    ; save into buffer
    mov bx, cx
    mov master_pw[bx], al
    inc [pw_len]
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
    dec [pw_len]
    jmp @pw_loop

@pw_cont:
    mov al, 1
    ret

@pw_exit:
    mov al, 0
    ret
get_master_pw ENDP

draw_add_window proc
    mov di, (8 * 80 + 30) * 2
    mov si, offset msg_add_title
    mov ah, 0Eh ; Yellow
    call print_vram

    mov di, (10 * 80 + 15) * 2
    mov si, offset msg_site_lbl
    mov ah, 07h
    call print_vram

    mov di, (12 * 80 + 15) * 2
    mov si, offset msg_login_lbl
    call print_vram

    mov di, (14 * 80 + 15) * 2
    mov si, offset msg_pass_lbl
    call print_vram

    mov di, (16 * 80 + 25) * 2
    mov si, offset msg_add_hint
    mov ah, 08h
    call print_vram
    ret
draw_add_window endp

get_field_input proc
    push bx
    push cx
    push dx
    push di

    xor bx, bx          ; - counter of symbols 
@find_end_loop:
    cmp bx, cx          ; check if limit
    je @find_done
    mov al, [si + bx]   ; take character from buffer
    cmp al, 0           ; if 0 - entry ended
    je @find_done
    cmp al, ' '         ; if " " same
    je @find_done
    
    inc bx              ; if symbol present increment counter
    jmp @find_end_loop

@find_done:
    ; bx contains number of chars in word
    ; mov di to the end of it
    mov ax, bx
    shl ax, 1           ; AX = BX * 2
    add di, ax          ; offset on the end

@input_loop:
    mov ah, 02h
    push dx                ; save beginning position
    add dl, bl             ; offset on entered number of charecters
    xor bh, bh
    int 10h
    pop dx                 ; return to beginning position

    ; 2. Отримуємо клавішу
    mov ah, 00h
    int 16h

    cmp al, 0Dh         ; Enter
    je @done_ok
    cmp al, 1Bh         ; Esc
    je @done_esc
    cmp al, 08h         ; Backspace
    je @handle_bs

    cmp bx, cx
    jge @input_loop

    ; save into buffer
    mov [si + bx], al
    
    mov ah, 0Fh 
    mov es:[di], ax
    add di, 2    
    inc bx              ; next char
    jmp @input_loop

@handle_bs:
    cmp bx, 0
    je @input_loop
    dec bx
    sub di, 2
    
    ; clear symbol in buffer
    mov byte ptr [si + bx], 0
    
    ; clean on display
    mov ax, 0720h 
    mov es:[di], ax
    ; dec dl
    jmp @input_loop

@done_ok:
    mov al, 1
    jmp @cleanup

@done_esc:
    mov al, 0

@cleanup:
    pop di
    pop dx
    pop cx
    pop bx
    ret
get_field_input endp


input_form proc
    call draw_add_window

    ; clear entry buffer in data segment
    push ds
    pop es              ; es points on data
    mov di, offset buf_entry
    mov cx, 80
    mov al, 0
    ; fill 80 bytes with ' '

fill_entries_data_loop:
    mov [di], al    ; write
    inc di          ; move to next character
    loop fill_entries_data_loop
    
    mov ax, 0B800h
    mov es, ax          ; return es on video memory

    ; Entering site
    ; set position for site
    mov di, (10 * 80 + 25) * 2  ; row 10, column 25
    ; set position for coursor
    mov dx, 10 * 256 + 25       ; DH=10, DL=25
    mov si, offset buf_entry    ; beginning in buffer
    mov cx, 31                  ; max length
    call get_field_input
    cmp al, 0

    jne @i_login
    jmp @exit_i_form

@i_login:
    ; Entering login
    mov di, (12 * 80 + 25) * 2  ; row 12
    mov dx, 12 * 256 + 25
    mov si, offset buf_entry + 32 ; offset for login
    mov cx, 23
    call get_field_input
    cmp al, 0

    jne @i_pass
    jmp @exit_i_form

@i_pass:
    ; Entering password
    mov di, (14 * 80 + 25) * 2  ; row 14
    mov dx, 14 * 256 + 25
    mov si, offset buf_entry + 56 ; offset for pass
    mov cx, 23
    call get_field_input
    cmp al, 0

    jne @i_save
    jmp @exit_i_form

@i_save:
    ; save buffer
    push offset buf_entry
    call add_entry
    add sp, 2

    call save_file

@exit_i_form:
    ret
input_form endp

edit_form proc
    mov ax, [count]
    test ax, ax
    jnz @start_edit_logic  ; check if entries exist, else leave
    ret

@start_edit_logic:
    ; find chosen entry
    mov ax, [selected_index]
    mov bl, 80
    mul bl
    mov si, offset entries
    add si, ax
    
    ; copy info from entries array into buffer
    push es
    push ds
    pop es                  ; make ES = DS to copy
    mov di, offset buf_entry
    mov cx, 80
    rep movsb
    pop es                  ; return es on video memory

    ; draw add window
    call draw_add_window    
    ; change add on edit    
    mov di, (8 * 80 + 30) * 2
    mov si, offset msg_edit_title
    mov ah, 0Eh
    call print_vram

    ; print saved text
    mov ah, 0Fh
    mov di, (10 * 80 + 25) * 2
    mov si, offset buf_entry
    call print_vram_with_attr
    mov di, (12 * 80 + 25) * 2
    mov si, offset buf_entry + 32
    call print_vram_with_attr
    mov di, (14 * 80 + 25) * 2
    mov si, offset buf_entry + 56
    call print_vram_with_attr

    ; get field input as in the add 
    ; edit site
    mov di, (10 * 80 + 25) * 2
    mov dx, 10 * 256 + 25
    mov si, offset buf_entry
    mov cx, 31
    call get_field_input

    cmp al, 0
    jne @e_login        ; if not esc - continue
    jmp @exit_edit_form ; else exit
@e_login:
    ; edit login
    mov di, (12 * 80 + 25) * 2
    mov dx, 12 * 256 + 25
    mov si, offset buf_entry + 32
    mov cx, 23
    call get_field_input
    
    cmp al, 0
    jne @e_pass
    jmp @exit_edit_form
@e_pass:
    ; edit password
    mov di, (14 * 80 + 25) * 2
    mov dx, 14 * 256 + 25
    mov si, offset buf_entry + 56
    mov cx, 23
    call get_field_input
    
    cmp al, 0
    jne @e_save
    jmp @exit_edit_form
@e_save:
    push [selected_index]
    push offset buf_entry
    call edit_entry
    add sp, 4
    
    call save_file

@exit_edit_form:
    ret
edit_form endp

search_form proc
    ; draw window
    call draw_add_window

    mov ah, 00h     ;attr
    mov al, ' '
    
    ; clear login (row 12)
    mov di, (12 * 80 + 15) * 2
    mov cx, 50              ; length
@clear_login:
    mov es:[di], ax
    add di, 2
    loop @clear_login

    ; clear login (row 14)
    mov di, (14 * 80 + 15) * 2
    mov cx, 50
@clear_pass:
    mov es:[di], ax
    add di, 2
    loop @clear_pass

    mov di, (8 * 80 + 30) * 2
    mov si, offset msg_search_title
    mov ah, 0Eh             ; yellow
    call print_vram
    
    mov di, (16 * 80 + 25) * 2
    mov si, offset msg_search_hint
    mov ah, 08h             ; gray
    call print_vram

    ; clear buffer
    push es
    push ds
    pop es              ; make ES = DS to copy
    mov di, offset search_criteria
    mov cx, 32
    mov al, 0
    rep stosb           ; fill with 0
    pop es              ; return es on video memory

    ; entering request
    mov di, (10 * 80 + 25) * 2
    mov dx, 10 * 256 + 25   ; (row)dh = 10, (column)dl = 25
    mov si, offset search_criteria
    mov cx, 31
    call get_field_input
    
    cmp al, 0               ; if esc - exit
    je @cancel_search

    ; search
    mov [is_searching], 1
    call perform_search_logic
    ret

@cancel_search:
    mov [is_searching], 0
    ret
search_form endp

perform_search_logic proc
    push es
    push ds
    pop es
    mov di, offset search_matches
    mov cx, 100
    mov al, 0
    rep stosb
    pop es

    mov cx, 0               ; current index
@search_loop:
    cmp cx, [count]
    je @search_done
    
    push cx
    ; find offset of site 
    mov ax, cx
    mov bl, 80
    mul bl
    mov si, offset entries
    add si, ax              ; si = beginning of site name
    
    call check_substring    ; returns al = 1 if found
    
    pop cx
    mov bx, cx
    mov search_matches[bx], al ; save result into array with index of bx value
    
    inc cx
    jmp @search_loop

@search_done:
    ret
perform_search_logic endp

; if search_criteria exists 
check_substring proc
    push si
    mov di, offset search_criteria
    cmp byte ptr [di], 0    ; if criteria is empty
    je @no_match
    
@sub_loop:
    mov al, [si]
    mov bl, [di]
    test bl, bl             ; end of request - success
    jz @match_found
    test al, al             ; end of site name - fail
    jz @no_match
    
    cmp al, bl
    je @char_match
    inc si
    mov di, offset search_criteria ; clear search
    jmp @sub_loop

@char_match:
    inc si
    inc di
    jmp @sub_loop

@match_found:
    pop si
    mov al, 1
    ret
@no_match:
    pop si
    mov al, 0
    ret
check_substring endp

delete_form proc
    ; check if entry exists
    mov ax, [count]
    test ax, ax
    jz @exit_delete

    ; draw window
    mov bx, 10              ; starting row
@draw_warn_rows:
    mov ax, bx
    mov cl, 160
    mul cl
    mov di, ax
    add di, 20 * 2          ; offset to right
    
    mov cx, 40              ; width
    mov ah, 4Fh
    mov al, 20h
@fill_d_msg:
    mov es:[di], ax
    add di, 2
    loop @fill_d_msg
    
    inc bx
    cmp bx, 15
    jne @draw_warn_rows

    ; draw text
    mov di, (11 * 80 + 30) * 2
    mov si, offset msg_del
    mov ah, 4Fh             ; white on red
    call print_vram_with_attr

    mov di, (13 * 80 + 24) * 2
    mov si, offset msg_del_hint
    mov ah, 4Eh             ; yellow on red
    call print_vram_with_attr

    ; confirmation
@wait_d_key:
    mov ah, 00h
    int 16h

    cmp al, 1Bh             ; esc - cancel
    je @exit_delete
    cmp al, 0Dh             ; enter - confirm
    jne @wait_d_key

    push [selected_index]   ; push index of chosen row
    call delete_entry
    add sp, 2

    mov ax, [count]         ; new number of records
    cmp [selected_index], ax
    jl @save_deleted      ; if we are within list - continue
    
    test ax, ax             ; if list is empty
    jz @reset_index
    dec [selected_index]    ; else move selected higher
    jmp @save_deleted
@reset_index:
    mov [selected_index], 0

@save_deleted:
    call save_file          ; save changes

@exit_delete:
    ret
delete_form endp