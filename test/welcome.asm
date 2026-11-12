
default rel

; Windows API functions
extern GetStdHandle
extern WriteFile
extern ExitProcess

section .data
    message db "Hello from assembly!", 13, 10
    messageLen equ $ - message

section .bss
    bytesWritten resd 1

section .text
    global main

main:
    ; Reserve stack space for Windows API calls
    sub rsp, 40

    ; Get the standard output handle
    mov ecx, -11
    call GetStdHandle

    ; Write our message to the terminal
    mov rcx, rax
    lea rdx, [message]
    mov r8d, messageLen
    lea r9, [bytesWritten]
    mov qword [rsp + 32], 0
    call WriteFile

    ; Exit the program
    xor ecx, ecx
    call ExitProcess
