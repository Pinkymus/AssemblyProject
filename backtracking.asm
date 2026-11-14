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

global Branch

Branch:
    call CalculatePossibilities
    movzx r8, word [rel posselem]   ; copy bit-mask to r8
    cmp r8, 0
    je NoPossibilities              ; if bit-mask = 0, there are no possibilities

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
        mov r8, [rsp]
        cmp r8, 0
        jz AllValuesFailed              ; All values have been tried and nothing is left

        mov word [rel posselem], r8w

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
        je PopState                     ; pop state and try again
        jmp Success                     ; else it was a success

    PopState:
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

    AllValuesFailed:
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

    NoPossibilities:
        mov rax, 1              ; Contradiction was reached
        ret                     ; Faliure = 1

    Success:
        pop r8                  ; Discard state
        pop r13                 ; by resetting stackpointer
        pop r12
        add rsp, STATE_SIZE

        mov rax, 0              ; Success = 0
        ret


