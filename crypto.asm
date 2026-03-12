.MODEL small
.STACK 100h

.DATA
pas db 'qwerty123', 0
master_pas db 'master'
master_len EQU $ - master_pas

EXTRN entries:BYTE
EXTRN master_pw:BYTE
EXTRN pw_len:WORD

.CODE
start:
    PUBLIC encrypt_data
    PUBLIC decrypt_data
    ; === Your code here ===
    mov ax, @data
    mov ds, ax
    mov ax, 0B800h
    mov es, ax
    xor ax, ax

    mov ah, 06h          ; Scroll up
    mov al, 0            ; AL=0 means clear
    mov bh, 07h          ; Attribute: white on black
    mov cx, 0000h        ; Upper-left corner: row 0, col 0
    mov dx, 184Fh        ; Lower-right: row 24 (18h), col 79 (4Fh)
    int 10h

    call encrypt_data
    call decrypt_data
    jmp @finish

    encrypt_data proc
        push ax
        push bx
        push dx
        push cx
        push si
        push di

        xor si, si
        xor di, di
        mov cl, master_len

        @encrypt_loop:
            cmp pas[si], 0
            je @end_encrypt_loop
            mov ax, si
            div cl
            xor dh, dh
            mov dl, ah
            mov di, dx

            mov al, pas[si]
            xor al, master_pas[di]
            mov pas[si], al
            inc si
            jmp @encrypt_loop

        @end_encrypt_loop:
            call display_pas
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

    display_pas proc
        push ax
        push bx
        push dx
        push cx
        push si

        xor si, si
        mov cx, 1
        mov dh, 8
        mov dl, 10
        mov bh, 0
       
        @print_loop:
            cmp pas[si], 0
            je @end_print_loop
            mov ah, 02h     
            int 10h
            mov al, pas[si]
            mov ah, 0Ah
            int 10h
            inc si
            inc dl
            jmp @print_loop

        @end_print_loop:
        pop si
        pop cx
        pop dx
        pop bx
        pop ax
        ret
    display_pas endp
    ; === End of your code ===
    @finish:
        mov ah, 4Ch
        int 21h
end start