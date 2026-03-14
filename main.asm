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

entries db (80 * 100) dup(0) ; here 80 is entry's size and 100 is a max amount

count dw 0 
master_pw db 24 dup(0)
pw_len dw 0

.CODE
start:
    ; === Your code here ===
    mov ax, @data
    mov ds, ax
    mov ax, 0B800h
    mov es, ax
    xor ax, ax

    push offset entry1
    call add_entry
    add sp, 2

    push 0
    push offset entry2
    call edit_entry
    add sp, 4

    push 0
    call delete_entry
    add sp, 2

    jmp @finish
    

    ; === End of your code ===
    @finish:
        mov ah, 4Ch
        int 21h
end start