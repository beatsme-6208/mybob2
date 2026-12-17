/*===================================================================*/
             PGM

             DCL        VAR(&INCDE) TYPE(*DEC) LEN(2) VALUE(0)
             DCL        VAR(&ENQMTD) TYPE(*CHAR) LEN(1) VALUE('I')
/*                                                                   */

             CALL       PGM(SST612) PARM(&INCDE &ENQMTD)

 END:        ENDPGM
