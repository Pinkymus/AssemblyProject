section .data
    BOARD_OFFSET       equ 0
    ROW_OFFSET         equ 81
    COLUMN_OFFSET      equ 82
    CANDIDATES_OFFSET  equ 83
    STATE_SIZE         equ 85


section .text
    extern posselem
    extern SetValue
    extern SolveSudoku

    extern PrintBranching
    extern PrintBoard
    extern PrintBacktracking
    extern PrintContradiction

    extern sudokuBoard
    extern DebugPrintLocation
    extern CalculatePossibilities

    extern _exit

    global Branch
    global Backtrack


SaveState:
    ; 81 bytes  =   we should save the sudoku
    ; 1 byte    =   current column
    ; 1 byte    =   current row
    ; 2 bytes   =   remaining bitmask
    ; 85 bytes  =   full state

    ; r14 = Sudoku board
    ; rsp = Snapshot
    ; r12 = Row
    ; r13 = Column
    ; R8  = candidate mask

    ; TODO: why do we plus 8???
    ; and why in the world are we not using PUSH PUSH PUSH
    mov byte [rsp + 8 + ROW_OFFSET], r12b
    ; push byte r12b
    mov byte [rsp + 8 + COLUMN_OFFSET], r13b
    ; push byte r13b
    mov word [rsp + 8 + CANDIDATES_OFFSET], r8w
    ; push workd r8w

    ; Honestly just do a forloop that pushes each row of the sudoku, or whatever makes sense
    ; I guess in a way this should just be cupying
    lea rdi, [rsp + 8]
    mov rsi, r14
    mov rcx, 81

    cld
    rep movsb

    ret


PopState:
    ; TODO: why 24 sees odd.. think about that
    ; and why in the world are we not using POP POP POP
    movzx r12, byte [rsp + 24 + ROW_OFFSET]
    movzx r13, byte [rsp + 24 + COLUMN_OFFSET]
    movzx r8, word [rsp + 24 + CANDIDATES_OFFSET]

    mov rdi, r14
    lea rsi, [rsp + 24] 
    mov rcx, 81

    cld
    rep movsb

    ret


Branch:
    ; DEBUG PRINTING
        call PrintBranching
        call DebugPrintLocation
        call PrintBoard

    ; Calculate the bitmask for the branching location
    call CalculatePossibilities
    movzx r8, word [rel posselem]

    cmp r8, 0
    je NoPossibilities ; we have exhausted the possibilities


    sub rsp, STATE_SIZE ; reserve stackspace for the Sudoku state
    
    call SaveState
    call SetValue

    lea rdi, [rel sudokuBoard]
    call SolveSudoku

    NoPossibilities:
        call PrintContradiction
        call PrintBoard
        ; TODO: what should happen after a contradiction?

    call PopState
    add rsp, STATE_SIZE

    ; Print debug and exit after first pop
        call DebugPrintLocation
        call PrintBoard
        call _exit

    ret ; I think this segmentation faults

