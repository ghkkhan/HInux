bits 16
global putchar
global printf

putchar:
    ; print interrupt setup: prints the lower byte of ax (al) to screen
    mov ah, 0x0E
    mov bh, 0
    int 0x10        ; calls the interrupt, printing the character on screen
    ret

printf:
    push si
    push ax

.loop:
    lodsb           ; Loads a byte from si pointer to ax
    or al, al       ; if al == 0, then set zero flag

    jz .done        ; if zero flag is raised
    ; else keep on a printin~!
    call putchar


    jmp .loop

.done:
    ; pop stack in opposite order to restore registers
    pop ax
    pop si
    ret