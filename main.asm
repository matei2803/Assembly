    DOSSEG
    .MODEL SMALL
    .STACK 32
    .DATA
encoded     DB  80 DUP(0)
temp        DB  '0x', 160 DUP(0)
fileHandler DW  ?
filename    DB  'in/in.txt', 0          ; Trebuie sa existe acest fisier 'in/in.txt'!
outfile     DB  'out/out.txt', 0        ; Trebuie sa existe acest director 'out'!
message     DB  80 DUP(0)
messageCR   DB  80 DUP(0)
msglen      DW  ?
padding     DW  0
iterations  DW  0 
x           DW  ?
x0          DW  ?
a           DW  0
b           DW  0
prenume     DB  'Dragos', 0
nume        DB  'Ioana', 0
ora         DW  0
minutul     DW  0
secunda     DB  0
sutime      DB  0
    .CODE
START:
    MOV     AX, @DATA
    MOV     DS, AX

    CALL    FILE_INPUT                  ; NU MODIFICATI!
    
    CALL    GENERATE_AB

    CALL    SEED                        ; TODO - Trebuie implementata

    CALL    ENCRYPT                     ; TODO - Trebuie implementata
    
    CALL    ENCODE                      ; TODO - Trebuie implementata
    
                                        ; Mai jos se regaseste partea de
                                        ; afisare pe baza valorilor care se
                                        ; afla in variabilele x0, a, b, respectiv
                                        ; in sirurile message si encoded.
                                        ; NU MODIFICATI!
    MOV     AH, 3CH                     ; BIOS Int - Open file
    MOV     CX, 0
    MOV     AL, 1                       ; AL - Access mode ( Write - 1 )
    MOV     DX, OFFSET outfile          ; DX - Filename
    INT     21H
    MOV     [fileHandler], AX           ; Return: AX - file handler or error code

    CALL    WRITE                       ; NU MODIFICATI!

    MOV     AH, 4CH                     ; Bios Int - Terminate with return code
    MOV     AL, 0                       ; AL - Return code
    INT     21H
FILE_INPUT:
    MOV     AH, 3DH                     ; BIOS Int - Open file
    MOV     AL, 0                       ; AL - Access mode ( Read - 0 )
    MOV     DX, OFFSET fileName         ; DX - Filename
    INT     21H
    MOV     [fileHandler], AX           ; Return: AX - file handler or error code

    MOV     AH, 3FH                     ; BIOD Int - Read from file or device
    MOV     BX, [fileHandler]           ; BX - File handler
    MOV     CX, 80                      ; CX - Number of bytes to read
    MOV     DX, OFFSET message          ; DX - Data buffer
    INT     21H
    MOV     [msglen], AX                ; Return: AX - number of read bytes

    MOV     AH, 3EH                     ; BIOS Int - Close file
    MOV     BX, [fileHandler]           ; BX - File handler
    INT     21H

    RET

GENERATE_AB:
    SUMA_PRENUME:
    MOV SI, OFFSET prenume
    MOV AX, 0
    SUMA1:
    MOV DX, 0
    MOV DL, [SI]
    ADD AX, DX
    MOV DX, 0
    MOV BL, 255
    DIV BX
    MOV AX, DX

    INC SI
    MOV CL, [SI]
    CMP CL, 0
    JNE SUMA1

    MOV [a], AX
    
    
    SUMA_NUME:
    MOV SI, OFFSET nume
    MOV AX, 0
    SUMA2:
    MOV DX, 0
    MOV DL, [SI]
    ADD AX, DX
    MOV DX, 0
    MOV BL, 255
    DIV BX
    MOV AX, DX

    INC SI
    MOV CL, [SI]
    CMP CL, 0
    JNE SUMA2

    MOV [b], AX

    RET

SEED:
    MOV DX, 0
    MOV CX, 0
    MOV AH, 2CH
    INT 21H
    MOV AX, 0
;SEED:
    MOV CH, 0CH         ;HARDCODARE
    MOV CL, 0CH
    MOV DH, 38H
    MOV DL, 30H
    MOV AX, 0

    MOV [secunda], DH
    MOV [sutime], DL
   
    MOV AL, CH
    MOV BX, 60
    MUL BX
    MOV BX, 255
    DIV BX
    MOV AX, DX
    MOV BX, 60
    MUL BX
    MOV BX, 255
    DIV BX
    MOV [ora], DX

    MOV AX, 0
    MOV AL, CL
    MOV BX, 60
    MUL BX
    MOV BX, 255
    DIV BX
    MOV [minutul], DX

    ;CH*3600+ CL*60 + DH) *100 +DL MOD 255
    MOV BX, 0
    MOV AX, 0
    ADD AX, [ora]
    ADD AX, [minutul]
    MOV DX, 0
    MOV BX, 255
    DIV BX
    MOV BX, 0
    MOV BL, [secunda]
    MOV AX, DX
    ADD AX, BX
    MOV DX, 0
    MOV BX, 255
    DIV BX

    MOV AX, 0
    MOV AX, DX
    MOV BX, 100
    MUL BX
    MOV BX, 255
    DIV BX
    MOV [x0], DX

    MOV DX, 0
    MOV AX, 0
    MOV AX, [x0]
    MOV BX, 0
    MOV BL, [sutime]
    ADD AX, BX
    MOV DX, 0
    MOV BX, 255
    DIV BX
    MOV [x0], DX


                                        ; TODO1: Completati subrutina SEED
                                        ; astfel incat la final sa fie salvat
                                        ; in variabila 'x' si 'x0' continutul 
                                        ; termenului initial
    RET
