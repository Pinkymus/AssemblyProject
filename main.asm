
section .data
    ; Sudoku board represented as a 1D array of 81 bytes.
    ; Each row contains 9 cells.
    ; 0 represents an empty cell.

    sudokuBoard:
        ; No branching needed
        db 6,0,4, 0,0,0, 0,3,0
        db 0,0,5, 7,0,3, 6,0,0
        db 2,3,0, 5,0,4, 8,0,1

        db 0,6,0, 8,1,2, 0,0,0
        db 0,0,2, 0,0,0, 7,0,0
        db 0,0,0, 9,7,6, 0,5,0

        db 7,0,6, 1,0,8, 0,9,2
        db 0,0,8, 4,0,9, 1,0,0
        db 0,2,0, 0,0,0, 4,0,5

        ; VERY HARD SUDOKU, needs branching
        ; db 4,0,0, 0,0,0, 8,0,5
        ; db 0,3,0, 0,0,0, 0,0,0
        ; db 0,0,0, 7,0,0, 0,0,0

        ; db 0,2,0, 0,0,0, 0,6,0
        ; db 0,0,0, 0,8,0, 4,0,0
        ; db 0,0,0, 0,1,0, 0,0,0

        ; db 0,0,0, 6,0,3, 0,7,0
        ; db 5,0,0, 2,0,0, 0,0,0
        ; db 1,0,4, 0,0,0, 0,0,0

section .text
    global _start
    global _exit
    global sudokuBoard

    extern PrintWelcome
    extern PrintBoard
    extern SolveSudoku

_start:
    call PrintWelcome

    ; Pass the board's address to PrintBoard.
    lea rdi, [rel sudokuBoard] ; Perhaps move to r14, or something that is common across the files?
    call PrintBoard
    lea rdi, [rel sudokuBoard]
    call SolveSudoku
    lea rdi, [rel sudokuBoard]
    call PrintBoard


_exit:
    ; Exit successfully.
    mov rax, 60
    xor rdi, rdi
    syscall