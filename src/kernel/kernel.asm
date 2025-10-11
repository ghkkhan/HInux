bits 16

section .text
extern putchar
extern printf
extern print_time
global _start

%define ENDL 0x0D, 0x0A

_start:
    jmp main

; -------- CODE Base
main:

    ;setup data segments
    mov ax, cs      ; Copy the code segment value
    mov ds, ax      ; Set data segment to match
    mov es, ax      ; Set extra segment to match

    mov ss, ax      ;   stack segment
    mov sp, 0xFFFF  ; some crazy number for the stack to start at...

    ; mov al, 0x04
    ; mov ah, 0
    ; int 0x10

    ; mov al, 1100b
    ; mov cx, 200
    ; mov dx, 200
    ; mov ah, 0x0C
    ; int 0x10

    mov si, msg
    call printf


    call print_time

    ;testing for input read
    mov si, msg2
    call printf
    call text_editor
    jmp done


text_editor:
    push ax

.loop:
    xor ah, ah
    int 0x16        ; keyboard read interrupt
    call putchar
    
    cmp al, 0x03    ; Ctrl-C character. end of text
    jz .done        ; if al == 0x03, finish loop and return to main

    cmp al, 0x0D
    jz .if
    jmp .endif 
.if:
    mov al, 0x0A
    call putchar

.endif:

    jmp .loop

.done:
    pop ax
    ret


done:
    cli
    hlt

section .data
data:
    msg     db  ENDL, ENDL, 'Welocme to HInux!!',ENDL,'Here is the time you requested: '    ,0
    msg2    db  ENDL, 'Type anything! I promise I will print it! :):', ENDL, 0
