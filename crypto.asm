.MODEL small
.STACK 100h

.DATA
EXTRN entries:BYTE
EXTRN master_pw:BYTE
EXTRN pw_len:WORD

.CODE
start:
    PUBLIC encrypt_data
    PUBLIC decrypt_data
    ; === Your code here ===

    encrypt_data proc
        push ax
        push bx
        push dx
        push cx
        push si
        push di

        xor si, si
        xor di, di
        cmp pw_len, 0
        je @end_encrypt_loop

        mov bx, 8000
        mov cx, pw_len
        @encrypt_loop:
            cmp si, bx
            je @end_encrypt_loop
            mov ax, si
            div cl
            xor dh, dh
            mov dl, ah
            mov di, dx

            mov al, entries[si]
            xor al, master_pw[di]
            mov entries[si], al
            inc si
            jmp @encrypt_loop

        @end_encrypt_loop:
            pop di
            pop si
            pop cx
            pop dx
            pop bx
            pop ax
            ret
    encrypt_data endp

    decrypt_data proc
        call encrypt_data
        ret
    decrypt_data endp

    ; === End of your code ===
end start