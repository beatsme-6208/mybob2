/*===================================================================*/
             PGM

             DCL        VAR(&TPSDT)  TYPE(*DEC)  LEN(8 0)
             DCL        VAR(&TPFRH)  TYPE(*DEC)  LEN(5 2)
             DCL        VAR(&MTDEQ) TYPE(*CHAR) LEN(1) VALUE('I')

/*===================================================================*/
 START:
             CALL       PGM(STC894) PARM(&TPSDT &TPFRH &MTDEQ)
/*                                                                   */
 END:        ENDPGM
