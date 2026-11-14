
section .data
    welcome db "Welcome to Sudoku!", 10 ; 10 means '\n' (newline)
    welcomeLen equ $ - welcome
    
    ; mb stands for Mini Box
    mbHoriTop db "╔═══╤═══╤═══╦═══╤═══╤═══╦═══╤═══╤═══╗", 10
    mbHoriTopLen equ $ - mbHoriTop

    mbHoriMid db "╠═══╪═══╪═══╬═══╪═══╪═══╬═══╪═══╪═══╣", 10
    mbHoriMidLen equ $ - mbHoriMid

    HoriMid db "╟───┼───┼───╫───┼───┼───╫───┼───┼───╢" , 10
    HoriMidLen equ $ - HoriMid

    mbHoriBot db "╚═══╧═══╧═══╩═══╧═══╧═══╩═══╧═══╧═══╝" , 10
    mbHoriBotLen equ $ - mbHoriBot

    VertSide db "║"
    VertSideLen equ $ - VertSide

    VertMid db "│"
    VertMidLen equ $ - VertMid

    Empty db " "
    EmptyLen equ $ - Empty

    Newline db 10
    NewlineLen equ $ - Newline

    Branching db "branching...", 10
    BranchingLen equ $ - Branching

    Backtracking db "backtracking!!!", 10
    BacktrackingLen equ $ - Backtracking

    Contradiction db "A contradiction was reached", 10
    ContradictionLen equ $ - Contradiction

    Debug db "Debug :"
    DebugLen equ $ - Debug

    DebugMask db "Debug mask: "
    DebugMaskLen equ $ - DebugMask

section .bss
    charBuffer resb 1
    maskBuffer resb 10

section .text
global PrintWelcome
global PrintBoard
global PrintBranching
global PrintBacktracking
global PrintContradiction

global DebugPrintLocation
global DebugPrintNumberInRCX
extern posselem
global DebugPrintPossibilities

; perhaps we would like to see 'playback' of the solution

PrintWelcome:
    lea rsi, [rel welcome] ; lea means "load effective address" and gives us the welcome message address
    mov rdx, welcomeLen
    call Print
    ret

PrintBoard:
    ; r14 holds address of the sudokuboard

    mov r9, 0              ; row number
    mov r10, 0              ; col number

    lea rsi, [rel mbHoriTop] 
    mov rdx, mbHoriTopLen
    call Print

    ;repreat 8 times
    ForRows:
        call PrintSudokuRow

        ChooseRowBorder:
            cmp r9, 2  
            je MiniBoxRowSep   
            cmp r9, 5
            je MiniBoxRowSep   
            cmp r9, 8
            je MiniBoxRowSep   

            lea rsi, [rel HoriMid] 
            mov rdx, HoriMidLen
            call Print

            jmp UpdateRowForLoop

        MiniBoxRowSep:
            lea rsi, [rel mbHoriMid] 
            mov rdx, mbHoriMidLen
            call Print

        UpdateRowForLoop:
            add r9, 1
            mov r10, 0
            ; if not row 8 do it again
            cmp r9, 8  
            jne ForRows   

    call PrintSudokuRow
    lea rsi, [rel mbHoriBot] 
    mov rdx, mbHoriBotLen
    call Print
    ret
    
    PrintSudokuRow:
        lea rsi, [rel VertSide] 
        mov rdx, VertSideLen
        call Print

    PrintNextCell:
        mov rax, r9            ; get the row number
        imul rax, 9             ; time by 9 to move in the array
        add rax, r10            ; plus by column

        cmp r10, 9              ; Column 9 is end
        jae EndRow

        mov al, [r14 + rax]     ; Retrieve the cell
        cmp al, 0               ; Is this cell empty?
        je PrintEmpty

    PrintNumber:
        ; Convert number into ASCII
        add al, '0'
        mov [rel charBuffer], al

        lea rsi, [rel Empty] 
        mov rdx, EmptyLen
        call Print

        lea rsi, [rel charBuffer]
        mov rdx, 1
        call Print

        lea rsi, [rel Empty] 
        mov rdx, EmptyLen
        call Print
        jmp ChooseBorder

    ChooseBorder:
        cmp r10, 2  
        je MiniBoxSep   
        cmp r10, 5
        je MiniBoxSep   
        cmp r10, 8
        je MiniBoxSep   

        lea rsi, [rel VertMid] 
        mov rdx, VertMidLen

        call Print
        jmp NextCell

    MiniBoxSep:
        lea rsi, [rel VertSide] 
        mov rdx, VertSideLen
        call Print

        jmp NextCell

    PrintEmpty:
        lea rsi, [rel Empty] 
        mov rdx, EmptyLen
        call Print

        lea rsi, [rel Empty] 
        mov rdx, EmptyLen
        call Print
        lea rsi, [rel Empty] 
        mov rdx, EmptyLen
        call Print

        jmp ChooseBorder

    NextCell:
        add r10, 1
        jmp PrintNextCell

    EndRow:
        lea rsi, [rel Newline] 
        mov rdx, NewlineLen
        call Print
        ret

