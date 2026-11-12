section .data

    ; Sudokuboard found in rdi or r14. TODO
    posselem dw 0x1FF           ; Have the possible elements in a bitmask 0000-0001-1111-1111
    solution_is_possible db 0   ; 1 means true, 0 means false

    ; r12 = row number
    ; r13 = column bumber
    ; r14 = sudoku pointer

section .text 
    global SolveSudoku
    global posselem
    global SetValue
    extern Branch
    extern Backtrack
    
    extern DebugPrintLocation
    extern DebugPrintNumberInRCX

    global CalculatePossibilities

SolveSudoku:
    mov r14, rdi ; move the sudoku pointer into r14

    RestartSearching:
    mov byte [rel solution_is_possible], 0
    mov r12, 0                      ; Restart at row 0
    call DebugPrintLocation

    traverse_row:
        mov r13, 0                  ; r13 = column number

        traverse_column:
            call GetCellNumber      ; rax contains the cell number

            mov al, [r14 + rax]     ; Retrieve the cell value
            cmp al, 0               ; Is this cell empty?
            jne NonEmptyCellSkip    ; Non-empty means already solved.

            call SolveCell

            NonEmptyCellSkip: 
            inc r13
            cmp r13, 9
            jb traverse_column
    
        inc r12
        cmp r12, 9
        jb traverse_row

        cmp byte [rel solution_is_possible], 1
        je RestartSearching

        ; if no propress we are either done or we need to branch

        ; traverse until empty cell is found
        mov r12, 0 
        traverse_row_branch:
            mov r13, 0
            traverse_column_branch:
                call GetCellNumber
                mov al, [r14 + rax]     ; Retrieve the cell value
                cmp al, 0               ; cell == empty -> branch
                jne NonEmptyCellSkipBranch

                call Branch 
                ; if we come back it was a bad choice
                ; TODO: should we choose again? or continue? 
                ; how will we remember the choice if we restart?
                call DebugPrintLocation
                
                jmp RestartSearching

                NonEmptyCellSkipBranch: 
                inc r13
                cmp r13, 9
                jb traverse_column_branch
            
            inc r12
            cmp r12, 9
            jb traverse_row_branch

    ret


    GetCellNumber:
        mov rax, r12            ; get the row number
        imul rax, 9             ; time by 9 to move in the array
        add rax, r13            ; plus by column

        ret


    GetMiniboxNumber:
        mov r8, 3

        ; Group rows by 3
        mov rax, r12
        mov rdx, 0
        div r8                  ; RAX = row / 3

        imul rax, 3            
        mov r9, rax

        ; Group columns by 3
        mov rax, r13
        mov rdx, 0
        div r8                  ; RAX = column / 3

        add rax, r9             ; Combine row and column groups

        ret

    SolveCell:
        call CalculatePossibilities

        ; count numbers of possibilities
        movzx rax, word [rel posselem]
        popcnt rax, rax

        cmp rax, 1
        je SetValue
        
        cmp rax, 0
        je NoPossibilities



        ret


        SetValue:
            movzx rax, word [rel posselem]
            bsf rcx, rax                    ; RCX = index of lowest set bit (0–8)
            inc rcx                         ; increase because sudoku go from 1-9

                push rax
                push rcx
                call DebugPrintNumberInRCX
                pop rcx
                pop rax
            
            call GetCellNumber
            mov [r14 + rax], cl
            
            mov byte [rel solution_is_possible], 1  ; We filled a cell!
            ret

        NoPossibilities:

            ; todo
            ; this is an illigal path and can't lead to a solution
            ; we should backtrack

            ret


    ClearPossibilities:
        ; the reference code used individual bytes they set to 0 for each possibility
        ; Here the bit mask is just reset to 0000-0001-1111-1111
        mov word [rel posselem], 0x1FF
        ret

    EliminateRegionalPossibilities:
        ; r8 = minibox number
        ; r9 = minibox row
        ; r10 = minibox column
        ; r14 = sudoku pointer

        mov r9, 0   ; minibox row

        traverse_region_row:
            mov r10, 0  ; minibox column

            traverse_region_col:
            call GetCellNumberFromMinibox; minibox cell true index in rax
            
            movzx rax, byte [r14 + rax] ; get value in cell
            
            cmp rax, 0
            je SkipEmptyRegionCell ; if empty -> skip

            ; find the value in the cell, convert to bitmask
            ; then AND with the current availible
            dec rax
            mov rcx, rax
            mov rdx, 1
            shl rdx, cl
            not rdx

            and word [rel posselem], dx

            SkipEmptyRegionCell:
            inc r10
            cmp r10, 3
            jb traverse_region_col     ; jump if below 3

            inc r9
            cmp r9, 3
            jb traverse_region_row     ; jump if below 3

        ret

    GetCellNumberFromMinibox:
        ; Calculate minibox row and column
        mov rax, r8
        mov r11, 3
        mov rdx, 0
        div r11             ; RAX = minibox / 3, RDX = minibox % 3

        ; Calculate the starting index of the minibox
        imul rax, 27        ; Minibox row * 3 rows * 9 cells
        imul rdx, 3         ; Minibox column * 3 cells
        add rax, rdx        ; Index of minibox's top-left cell

        ; Add the local row and column offsets
        mov r11, r9
        imul r11, 9         ; Local row * 9 cells
        add rax, r11
        add rax, r10        ; Add local column

        ret

    EliminateRowPossibilities:
        ; r10 = starting index 
        ; r11 = ending index

        mov r10, r12
        imul r10, 9

        mov r11, r10
        add r11, 9

        traverse_r:

            movzx rax, byte [r14 + r10] ; get value in cell
            
            cmp rax, 0
            je SkipEmptyRowCell

            ; bitmask
            dec rax
            mov rcx, rax
            mov rdx, 1
            shl rdx, cl
            not rdx

            and word [rel posselem], dx

            SkipEmptyRowCell:

            inc r10
            cmp r10, r11
            jb traverse_r
    ret

    EliminateColumnPossibilities:
        ; r10 = starting index 
        ; r11 = ending index

        mov r10, r13

        mov r11, r10
        add r11, 81

        traverse_c:

            movzx rax, byte [r14 + r10] ; get value in cell
            
            cmp rax, 0
            je SkipEmptyColumnCell

            ; bitmask
            dec rax
            mov rcx, rax
            mov rdx, 1
            shl rdx, cl
            not rdx

            and word [rel posselem], dx

            SkipEmptyColumnCell:

            add r10, 9
            cmp r10, r11
            jb traverse_c
    ret




CalculatePossibilities:
    call GetMiniboxNumber
    mov r8, rax

    call ClearPossibilities
    call EliminateRegionalPossibilities
    call EliminateRowPossibilities
    call EliminateColumnPossibilities
    ret