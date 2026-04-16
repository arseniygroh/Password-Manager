; Short docs

; method accepts offset of an entry with a received data from user's keyboard
add_entry proc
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
    cmp ax, 100
    je done
    mov bx, 80
    mul bx
    mov di, offset entries
    add di, ax
    mov cx, bx
    add_loop: 
        cmp cx, 0
        je end_add_loop
        mov al, ds:[si]
        mov ds:[di], al
        inc si
        inc di
        dec cx
        jmp add_loop

    end_add_loop: 
        inc count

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
    push bp
    mov bp, sp  
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov bx, [bp + 4]
    cmp bx, 0
    jl done_delete 
    mov cx, count
    cmp cx, 0
    je done_delete
    dec cx
    cmp bx, cx
    jg done_delete
    inc cx
    mov ax, bx
    xor cx, cx
    mov cx, 80 
    mul cx
    mov di, offset entries
    add di, ax
    mov dx, 80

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
    
    setup_copy:
        mov cx, 80                 
        mul cx
        mov dx, 80
        mov si, offset entries
        add si, ax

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
        sub si, 80
        mov dx, 80

    delete_last_loop:
        cmp dx, 0
        je end_delete_loop
        mov ds:[si], 0
        inc si
        dec dx
        jmp delete_last_loop

    end_delete_loop:
        dec count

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
    push bp
    mov bp, sp  
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov bx, [bp + 6]
    mov si, [bp + 4]
    cmp bx, 0
    jl done_edit 
    mov cx, count
    cmp cx, 0
    je done_edit
    dec cx
    cmp bx, cx
    jg done_edit
    inc cx

    mov ax, bx
    xor cx, cx
    mov cx, 80 
    mul cx
    mov di, offset entries
    add di, ax

    edit_loop:
        cmp cx, 0
        je done_edit
        mov al, ds:[si]
        mov ds:[di], al
        inc si
        inc di
        dec cx
        jmp edit_loop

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
    cmp bx, 0
    je done_search
    mov bx, search_criteria_len
    cmp bx, 0
    je done_search
    mov bx, count
    mov ax, 80
    mul bx
    mov cx, ax
    xor ax, ax
    mov di, offset entries
    search_loop:
        xor si, si
        cmp ax, cx 
        je done_search
        xor bx, bx
        mov al, ds:[di]
        cmp al, search_criteria[si]
        push di
        je check_equality
        pop di
        jmp search_loop_util
        
        check_equality:
            cmp bx, search_criteria_len
            je entry_found
            mov al, ds:[di]
            cmp al, search_criteria[si]
            jne not_equal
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
                inc dx
                
        search_loop_util:
                add di, 80                 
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

save_file proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    xor ax, ax
    mov ah, 03Ch
    xor cx, cx 
    mov dx, offset fileName
    int 21h
    jc error_with_creation
    jmp created_well
    error_with_creation:
        call clears
        mov ah, 09h
        mov dx, offset fileNotCreatedErrorMsg
        int 21h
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
    mov [fileHandle], ax
    mov cx, 4
    xor di, di
    xor si, si
    cmp byte ptr [pw_len], 0
    je error_noMasterPassword
    enc_magic_header:
        cmp si, cx
        je end_enc_magic_header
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
        jmp enc_magic_header
       
    end_enc_magic_header:
    mov ah, 40h
    mov bx, [fileHandle]
    mov cx, 4
    mov dx, offset magic_header
    int 21h
    jc error_with_saving

    xor ax, ax
    mov ax, [count]
    mov dx, 80
    mul dx
    mov cx, ax
    xor ax, ax
    mov ah, 40h
    call encrypt_data
    mov dx, offset entries
    int 21h
    jc error_with_saving

    mov ah, 3Eh
    int 21h
    call decrypt_data   
    mov cx, 4
    xor di, di
    xor si, si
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

load_file proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    cmp byte ptr [pw_len], 0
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
    mov ah, 03Dh
    mov al, 0
    mov dx, offset fileName
    int 21h
    jc error_file_opening

    mov [fileHandle], ax
    mov ah, 03Fh
    mov bx, [fileHandle]
    mov cx, 4
    mov dx, offset magic_header_buffer
    int 21h
    jc error_file_reading

    mov ah, 03Fh
    mov cx, 8000
    mov dx, offset entries
    int 21h
    jc error_file_reading
    push ax
    mov ah, 3Eh
    int 21h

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
        call decrypt_data
        pop ax
        mov cx, 80
        xor dx, dx
        div cx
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
        pop ax
        mov [count], 0
        call clears

        mov di, (12 * 80 + 20) * 2  ; 12 row
        mov si, offset wrong_pass_msg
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

    error_corrupted_file:
        mov [count], 0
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