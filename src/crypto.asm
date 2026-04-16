encrypt_data proc
    ; saving state
    push ax
    push bx
    push dx
    push cx
    push si
    push di

    xor si, si
    xor di, di
    cmp pw_len, 0 ; if there is not master pw, there is nothing to encrypt
    je @end_encrypt_loop

    mov bx, 8000
    mov cx, pw_len
    @encrypt_loop:
        cmp si, bx
        je @end_encrypt_loop
        mov ax, si ; moving pointer to ax, preparing for division
        xor dx, dx ; clearing dx form potential garbage      
        div cx            
        mov di, dx ; using remainder as an index for master pw 

        mov al, entries[si]
        xor al, master_pw[di]
        mov entries[si], al
        inc si
        jmp @encrypt_loop

    @end_encrypt_loop:
        ;restoring state
        pop di
        pop si
        pop cx
        pop dx
        pop bx
        pop ax
        ret
encrypt_data endp

; since xor is symmetric, I can use the same procedure for decryption
decrypt_data proc
    call encrypt_data
    ret
decrypt_data endp