ENCRYPT:
    MOV CX, [msglen]
    MOV SI, OFFSET message
    MOV DI, OFFSET messageCR
    MOV BX, 0
    MOV AX, 0
    ;MOV [x0], 21
    ;MOV [a], 98
    ;MOV [b], 233         ;HARDCODARE
    FORS:
        MOV BL, [SI]
        MOV [DI], BL
        INC SI
        INC DI
        LOOP FORS
    MOV SI, OFFSET message
    MOV DI, OFFSET messageCR
    MOV CX, [msglen]
    SUB CX, 1
    MOV message, 0
   ; MOV [x0], 15H
    MOV AX, [x0]
    MOV [x], AX
    CALL RAND 
    FOR:
        MOV AX, [a]
        MOV BX, [x]
        MUL BX
        MOV BX, 255
        DIV BX
        MOV [x], DX
        MOV AX, [x]
        MOV BX, [b]
        ADD AX, BX
        MOV DX, 0
        MOV BX, 255
        DIV BX
        MOV [x], DX
        INC SI
        INC DI
        CALL RAND
       

    LOOP FOR

                                            ; TODO3: Completati subrutina ENCRYPT
                                            ; astfel incat in cadrul buclei sa fie
                                            ; XOR-at elementul curent din sirul de
                                            ; intrare cu termenul corespunzator din
                                            ; sirul generat, iar mai apoi sa fie generat
                                            ; si termenul urmator
    RET
RAND:
    MOV AX, [x]
    MOV BX, 0
    MOV BL, [DI]
    XOR BX, AX
    MOV [SI], BX
                                            ; TODO2: Completati subrutina RAND, astfel incat
                                            ; in cadrul acesteia va fi calculat termenul
                                            ; de rang n pe baza coeficientilor a, b si a 
                                            ; termenului de rang inferior (n-1) si salvat
                                            ; in cadrul variabilei 'x'

    RET
ENCODE:
                                            ; TODO4: Completati subrutina ENCODE, astfel incat
                                            ; in cadrul acesteia va fi realizata codificarea
                                            ; sirului criptat pe baza alfabetului COD64 mentionat
                                            ; in enuntul problemei si rezultatul va fi stocat
                                            ; in cadrul variabilei encoded
    RET
WRITE_HEX:
    MOV     DI, OFFSET temp + 2
    XOR     DX, DX
DUMP:
    MOV     DL, [SI]
    PUSH    CX
    MOV     CL, 4

    ROR     DX, CL
    
    CMP     DL, 0ah
    JB      print_digit1

    ADD     DL, 37h
    MOV     byte ptr [DI], DL
    JMP     next_digit

print_digit1:  
    OR      DL, 30h
    MOV     byte ptr [DI] ,DL
next_digit:
    INC     DI
    MOV     CL, 12
    SHR     DX, CL
    CMP     DL, 0ah
    JB      print_digit2

    ADD     DL, 37h
    MOV     byte ptr [DI], DL
    JMP     AGAIN

print_digit2:    
    OR      DL, 30h
    MOV     byte ptr [DI], DL
AGAIN:
    INC     DI
    INC     SI
    POP     CX
    LOOP    dump
    
    MOV     byte ptr [DI], 10
    RET
WRITE:
    MOV     SI, OFFSET x0
    MOV     CX, 1
    CALL    WRITE_HEX
    MOV     AH, 40h
    MOV     BX, [fileHandler]
    MOV     DX, OFFSET temp
    MOV     CX, 5
    INT     21h

    MOV     SI, OFFSET a
    MOV     CX, 1
    CALL    WRITE_HEX
    MOV     AH, 40h
    MOV     BX, [fileHandler]
    MOV     DX, OFFSET temp
    MOV     CX, 5
    INT     21H

    MOV     SI, OFFSET b
    MOV     CX, 1
    CALL    WRITE_HEX
    MOV     AH, 40h
    MOV     BX, [fileHandler]
    MOV     DX, OFFSET temp
    MOV     CX, 5
    INT     21H

    MOV     SI, OFFSET x
    MOV     CX, 1
    CALL    WRITE_HEX    
    MOV     AH, 40h
    MOV     BX, [fileHandler]
    MOV     DX, OFFSET temp
    MOV     CX, 5
    INT     21H

    MOV     SI, OFFSET message
    MOV     CX, [msglen]
    CALL    WRITE_HEX
    MOV     AH, 40h
    MOV     BX, [fileHandler]
    MOV     DX, OFFSET temp
    MOV     CX, [msglen]
    ADD     CX, [msglen]
    ADD     CX, 3
    INT     21h

    MOV     AX, [iterations]
    MOV     BX, 4
    MUL     BX
    MOV     CX, AX
    MOV     AH, 40h
    MOV     BX, [fileHandler]
    MOV     DX, OFFSET encoded
    INT     21H

    MOV     AH, 3EH                     ; BIOS Int - Close file
    MOV     BX, [fileHandler]           ; BX - File handler
    INT     21H
    RET
    END START