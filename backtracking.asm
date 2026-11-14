section .data
    STATE_SIZE         equ 88

section .text
extern posselem
extern SetValue
extern SolveSudoku

extern PrintBranching
extern PrintBoard
extern PrintBacktracking
extern PrintContradiction
extern DebugPrintPossibilities
extern DebugPrintLocation

extern sudokuBoard
extern CalculatePossibilities

extern _exit

global Branch
global Backtrack

    ; r14 = Sudoku board
    ; rsp = Snapshot
    ; r12 = Row
    ; r13 = Column
    ; R8  = candidate mask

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


    SaveState:
        sub rsp, STATE_SIZE
        PushBoard:
            lea rdi, [rsp]
            mov rsi, r14
            mov rcx, 81

            cld
            rep movsb
        
        push r12 ; push 1 byte data + 7 byte empty
        push r13
        push r8

    TryValues:
        mov r8, [rsp]
        cmp r8, 0
        jz AllCandidatesFailed              ; All values have been tried and nothing is left

        mov word [rel posselem], r8w

        call DebugPrintPossibilities

        call SetValue                   ; selected value in rcx
        dec rcx
        mov rdx, 1
        shl rdx, cl
        not rdx
        and word [rel posselem], dx     ; REMOVE IT FROM THE MASK
        
        movzx r8, word [rel posselem]
        mov [rsp], r8

        lea rdi, [rel sudokuBoard]
        call SolveSudoku

        cmp rax, 1                      ; contradiction reached
        je PopState
        jmp Success

    PopState:
        call PrintBacktracking
        pop r8
        pop r13
        pop r12

        PopBoard:
            mov rdi, r14
            lea rsi, [rsp] 
            mov rcx, 81

            cld
            rep movsb

        add rsp, (STATE_SIZE)

        jmp SaveState

    NoPossibilities:
        call PrintContradiction
        call PrintBoard
        mov rax, 1              ; Contradiction was reached
        ret

    AllCandidatesFailed:
        ; Restore the original Sudoku board before returning failure.
        pop r8
        pop r13
        pop r12

        mov rdi, r14
        lea rsi, [rsp + 24]
        mov rcx, 81
        cld
        rep movsb

        add rsp, STATE_SIZE

        mov rax, 1
        ret

    Success:
        pop r8
        pop r13
        pop r12

        add rsp, STATE_SIZE

        xor rax, rax            ; Success = 0
        ret


