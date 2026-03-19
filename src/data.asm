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
    ret
save_file endp

load_file proc
    ret
load_file endp