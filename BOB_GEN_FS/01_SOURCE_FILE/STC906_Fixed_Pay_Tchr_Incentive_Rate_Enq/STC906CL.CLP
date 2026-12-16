/*===================================================================*/
             PGM

             DCL        VAR(&TFFYM)  TYPE(*DEC)  LEN(6 0)
             DCL        VAR(&TFFRH)  TYPE(*DEC)  LEN(5 2)
             DCL        VAR(&MTDEQ) TYPE(*CHAR) LEN(1) VALUE('I')

/*===================================================================*/
 START:
             CALL       PGM(STC906) PARM(&TFFYM &TFFRH &MTDEQ)
/*                                                                   */
 END:        ENDPGM
