section .data
    Empty db " "
    EmptyLen equ $ - Empty

    Newline db 10
    NewlineLen equ $ - Newline

    Debug db "Debug :"
    DebugLen equ $ - Debug

section .bss
    charBuffer resb 1

section .text
global DebugPrintLocation

extern Print


DebugPrintLocation:
    lea rsi, [rel Debug] 
    mov rdx, DebugLen
    call Print

    ; Print row number from r12
    mov rax, r12

    add al, '0'
    mov [rel charBuffer], al

    lea rsi, [rel Empty] 
    mov rdx, EmptyLen
    call Print

    lea rsi, [rel charBuffer]
    mov rdx, 1
    call Print

    lea rsi, [rel Empty] 
    mov rdx, EmptyLen
    call Print

    ; Print column number from r13
    mov rax, r13

    add al, '0'
    mov [rel charBuffer], al

    lea rsi, [rel Empty] 
    mov rdx, EmptyLen
    call Print

    lea rsi, [rel charBuffer]
    mov rdx, 1
    call Print

    lea rsi, [rel Empty] 
    mov rdx, EmptyLen
    call Print

    lea rsi, [rel Newline] 
    mov rdx, NewlineLen
    call Print

    ret