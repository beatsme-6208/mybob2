/* Date     Name    Description                                      */
/*===================================================================*/
             PGM

             DCL        VAR(&BATCH) TYPE(*DEC) LEN(8 0) VALUE(99999999)

             CALL       PGM(SXM558) PARM(&BATCH)

 END:        ENDPGM
