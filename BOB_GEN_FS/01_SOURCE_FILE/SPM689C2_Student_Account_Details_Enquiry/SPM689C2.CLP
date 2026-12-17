 START:

             DCL        VAR(&STNUM) TYPE(*DEC) LEN(8)
             DCL        VAR(&STTYP) TYPE(*CHAR) LEN(1)

             CALL       PGM(SPM689CL) PARM(&STNUM &STTYP)

             ENDPGM
