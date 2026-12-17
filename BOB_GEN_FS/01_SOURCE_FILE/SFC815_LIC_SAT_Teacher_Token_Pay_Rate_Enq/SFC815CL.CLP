/*===================================================================*/
             PGM

             DCL        VAR(&FPSDT)  TYPE(*DEC)  LEN(8 0)
             DCL        VAR(&FPFRH)  TYPE(*DEC)  LEN(5 2)
             DCL        VAR(&MTDEQ) TYPE(*CHAR) LEN(1) VALUE('I')

/*===================================================================*/
 START:
             CALL       PGM(SFC815) PARM(&FPSDT &FPFRH &MTDEQ)
/*                                                                   */
 END:        ENDPGM
