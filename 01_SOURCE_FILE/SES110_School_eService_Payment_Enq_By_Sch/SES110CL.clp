/*  Date     Name     Description                                    */
/*===================================================================*/
             PGM
             DCL        VAR(&STRDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ENDDT) TYPE(*DEC) LEN(8 0)


    /**/
             CALL       PGM(SES110) PARM(&STRDT &ENDDT)

 ENDALL:     ENDPGM
