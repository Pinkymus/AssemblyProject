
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

    NoSolution db "No solution was found by the Algorithm", 10
    NoSolutionLen equ $ - NoSolution

section .bss
    charBuffer resb 1
    numberBuffer resb 21
    maskBuffer resb 10

section .text
global PrintWelcome
global PrintBoard
global PrintIterations
global PrintNoSolution
global PrintRSP
global PrintInitialRSP

global Print

extern posselem
extern initial_rsp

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



PrintIterations:
    mov rax, r15             ; Number to print
    lea rsi, [rel numberBuffer + 20]
    mov rbx, 10              ; Decimal base
    xor rcx, rcx            ; Digit counter

.convert:
    xor rdx, rdx            ; Clear remainder
    div rbx                 ; RAX / 10
                            ; Quotient  -> RAX
                            ; Remainder -> RDX

    add dl, '0'             ; Convert remainder to ASCII
    dec rsi
    mov [rsi], dl           ; Store digit
    inc rcx

    test rax, rax
    jnz .convert

    mov rdx, rcx            ; Number of digits
    call Print

    lea rsi, [rel Newline]
    mov rdx, NewlineLen
    call Print

    ret


PrintRSP:
    mov rax, rsp             ; Number to print
    lea rsi, [rel numberBuffer + 20]
    mov rbx, 10              ; Decimal base
    xor rcx, rcx             ; Digit counter

.convert_rsp:
    xor rdx, rdx            
    div rbx                 
    add dl, '0'             
    dec rsi
    mov [rsi], dl           
    inc rcx

    test rax, rax
    jnz .convert_rsp

    mov rdx, rcx            
    call Print

    lea rsi, [rel Newline]
    mov rdx, NewlineLen
    call Print

    ret


PrintInitialRSP:
    mov rax, [rel initial_rsp] ; Number to print
    lea rsi, [rel numberBuffer + 20]
    mov rbx, 10              ; Decimal base
    xor rcx, rcx             ; Digit counter

.convert_initial_rsp:
    xor rdx, rdx            
    div rbx                 
    add dl, '0'             
    dec rsi
    mov [rsi], dl           
    inc rcx

    test rax, rax
    jnz .convert_initial_rsp

    mov rdx, rcx            
    call Print

    lea rsi, [rel Newline]
    mov rdx, NewlineLen
    call Print

    ret

PrintNoSolution:
    lea rsi, [rel NoSolution]
    mov rdx, NoSolutionLen
    call Print

    ret

Print: ; (rsi: address of string, rdx: length)
    mov rax, 1 ; syscall number for sys_write
    mov rdi, 1 ; file descriptor 1 is stdout (aka write to the terminal (usually))
    syscall
    ret