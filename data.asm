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

entries db 8000 dup(0)
count dw 0


.CODE
start:
    PUBLIC add_entry
    PUBLIC delete_entry
    PUBLIC edit_entry
    PUBLIC search_entries
    PUBLIC load_file
    PUBLIC save_file
    mov ax, @data
    mov ds, ax
    xor ax, ax
    ; Short docs
    ; method accepts offset of an entry with a received data from user's keyboard

    push offset entry1
    call add_entry
    add sp, 2
    
    ; method accepts offset of a new entry and index of the record you want to edit [0, count - 1]
    push 0
    push offset entry2
    call edit_entry
    add sp, 4

    ; method accepts index of the record you want to delete [0, count - 1]
    push 0
    call delete_entry
    add sp, 2

    mov ah, 4Ch
    int 21h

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
        delete_loop:
            cmp cx, 0
            je end_delete_loop
            mov ds:[di], 0
            inc di
            dec cx
            jmp delete_loop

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

    search_entries proc
        ret
    search_entries endp

    save_file proc
        ret
    save_file endp

    load_file proc
        ret
    load_file endp

end start