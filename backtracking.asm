section .data
    STATE_SIZE         equ 88
    ; r14 = Sudoku board
    ; r12 = Row
    ; r13 = Column
    ; r8  = candidate bit-mask
section .text
extern posselem
extern SetValue
extern SolveSudoku
extern sudokuBoard
extern CalculatePossibilities
extern PrintNoSolution
extern _exit
extern initial_rsp

extern PrintBoard
extern PrintRSP
extern PrintInitialRSP
extern PrintIterations

global Branch

Branch:
    add r15, 1                          ; Count the number of branches attepted

    call CalculatePossibilities
    movzx r8, word [rel posselem]       ; copy found bit-mask to r8
    cmp r8, 0
    je NoPossibilities                  ; if bit-mask = 0, there are no possibilities

    SaveState:
        sub rsp, STATE_SIZE             ; reserve some space on the stack
        PushBoard:                      ; move bord onto reseved space
            lea rdi, [rsp]
            mov rsi, r14
            mov rcx, 81
            cld
            rep movsb
        
        push r12
        push r13
        push r8

    TryValues:

        ; Only after the final value will this code be relevant
        mov r8, [rsp]                       ; move bit-maks into r8                
            cmp r8, 0                  
            je AllValuesFailed              ; All values have been tried and nothing is left

            mov word [rel posselem], r8w

            call SetValue                   ; selected value in rcx

            dec rcx
            mov rdx, 1
            shl rdx, cl
            not rdx
            and word [rel posselem], dx     ; REMOVE IT FROM THE MASK
            
            movzx r8, word [rel posselem]   ; update the saved state on the stack!
        mov [rsp], r8

        call SolveSudoku

        cmp rax, 1                      ; contradiction reached
        je PopState                     ; pop state and try again
        jmp Success                     ; else it was a success

    PopState:
        ; Restore the row and column of this branch
        mov r12, [rsp + 16]
        mov r13, [rsp + 8]

        ; Restore the board to its state before trying the candidate
        mov rdi, r14
        lea rsi, [rsp + 24]
        mov rcx, 81
        cld
        rep movsb

        jmp TryValues       ; try next value

    AllValuesFailed:
        ; Restore the original Sudoku board before returning failure.
        pop r8
        pop r13
        pop r12

        mov rdi, r14
        lea rsi, [rsp]
        mov rcx, 81
        cld
        rep movsb

        add rsp, STATE_SIZE

    NoPossibilities:
        mov rax, [rel initial_rsp]
        sub rax, 16
        cmp rsp, rax
        je NoSolution

        ; call PrintIterations
        mov rax, 1              ; Contradiction was reached
        ret                     ; Faliure = 1

    Success:
        pop r8                  ; Discard state
        pop r13                 ; by resetting stackpointer
        pop r12
        add rsp, STATE_SIZE

        mov rax, 0              ; Success = 0
        ret


NoSolution:
    call PrintIterations
    call PrintNoSolution
    call _exit

