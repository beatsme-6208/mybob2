/*===================================================================*/
             PGM

             DCL        VAR(&GUSNM)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&MTDEQ) TYPE(*CHAR) LEN(1) VALUE('I')

/*===================================================================*/
 START:
             CALL       PGM(SGM638) PARM(&GUSNM &MTDEQ)
/*                                                                   */
 END:        ENDPGM
