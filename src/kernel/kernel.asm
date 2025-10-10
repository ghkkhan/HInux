org 0x7E00
bits 16

%define ENDL 0x0D, 0x0A

start:
    jmp main

data:
    msg     db  ENDL, ENDL, 'Welocme to HInux!!',ENDL,'Here is the time you requested: ',0

; -------- CODE Base
main:

    ;setup data segments
    mov ax, 0       ;   relative to 0x7E00 i think
    mov ds, ax      ;   data segment pointer
    mov es, ax      ;   additional data segment pointer

    mov ss, ax      ;   stack segment
    mov sp, 0x7E00

    mov si, msg
    call printf

    call print_time
    jmp done

putchar:
    ; print interrupt setup: prints the lower byte of ax (al) to screen
    mov ah, 0x0e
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


print_time:
    push si         ; pushed for general printing
    push ax         ; pushed for general printing
    push bx         ; pushed for general storage register
    push cx         ; pushed for clock reading
    push dx         ; pushed for clock reading

    ; interrupt to read time:
    mov ah, 0x02
    int 0x1A

    ; as we found out, the results of the interrupt are stored in
    ; cx and dx:
    ; dh stores the second 
    ; cl stores the minute
    ; ch stores the hour
    ; Each of those are stored over 2 digits, 4 bits each


    ; push the seconds values to stack
    mov bx, 0
    mov bl, dh
    push bx

    ;push the minutes value to stack
    mov bx, 0
    mov bl, cl
    push bx

    ;push the hours value to stack
    mov bx, 0
    mov bl, ch
    push bx

    mov cx, 2       ; Used to iterate through the loop 3 types (HH:MM:SS)

.loop:
    pop bx          ; pop from stack and store in bx

    ; setup digit 1 of time
    mov al, bl
    and al, 0xf0

    shr al, 0x04    ; shift the value to the lower bits
    add al, 0x30    ; add '0' to the value of al to get the ascii of time

    call putchar

    ; print second digit of time
    mov al, bl
    and al, 0x0f
    ; no bit shift requred as the digit is already in the lower 4 bits
    add al, 0x30

    call putchar

    or cx, cx       ; if cx (i) == 0, then break out of loop
    jz .done
    sub cx, 1       ; decrement i by 1

    mov al, 0x3A    ; hex for ascii ':'
    call putchar

    jmp .loop

.done:
    pop dx
    pop cx
    pop bx
    pop ax
    pop si

    ret             ; go back to main
    
done:
    cli
    hlt