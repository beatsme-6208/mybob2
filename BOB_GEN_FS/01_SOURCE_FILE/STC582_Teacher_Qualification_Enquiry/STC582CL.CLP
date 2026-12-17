/*===================================================================*/
             PGM

             DCL        VAR(&TCHR#) TYPE(*DEC)  LEN(5) VALUE(0)
             DCL        VAR(&TYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1) VALUE(' ')

             CALL       PGM(STC582) PARM(&TCHR# &TYP &FLAG)

 END:        ENDPGM
