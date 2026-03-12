.MODEL small
.STACK 100h

.DATA

entries db 8000 dup(0)

.CODE
start:
    PUBLIC add_entry
    PUBLIC delete_entry
    PUBLIC edit_entry
    PUBLIC search_entries
    PUBLIC load_file
    PUBLIC save_file
    
    add_entry proc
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