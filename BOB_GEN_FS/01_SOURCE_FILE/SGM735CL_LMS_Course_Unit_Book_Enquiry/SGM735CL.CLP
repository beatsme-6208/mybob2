/*===================================================================*/
             PGM

             DCL        VAR(&LBUSM)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&LBMTH)  TYPE(*DEC)  LEN(2 0)
             DCL        VAR(&MTDEQ) TYPE(*CHAR) LEN(1) VALUE('I')

/*===================================================================*/
 START:
             CALL       PGM(SGM735) PARM(&LBUSM &LBMTH &MTDEQ)
/*                                                                   */
 END:        ENDPGM