PrintBranching:
    ; Placeholder for printing when the program branches
    ; The function should make it clear to the user that branching is happening
    lea rsi, [rel Branching] 
    mov rdx, BranchingLen
    call Print

    ret

PrintBacktracking:
    ; Placeholder for printing when the program backtracks
    ; The function should make it clear to the user that backtracking is happening
    lea rsi, [rel Backtracking] 
    mov rdx, BacktrackingLen
    call Print

    ret

PrintContradiction:
    lea rsi, [rel Contradiction] 
    mov rdx, ContradictionLen
    call Print

    ret


DebugPrintLocation:
    lea rsi, [rel Debug] 
    mov rdx, DebugLen
    call Print

    ; Print row number from r12
    mov rax, r12

    add al, '0'
    mov [rel charBuffer], al

    lea rsi, [rel Empty] 
    mov rdx, EmptyLen
    call Print

    lea rsi, [rel charBuffer]
    mov rdx, 1
    call Print

    lea rsi, [rel Empty] 
    mov rdx, EmptyLen
    call Print

    ; Print column number from r13
    mov rax, r13

    add al, '0'
    mov [rel charBuffer], al

    lea rsi, [rel Empty] 
    mov rdx, EmptyLen
    call Print

    lea rsi, [rel charBuffer]
    mov rdx, 1
    call Print

    lea rsi, [rel Empty] 
    mov rdx, EmptyLen
    call Print

    lea rsi, [rel Newline] 
    mov rdx, NewlineLen
    call Print

    ret


DebugPrintNumberInRCX:

    mov rax, rcx
    add al, '0'
    mov [rel charBuffer], al

    lea rsi, [rel Debug]
    mov rdx, DebugLen
    call Print

    lea rsi, [rel Empty]
    mov rdx, EmptyLen
    call Print

    lea rsi, [rel charBuffer]
    mov rdx, 1
    call Print

    lea rsi, [rel Empty]
    mov rdx, EmptyLen
    call Print

    lea rsi, [rel Newline]
    mov rdx, NewlineLen
    call Print

    ret


Print: ; (rsi: address of string, rdx: length)
    mov rax, 1 ; syscall number for sys_write
    mov rdi, 1 ; file descriptor 1 is stdout (aka write to the terminal (usually))
    syscall
    ret
    


DebugPrintPossibilities:
    push rax
    push rcx
    push rdx
    push rsi
    push rdi

    ; Load the 9-bit candidate mask
    movzx eax, word [rel posselem]

    ; Convert bits 8 down to 0 into ASCII
    mov rcx, 9

.ConvertLoop:
    dec rcx

    ; Check the current bit
    bt eax, ecx

    ; Convert carry flag into ASCII '0' or '1'
    setc dl
    add dl, '0'

    mov [maskBuffer + rcx], dl

    test rcx, rcx
    jnz .ConvertLoop

    mov byte [maskBuffer + 9], 10

    ; Print label
    lea rsi, [rel DebugMask]
    mov rdx, DebugMaskLen
    call Print

    ; Print mask
    lea rsi, [rel maskBuffer]
    mov rdx, 10
    call Print

    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rax
    ret