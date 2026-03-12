.MODEL small
.STACK 100h

Entry STRUC
    siteName db 32 dup(0)  
    userName db 24 dup(0)  
    password db 24 dup(0)  
Entry ENDS

.DATA
entry1 Entry<'github.com', 'Arsenii', 'qwerty123'>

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
        ret
    delete_entry endp

    edit_entry proc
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