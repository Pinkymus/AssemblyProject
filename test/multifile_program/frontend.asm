
section .data
    welcome db "Welcome to Sudoku!", 10
    welcomeLen equ $ - welcome

section .text
    global PrintWelcome

PrintWelcome:
    mov rax, 1          ; sys_write
    mov rdi, 1          ; stdout
    lea rsi, [rel welcome]
    mov rdx, welcomeLen
    syscall
    ret
