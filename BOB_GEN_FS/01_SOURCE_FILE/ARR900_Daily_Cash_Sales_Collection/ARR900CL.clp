             PGM
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&INCENT) TYPE(*DEC) LEN(1) VALUE(0)
             DCL        VAR(&INDATE) TYPE(*DEC) LEN(6) VALUE(0)
             DCL        VAR(&INSTR#) TYPE(*DEC) LEN(3) VALUE(0)

             /*                                                     */
             /* Request Date                                        */
             /*                                                     */
             CALL       PGM(ARR900) PARM(&CANCOD &INCENT &INDATE +
                          &INSTR#)

             IF         COND(&CANCOD *EQ 'CANCEL  ') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO

             /*                                                     */
             /* Generate report                                     */
             /*                                                     */

             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('CASH_TO_GL')
             CALL       PGM(SBM003) PARM('ARR899JQ' &INCENT &INDATE +
                          &INSTR#)
             CALL       PGM(MSGJOBQ) PARM('COD/COLLEC')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

 END:        ENDPGM
