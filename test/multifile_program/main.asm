
section .text
    global _start
    extern PrintWelcome

_start:
    call PrintWelcome

    ; Exit program
    mov rax, 60
    xor rdi, rdi
    syscall
