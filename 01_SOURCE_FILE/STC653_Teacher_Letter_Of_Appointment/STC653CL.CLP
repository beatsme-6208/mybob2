/*===================================================================*/
             PGM

             DCL        VAR(&TCHR#) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&EFFDT) TYPE(*DEC) LEN(8 0)

/*===================================================================*/
             CALL       PGM(STC653) PARM(&TCHR# &EFFDT)

 END:        ENDPGM
