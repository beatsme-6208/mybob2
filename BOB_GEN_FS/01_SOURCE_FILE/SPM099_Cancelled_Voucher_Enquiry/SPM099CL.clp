 START:

             DCL        VAR(&STNUM) TYPE(*DEC) LEN(8 0) VALUE(0)
             DCL        VAR(&STTYP) TYPE(*CHAR) LEN(1) VALUE(' ')

             CALL       PGM(SPM099) PARM(&STNUM &STTYP)

             ENDPGM
