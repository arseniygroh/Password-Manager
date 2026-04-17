; Short docs

; method accepts offset of an entry with a received data from user's keyboard
add_entry proc
    ; saving state
    push bp
    mov bp, sp  
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov si, [bp + 4]
    mov ax, count
    cmp ax, 100 ; checking if there is a free space in the array
    je done
    ; calculating an index for insertion
    mov bx, 80
    mul bx
    mov di, offset entries
    add di, ax
    ; ========
    mov cx, bx
    add_loop: 
        cmp cx, 0
        je end_add_loop
        mov al, ds:[si] ; need to get a char into al, since we can't move data from memory to memory 
        mov ds:[di], al ; writing data into the array
        inc si
        inc di
        dec cx
        jmp add_loop

    end_add_loop: 
        inc count

    ; restoring state
    done:
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        pop bp
        ret
add_entry endp
    
; method accepts index of the record you want to delete [0, count - 1]    
delete_entry proc
    ; saving state
    push bp
    mov bp, sp  
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov bx, [bp + 4] ; record's index
    cmp bx, 0        ; index can't be less than 0
    jl done_delete 
    mov cx, count
    cmp cx, 0        ; we can't delete if array is empty
    je done_delete
    dec cx
    cmp bx, cx       ; this prevents index out of bounds exception 
    jg done_delete
    inc cx
    mov ax, bx
    xor cx, cx
    ; index calculations
    mov cx, 80 
    mul cx
    mov di, offset entries
    add di, ax
    ; ========
    mov dx, 80 ; setting counter

    ; this block performs simple deletion if it is the last element
    mov ax, count
    dec ax
    cmp bx, ax
    je simple_delete    
    jmp setup_copy

    simple_delete:
        cmp dx, 0
        je end_delete_loop
        mov ds:[di], 0
        inc di
        dec dx
        jmp simple_delete
    
    ; this block calculates index of the last element this is needed to copy last elemnet on the position of the element being deleted 
    setup_copy:
        mov cx, 80                 
        mul cx
        mov dx, 80 ; restoring counter
        mov si, offset entries
        add si, ax

    ; this block performs copy operation of the last element 
    copy_loop:
        cmp dx, 0
        je delete_last
        mov al, ds:[si]
        mov ds:[di], al
        inc di
        inc si
        dec dx
        jmp copy_loop

    delete_last:
        sub si, 80 ; this line returns pointer to the beginning of the last element in the array
        mov dx, 80 ; restoring counter

    ; this block fills last element with zeros thereby deleting it
    delete_last_loop:
        cmp dx, 0
        je end_delete_loop
        mov ds:[si], 0
        inc si
        dec dx
        jmp delete_last_loop

    end_delete_loop:
        dec count

    ; restoring state
    done_delete:
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        pop bp
        ret
delete_entry endp

; method accepts offset of a new entry and index of the record you want to edit [0, count - 1]
edit_entry proc
; saving state
    push bp
    mov bp, sp  
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov bx, [bp + 6] ; index of the element you want to edit
    mov si, [bp + 4] ; new entry's offset
    cmp bx, 0        ; index can't be less than 0
    jl done_edit     ; we can't delete if array is empty 
    mov cx, count
    cmp cx, 0
    je done_edit
    dec cx
    cmp bx, cx      ; this prevents index out of bounds exception 
    jg done_edit
    inc cx

    ; this calculates index of the element you want to edit
    mov ax, bx
    xor cx, cx
    mov cx, 80 
    mul cx
    mov di, offset entries
    add di, ax
    ; =====

    ; this loop overwrites old entry's values with a new one
    edit_loop:
        cmp cx, 0
        je done_edit
        mov al, ds:[si]
        mov ds:[di], al
        inc si
        inc di
        dec cx
        jmp edit_loop

    ; restoring state
    done_edit:
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        pop bp
        ret
edit_entry endp 

; method searches for entries that contain "search_criteria" in theirs site names, before using it put a query in "search_criteria" var and its length in "search_criteria_len"

