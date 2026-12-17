/*===================================================================*/
             PGM

             DCL        VAR(&TCHR#) TYPE(*DEC)  LEN(5) VALUE(0)
             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1) VALUE(' ')

             CALL       PGM(STC580) PARM(&TCHR# &FLAG)

 END:        ENDPGM
