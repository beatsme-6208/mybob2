/*===================================================================*/
             PGM

             DCL        VAR(&LCNID)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&MTDEQ) TYPE(*CHAR) LEN(1) VALUE('I')

/*===================================================================*/
 START:
             CALL       PGM(SGM733) PARM(&LCNID &MTDEQ)
/*                                                                   */
 END:        ENDPGM
