org 0x7C00
bits 16

%define ENDL 0x0D, 0x0A

start:
    jmp main

main:
    
    ; cli ; no interruptions
    cld ; some sort of clear flag instruction

    mov ax, 0x50

    mov es, ax
    xor bx,bx

    ; Now read from the kernel file ********
    
    ; First begin by setting up the registers
    ; https://en.wikipedia.org/wiki/INT_13H#INT_13h_AH=42h:_Extended_Read_Sectors_From_Drive

    mov ah, 0x42 ; extended read sector function
    ;set dl to drive index (0x80 for hard disk)
    mov dl, 0x80

    ; set ds;si to point to DAP
    mov si, dap

    ; read from drive interrupt
    int 0x13 

    jmp 0x7E00 ; as that's where the program is loaded

    hlt

;SETUP DAP (Disk Address Packet)
dap:
    db 0x10     ;   size of DAP (defined to be 0x10)
    db 0        ;   unused byte (should be 0)
    dw 0x1      ;   number of sectors to be read (1 for now)
    dw 0x7E00   ;   Pointer to memory where read program will be stored
    dw 0x0000   ;   divided into two apparently (read more about segment:offset)
    dq 0x01     ;   'absolute number of start of sectors to read'


; The boot signature needs to be the last two bytes of the sector
; so we pad the remaining bytes with 0, then add 0xAA55 at the end 
times 510 - ($-$$) db 0
dw 0xAA55 ; Boot signature