search_entries proc
; saving state
    push bp
    mov bp, sp  
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    xor dx, dx ; index of a found entry
    mov bx, count
    cmp bx, 0  ; checks if the array is empty
    je done_search
    mov bx, search_criteria_len
    cmp bx, 0 ; we can't search for empty entries
    je done_search
    mov bx, count
    ; calculating total array size in bytes
    mov ax, 80
    mul bx
    mov cx, ax
    xor ax, ax
    mov di, offset entries
    search_loop:
        xor si, si
        cmp ax, cx 
        je done_search ; exit if reached the end of the array
        xor bx, bx
        mov al, ds:[di]
        cmp al, search_criteria[si]
        push di
        je check_equality
        pop di
        jmp search_loop_util
        
        check_equality:
            cmp bx, search_criteria_len
            je entry_found ; if all chars matched
            mov al, ds:[di]
            cmp al, search_criteria[si]
            jne not_equal ; if sequence breaks
            inc di
            inc si
            inc bx
            jmp check_equality

        not_equal:
            pop di  
            jmp search_loop_util  
        
        entry_found:
            pop di
            xor si, si
            ; calculating offset in found_entries array
            push ax
            mov ax, 80
            push dx
            mul dx
            pop dx
            mov si, offset found_entries
            add si, ax           
            pop ax

            push bx              
            mov bx, 80
            push di
            entry_copy:
                cmp bx, 0
                je done_copy
                mov al, ds:[di]
                mov ds:[si], al
                inc di
                inc si
                dec bx
                jmp entry_copy
            
            done_copy:
                pop di                     
                pop bx
                inc dx ; increment found counter
                
        search_loop_util:
                add di, 80 ; move to the next entry                
                add ax, 80
                jmp search_loop

    done_search:
        mov found_count, dx
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        pop bp
        ret
search_entries endp

; method creates a file, encrypts entries array using XOR and saves it
; decrypts array back into memory afterwards to keep UI working

save_file proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    ;  file creation
    xor ax, ax
    mov ah, 03Ch
    xor cx, cx ; file attribute
    mov dx, offset fileName
    int 21h
    jc error_with_creation ; if carry flag is set then there is an error occured
    jmp created_well
    error_with_creation:
        call clears
        mov di, (12 * 80 + 20) * 2  ; 12 row
        mov si, offset fileNotCreatedErrorMsg
        mov ah, 0Ch
        call print_vram_with_attr
        mov ah, 00h
        int 16h
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret
    
    created_well:
    mov [fileHandle], ax ; save the returned handle for later use
    mov cx, 4            ; number of bytes to write
    xor di, di
    xor si, si
    cmp byte ptr [pw_len], 0 ; checks if master password is not provided
    je error_noMasterPassword
    ; encrypting magic header (PWM\x1A)
    enc_magic_header:
        cmp si, cx
        je end_enc_magic_header
        push cx ; saves cx value for proper looping
        mov cl, byte ptr [pw_len]
        mov ax, si ; get i 
        div cl     ; divide i by pw_len
        xor dh, dh ; getting rid of potential garbage in a higher byte in dx
        mov dl, ah ; receiving a remainder of division
        mov di, dx ; getting proper 2-byte index
        mov al, magic_header[si] ; receiving magic header's char
        xor al, master_pw[di] ; xoring it with master pw char
        mov magic_header[si], al
        inc si
        pop cx ; restoring cx
        jmp enc_magic_header
       
    ; writting encypted magic header and array to file   
    end_enc_magic_header:
    mov ah, 40h
    mov bx, [fileHandle]
    mov cx, 4 ; how many bytes to write
    mov dx, offset magic_header
    int 21h
    jc error_with_saving

    ; calculating how many bytes to write
    xor ax, ax
    mov ax, [count]
    mov dx, 80
    mul dx
    mov cx, ax
    xor ax, ax
    mov ah, 40h
    call encrypt_data ; encrypt entries array
    mov dx, offset entries
    int 21h
    jc error_with_saving

    ; decrypting array back to memory for UI
    mov ah, 3Eh
    int 21h
    call decrypt_data   
    mov cx, 4
    xor di, di
    xor si, si
    ; decrypting magic header back (xor is symmetric)
    dec_magic_header_save_file:
        cmp si, cx
        je finish_saving
        push cx
        mov cl, byte ptr [pw_len]
        mov ax, si
        div cl
        xor dh, dh
        mov dl, ah
        mov di, dx
        mov al, magic_header[si]
        xor al, master_pw[di]
        mov magic_header[si], al
        inc si
        pop cx
        jmp dec_magic_header_save_file

    error_noMasterPassword:
        call clears
        mov di, (12 * 80 + 20) * 2  ; 12 row
        mov si, offset noMasterPasError
        mov ah, 0Ch
        call print_vram_with_attr

        mov ah, 00h
        int 16h
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret

    finish_saving:
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret

    error_with_saving:
        call clears

        mov di, (12 * 80 + 20) * 2  ; 12 row
        mov si, offset fileSavingErrorMsg
        mov ah, 0Ch
        call print_vram_with_attr

        mov ah, 00h
        int 16h
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret
save_file endp

