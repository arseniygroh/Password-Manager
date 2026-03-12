.MODEL small
.STACK 100h

Entry STRUC
    siteName db 32 dup(0)  
    userName db 24 dup(0)  
    password db 24 dup(0)  
Entry ENDS

.DATA
PUBLIC entries
PUBLIC count
PUBLIC master_pw
PUBLIC pw_len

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
    

    ; === End of your code ===
    @finish:
        mov ah, 4Ch
        int 21h
end start