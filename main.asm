
section .data
    ; Sudoku board represented as a 1D array of 81 bytes.
    ; Each row contains 9 cells.
    ; 0 represents an empty cell.

    sudokuBoard:
        ; 1 branch NO backtrack
        ; db 6,0,4, 0,0,0, 0,3,0
        ; db 0,0,5, 7,0,3, 6,0,0
        ; db 2,3,0, 5,0,4, 8,0,1

        ; db 0,6,0, 8,0,2, 0,0,0
        ; db 0,0,2, 0,0,0, 7,0,0
        ; db 0,0,0, 9,0,6, 0,5,0

        ; db 7,0,6, 1,0,8, 0,9,2
        ; db 0,0,8, 4,0,9, 1,0,0
        ; db 0,2,0, 0,0,0, 4,0,5
        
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