; method reads encrypted data from file, validates password and decrypts data into entries array
load_file proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    cmp byte ptr [pw_len], 0 ; checks if master pw is provided to prevent division by 0
    je error_noMasterPass
    jmp start_loading
    error_noMasterPass:
        call clears
        mov di, (12 * 80 + 20) * 2  ; 12 row
        mov si, offset noMasterPasError
        mov ah, 0Ch
        call print_vram_with_attr
        mov ah, 00h
        int 16h
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret

    start_loading:
    ; opening file for reading
    mov ah, 03Dh
    mov al, 0
    mov dx, offset fileName
    int 21h
    jc error_file_opening
    ; reading encrypted header
    mov [fileHandle], ax
    mov ah, 03Fh
    mov bx, [fileHandle]
    mov cx, 4
    mov dx, offset magic_header_buffer
    int 21h
    jc error_file_reading
    ; reading encrypted array
    mov ah, 03Fh
    mov cx, 8000
    mov dx, offset entries
    int 21h
    jc error_file_reading
    push ax ; saving actual read bytes to stack
    ; closing file
    mov ah, 3Eh
    int 21h
    ; decrypting magic header buffer
    mov cx, 4
    xor di, di
    xor si, si
    jmp dec_magic_header_load_file

    error_file_opening:
        call clears
        mov di, (12 * 80 + 20) * 2  ; 12 row
        mov si, offset fileNotFoundErrorMsg
        mov ah, 0Ch
        call print_vram_with_attr
        mov ah, 00h
        int 16h
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret
    error_file_reading:
        call clears
        mov ah, 09h
        mov di, (12 * 80 + 20) * 2  ; 12 row
        mov si, offset fileReadingErrorMsg
        mov ah, 0Ch
        call print_vram_with_attr
        mov ah, 00h
        int 16h
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret

    dec_magic_header_load_file:
        cmp si, cx
        je start_compare
        push cx
        mov cl, byte ptr [pw_len]
        mov ax, si
        div cl
        xor dh, dh
        mov dl, ah
        mov di, dx
        mov al, magic_header_buffer[si]
        xor al, master_pw[di]
        mov magic_header_buffer[si], al
        inc si
        pop cx
        jmp dec_magic_header_load_file
    
    start_compare:
        mov cx, 4
        xor si, si
    ; checking password integrity
    compare_loop:
        cmp cx, 0
        je end_compare_loop
        mov al, magic_header_buffer[si]
        mov ah, magic_header[si]
        cmp al, ah
        jne error_wrong_master_pas
        inc si
        dec cx
        jmp compare_loop
    
    end_compare_loop:
        ; if password is correct, decrypt user data
        call decrypt_data
        pop ax ; restore read bytes from stack
        mov cx, 80
        xor dx, dx
        div cx ; AX = Total bytes / 80
        cmp dx, 0
        jne error_corrupted_file   
        cmp ax, 100
        ja error_corrupted_file
        mov [count], ax

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

    
    error_wrong_master_pas:
        pop ax ; remove saved file size from stack to prevent crash
        mov [count], 0 ; reset count to 0 to protect UI from garbage data
        call clears

        mov di, (12 * 80 + 20) * 2  ; 12 row
        mov si, offset wrong_pass_msg
        mov ah, 0Ch
        call print_vram_with_attr

        mov di, (23 * 80 + 8) * 2
        mov si, offset msg_set_new
        mov ah, 07h
        call print_vram_with_attr

        mov di, (23 * 80 + 50) * 2
        mov si, offset msg_go_back
        mov ah, 07h
        call print_vram_with_attr

    wait_wrong_pass_input:
        mov ah, 00h
        int 16h

        cmp al, 1Bh
        je exit_program_from_load

        cmp al, 0Dh
        je setup_as_new_password

        jmp wait_wrong_pass_input

    setup_as_new_password:
        call save_file 
        jmp finish_loading_proc

    exit_program_from_load:
        call clears
        mov ax, 4C00h
        int 21h

finish_loading_proc:
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret

    error_corrupted_file:
        mov [count], 0 ; reset count to 0
        call clears
        mov di, (12 * 80 + 20) * 2  ; 12 row
        mov si, offset corruptedFileErrorMsg
        mov ah, 0Ch                
        call print_vram_with_attr
        mov ah, 00h
        int 16h
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret
load_file endp