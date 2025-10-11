bits 16
global print_time   ; so that the linker has access to it... as well as kernel
extern putchar

; CHANGE TIME_DIF to 0x04 for EST
%define TIME_DIF 0x05


print_time:
    push si         ; pushed for general printing
    push ax         ; pushed for general printing
    push bx         ; pushed for general storage register
    push cx         ; pushed for clock reading
    push dx         ; pushed for clock reading

    mov al, 0x61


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

    mov cx, 0x02       ; Used to iterate through the loop 3 types (HH:MM:SS)

.loop:
    pop bx          ; pop from stack and store in bx

    ; if printing hour, jump to time_fix function
    push cx      ; store value of cx in case it changes
    cmp cx, 0x02     ; stores the result of OR into cx
    jz .fix_time

.time_fixed: ; used for jumping back from fixing the hour...
    pop cx      ; put value of cx back into itself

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

.fix_time:
    ; time is stored in in bl register in BCD format...
    ; take first 4 stored bits * 10 + lower 4 bits and store in al... 
    ; subtract 6 to convert from utc to cst, then push back ot BCD format in bl

    push cx
    mov cx, 10

    mov al, bl
    and al, 0xf0
    shr al, 0x04    ; shift the value to the lower bits
    
    
    mul cx        ; multiplies value of al by 10

    mov ah, al      ; store the digit into AH and begin working on the second digit
    mov al, bl
    and al, 0x0f
    add ah, al      ; adds the two numbers together, effectively giving us 1 byte representing the hours
    sub ah, TIME_DIF    ; cst:= utc - 5

    js .if          ; if sign bit is true, then underflow occured
    jmp .endif      ; else jump to endif

.if:
    add ah, 24    ; add 24 to ah and hope it works
.endif:
    ; convert the binary back to BCD and store in bl
    mov al, ah
    xor ah, ah

    div cx        ; divides ax by 10 and stores the quotient in ax, mod in dx
    shl al, 0x04    ; should shift value of al (0/1/2) to left
    add al, dl      ; add the mod value(0-9) on to the bit-shifted al
    mov bl, al  

    pop cx
    jmp .time_fixed ; return to hard coded caller.

.done:
    ; printout new line before returning...
    mov al, 0x2E
    call putchar
    mov al, 0x0A
    call putchar
    mov al, 0x0D
    call putchar

    pop dx
    pop cx
    pop bx
    pop ax
    pop si

    ret             ; go back to main