/*********************************************************************/
/** Modified On  : 23/03/1999                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to display dates in dd/mm/yyyy format            **/
/*********************************************************************/
/** Modified On  : 18/05/2006                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to remove member of LIMITS when F1 is pressed    **/
/*********************************************************************/

             /* CHECK RECONCILIATION PRINT OUT */
             PGM
             DCLF       FILE(CHQ002FM) RCDFMT(SCRN1)
             DCL        VAR(&SELNAM) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             DCL        VAR(&ERR1) TYPE(*CHAR) LEN(60) VALUE('Please +
                          enter a valid option.')

             DCL        VAR(&SYSDAT) TYPE(*DEC) LEN(8 0)
             CALL       PGM(DATE10) PARM(&SYSDAT)

             CALL       PGM(MENU13) PARM(&CTLCTR &CTLSCR)

             CHGVAR     VAR(&SELNAM) VALUE('      Select Companies +
                          for Printing Outstanding Checks      ')
             CALL       PGM(GL0026) PARM(&SELNAM &CANCOD)

             IF         COND(&CANCOD *EQ 'CANCEL') THEN(GOTO +
                          CMDLBL(END))
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('LIMITS  ' &MBR)
             OVRDBF     FILE(LIMITS) MBR(&MBR) SECURE(*YES)
             CALL       PGM(CHQ005) /*  WRITE LIMITS REC  */

 TAG01:      SNDRCVF    RCDFMT(SCRN1)
             CHGVAR     VAR(&IN20) VALUE('0')
             CHGVAR     VAR(&ERROR) VALUE(' ')

/**          IF         COND(&IN91 *EQ '1') THEN(GOTO CMDLBL(END))**/
             IF         COND(&IN91 *EQ '1') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('LIMITS  ' &MBR)
             GOTO       CMDLBL(END)
             ENDDO

             IF         COND((&SEL *NE '1') *AND (&SEL *NE '2') *AND +
                          (&SEL *NE '3')) THEN(DO)
             CHGVAR     VAR(&IN20) VALUE('1')
             CHGVAR     VAR(&ERROR) VALUE(&ERR1)
             GOTO       CMDLBL(TAG01)
             ENDDO

             IF         COND(&IN92 *EQ '0') THEN(GOTO CMDLBL(TAG01))

             DLTOVR     FILE(*ALL)
             CALL       PGM(SBM002) PARM('CHQ002JQ' &SEL &MBR)
             CALL       PGM(MSGJOBQ) PARM('CHQ002JQ')

END:         ENDPGM
