/*===================================================================*/
             PGM

             DCL        VAR(&TCHR#) TYPE(*DEC) LEN(5 0) VALUE(0)
             DCL        VAR(&EFFDT) TYPE(*DEC) LEN(8 0) VALUE(0)
             DCL        VAR(&FLG) TYPE(*CHAR) LEN(1) VALUE('I')
/*===================================================================*/
             CALL       PGM(STC654) PARM(&TCHR# &EFFDT &FLG)

 END:        ENDPGM
