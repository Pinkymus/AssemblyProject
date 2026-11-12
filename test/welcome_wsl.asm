
section .data
    ; The seven frames, separated by carriage returns
    frames:
        db 13, "Welcome"
        db 13, "wElcome"
        db 13, "weLcome"
        db 13, "welCome"
        db 13, "welcOme"
        db 13, "welcoMe"
        db 13, "welcomE"

    frameLength equ 8
    frameCount  equ 7
    repeatCount equ 10

    ; Delay of 150 milliseconds
    delay:
        dq 0            ; Seconds
        dq 150000000    ; Nanoseconds

    newline db 10

section .text
    global _start

_start:
    mov r12, repeatCount

animationLoop:
    mov r13, frames
    mov r14, frameCount

frameLoop:
    ; Print a single frame
    mov rax, 1           ; sys_write
    mov rdi, 1           ; stdout
    mov rsi, r13         ; frame address
    mov rdx, frameLength
    syscall

    ; Sleep for 150 ms
    mov rax, 35          ; sys_nanosleep
    lea rdi, [rel delay]
    xor rsi, rsi
    syscall

    ; Move to next frame
    add r13, frameLength
    dec r14
    jnz frameLoop

    ; Repeat the animation
    dec r12
    jnz animationLoop

    ; Print newline
    mov rax, 1
    mov rdi, 1
    lea rsi, [rel newline]
    mov rdx, 1
    syscall

    ; Exit
    mov rax, 60
    xor rdi, rdi
    syscall
