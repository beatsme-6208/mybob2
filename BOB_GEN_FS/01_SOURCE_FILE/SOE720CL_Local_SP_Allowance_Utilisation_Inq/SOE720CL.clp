             PGM

             DCL        VAR(&INCST) TYPE(*DEC) LEN(9 0) VALUE(0)
             DCL        VAR(&INQUIRY) TYPE(*CHAR) LEN(1) VALUE('Y')

             CALL       PGM(SOE720) PARM(&INCST &INQUIRY)

             ENDPGM
