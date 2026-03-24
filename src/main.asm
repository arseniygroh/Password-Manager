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
entry3 Entry<'linkedin.com', 'Ihor', 'pas1235'>
found_count dw 0
found_entries db 8000 dup(0)
search_criteria db 32 dup(0)
search_criteria_len dw 0

magic_header db 'PWM', 1Ah
magic_header_buffer db 4 dup(0)
fileName db 'data.txt', 0
fileHandle dw 0
fileSavingErrorMsg db 'Error: cannot save data to file', 0Dh, 0Ah, '$'
fileNotFoundErrorMsg db 'Error: file does not exit! Starting program with empty array...', 0Dh, 0Ah, '$'
fileNotCreatedErrorMsg db 'Error: something wrong with file creation, try again', 0Dh, 0Ah, '$'
fileReadingErrorMsg db 'Error: something went wrong with file reading', 0Dh, 0Ah, '$'
noMasterPasError db 'Error: there is no master password provided!', 0Dh, 0Ah, '$'
wrong_pass_msg db 'Error: Invalid password or corrupted file!', 0Dh, 0Ah, '$'

entries db (80 * 100) dup(0) ; here 80 is entry's size and 100 is a max amount

count dw 0 
master_pw db 'wrongPas'
pw_len dw $ - master_pw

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

    push offset entry2
    call add_entry
    add sp, 2

    push offset entry3
    call add_entry
    add sp, 2

    push 1
    call delete_entry
    add sp, 2

    ;mov search_criteria[0], 'n'
    ;mov search_criteria[1], 'a'
    ;mov search_criteria[2], 'u'
    ;mov search_criteria[3], 'k'
    ;mov search_criteria[4], 'm'
    ;mov search_criteria[5], 'a'
    ;mov search_criteria_len, 6

    ;call search_entries
    call load_file
    jmp @finish
    

    INCLUDE data.asm
    INCLUDE crypto.asm
    ; === End of your code ===
    @finish:
        mov ah, 4Ch
        int 21h
end start