;
;   Prints time on boot. thats all. beginning test file.
;


org 0x7C00
bits 16

%define ENDL 0x0D, 0x0A

start:
    jmp main
    
puts:
    push si
    push ax

.loop:
    lodsb

    or al, al
    jz .done

    ; READ TIME FROM RTC
    mov ah, 0x02
    int 0x1A

    ; PRINT FIRST DIGIT OF TIME


    mov bx, 0
    mov bl, dh
    push bx

    mov bx, 0
    mov bl, cl
    push bx

    mov bx, 0
    mov bl, ch
    push bx

    mov cx, 3

.print_time:
    pop bx

    or cx, cx
    jz .done
    sub cx, 1

    mov al, bl
    and al, 0xf0
    
    shr al, 4
    add al, 0x30

    mov ah, 0x0e 
    mov bh, 0
    int 0x10

    ; PRINT SECOND DIGIT OF TIME
    mov al, bl
    and al, 0x0f
    add al, 0x30

    mov ah, 0x0e 
    mov bh, 0
    int 0x10

    mov al, 0x3b    
    mov ah, 0x0e 
    mov bh, 0
    int 0x10

    jmp .print_time

.done:
    ; This part clears the final misplaced semi-colon
    mov al, 0x08
    mov ah, 0x0e 
    mov bh, 0
    int 0x10

    mov al, 0x20
    mov ah, 0x0e 
    mov bh, 0
    int 0x10


    pop ax
    pop si
    ret

msg_hello: db 'xello World!',0



main: 

    ;setup data segments
    mov ax, 0
    mov ds, ax
    mov es, ax

    ;setup stack
    mov ss, ax
    mov sp, 0x7C00

    mov si, msg_hello
    call puts

    hlt
    

.halt:
    jmp .halt


times 510-($-$$) db 0
dw 0AA55h ; these two bytes should be at the last 2 bytes of the first sector
;           Tells the bios that the first sector has a boot loader...