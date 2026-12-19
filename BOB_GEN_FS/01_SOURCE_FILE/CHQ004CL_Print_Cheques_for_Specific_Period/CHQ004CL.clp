/*********************************************************************/
/** Modified On  : 23/03/1999                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to display/input dates in dd/mm/yyyy format;     **/
/**              : to validate year range                           **/
/*********************************************************************/
/** Modified On  : 18/05/2006                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to remove member of LIMITS when F1 is pressed    **/
/*********************************************************************/

             /* PRINT UNRECONCILED CHECKS BY PERIOD */
             PGM

             DCLF       FILE(CHQ004FM)

             DCL        VAR(&ERRYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&LDA) TYPE(*CHAR) LEN(13)
             DCL        VAR(&INDATE) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&INFORM) TYPE(*CHAR) LEN(3)
             DCL        VAR(&OTFORM) TYPE(*CHAR) LEN(3)
             DCL        VAR(&OTDATE) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRMDAT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TODAT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRADAT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TOADAT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&OTCENT) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&FRACEN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TOACEN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DATE1) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&DATE2) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&DATE3) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&DATE4) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&DATE5) TYPE(*CHAR) LEN(7)
             DCL        VAR(&DATE6) TYPE(*CHAR) LEN(7)
             DCL        VAR(&SELNAM) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&BLANK) TYPE(*CHAR) LEN(60) +
                          VALUE('                                     -
                      ')
             DCL        VAR(&ERR1) TYPE(*CHAR) LEN(60) VALUE('  The +
                          Date that you entered in is invalid.')
             DCL        VAR(&ERR2) TYPE(*CHAR) LEN(60) VALUE(' The +
                          Date for the second period cannot be +
                          before the first.')
             DCL        VAR(&ERR3) TYPE(*CHAR) LEN(60) VALUE('Please +
                          enter a valid option.')

             DCL        VAR(&XRMCEN) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&XRMDAT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&XOCEN) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&XODAT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&XERROR) TYPE(*CHAR) LEN(1)
             DCL        VAR(&ERRMSG) TYPE(*CHAR) LEN(34)

             DCL        VAR(&SYSDAT) TYPE(*DEC) LEN(8 0)
             CALL       PGM(DATE10) PARM(&SYSDAT)

             CALL       PGM(MENU13) PARM(&CTLCTR &CTLSCR)
             /***************************************************/
             CHGVAR     VAR(&SELNAM) VALUE('  Select Companies for +
                          Printing Checks by Specific Period   ')
             CALL       PGM(GL0026) PARM(&SELNAM &CANCOD)
             IF         COND(&CANCOD *EQ 'CANCEL') THEN(GOTO +
                          CMDLBL(END))
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('LIMITS  ' &MBR)
             OVRDBF     FILE(LIMITS) MBR(&MBR) SECURE(*YES)
             CALL       PGM(CHQ005) /*  WRITE LIMITS REC  */

 SCR1:       SNDRCVF    RCDFMT(SCRN1)
             CHGVAR     VAR(&IN20) VALUE('0')
             CHGVAR     VAR(&IN21) VALUE('0')
             CHGVAR     VAR(&IN22) VALUE('0')
             CHGVAR     VAR(&ERROR) VALUE(&BLANK)

/**          IF         COND(&IN91 *EQ '1') THEN(GOTO CMDLBL(END))**/
             IF         COND(&IN91 *EQ '1') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('LIMITS  ' &MBR)
             GOTO       CMDLBL(END)
             ENDDO

             CHGVAR     VAR(&XRMCEN) VALUE(0)
             CHGVAR     VAR(&FRMDAT) VALUE(0)
             CALL       PGM(DAT505) PARM(&XRMCEN &FRMDAT &XRMDAT)

             CHGVAR     VAR(&INDATE) VALUE(&FRMDAT)
             CHGVAR     VAR(&INFORM) VALUE('SYS')
             CHGVAR     VAR(&OTFORM) VALUE('MDY')
             CALL       PGM(DATCHG) PARM(&INDATE &INFORM &OTFORM +
                          &OTDATE &OTCENT)
             CHGVAR     VAR(&DATE3) VALUE(&OTDATE)
             CALL       PGM(IDATE) PARM(&DATE3 &ERRYN)
             IF         COND(&ERRYN *EQ 'Y') THEN(DO)
             CHGVAR     VAR(&IN20) VALUE('1')
             CHGVAR     VAR(&ERROR) VALUE(&ERR1)
             GOTO       CMDLBL(SCR1)
             ENDDO

             /** to validate year range **/
             CALL       PGM(DAT506) PARM(&XRMDAT &XERROR &ERRMSG)
             IF         COND(&XERROR *EQ 'Y') THEN(DO)
             CHGVAR     VAR(&IN20) VALUE('1')
             CHGVAR     VAR(&ERROR) VALUE(&ERRMSG)
             GOTO       CMDLBL(SCR1)
             ENDDO

             /**************************************************/
/*           IF         (&TODAT *EQ 0) THEN(CHGVAR &TODAT &FRMDAT)*/
             IF         COND(&XODAT *EQ 0) THEN(CHGVAR VAR(&XODAT) +
                          VALUE(&XRMDAT))

             CHGVAR     VAR(&XOCEN) VALUE(0)
             CHGVAR     VAR(&TODAT) VALUE(0)
             CALL       PGM(DAT505) PARM(&XOCEN &TODAT &XODAT)

             CHGVAR     VAR(&INDATE) VALUE(&TODAT)
             CHGVAR     VAR(&INFORM) VALUE('SYS')
             CHGVAR     VAR(&OTFORM) VALUE('MDY')
             CALL       PGM(DATCHG) PARM(&INDATE &INFORM &OTFORM +
                          &OTDATE &OTCENT)
             CHGVAR     VAR(&DATE4) VALUE(&OTDATE)
             CALL       PGM(IDATE) PARM(&DATE4 &ERRYN)
             IF         COND(&ERRYN *EQ 'Y') THEN(DO)
             CHGVAR     VAR(&IN21) VALUE('1')
             CHGVAR     VAR(&ERROR) VALUE(&ERR1)
             GOTO       CMDLBL(SCR1)
             ENDDO

             /** to validate year range **/
             CALL       PGM(DAT506) PARM(&XODAT &XERROR &ERRMSG)
             IF         COND(&XERROR *EQ 'Y') THEN(DO)
             CHGVAR     VAR(&IN21) VALUE('1')
             CHGVAR     VAR(&ERROR) VALUE(&ERRMSG)
             GOTO       CMDLBL(SCR1)
             ENDDO

             /**************************************************/
             CHGVAR     VAR(&INDATE) VALUE(&FRMDAT)
             CHGVAR     VAR(&INFORM) VALUE('SYS')
             CHGVAR     VAR(&OTFORM) VALUE('YMD')
             CALL       PGM(DATCHG) PARM(&INDATE &INFORM &OTFORM +
                          &OTDATE &OTCENT)
             CHGVAR     VAR(&FRADAT) VALUE(&OTDATE)
             CHGVAR     VAR(&FRACEN) VALUE(&OTCENT)
             CHGVAR     VAR(&DATE5) VALUE(&FRACEN *CAT &FRADAT)
             CHGVAR     VAR(&DATE1) VALUE(&DATE5)
             MONMSG     MSGID(MCH1210)

             CHGVAR     VAR(&INDATE) VALUE(&TODAT)
             CHGVAR     VAR(&INFORM) VALUE('SYS')
             CHGVAR     VAR(&OTFORM) VALUE('YMD')
             CALL       PGM(DATCHG) PARM(&INDATE &INFORM &OTFORM +
                          &OTDATE &OTCENT)
             CHGVAR     VAR(&TOADAT) VALUE(&OTDATE)
             CHGVAR     VAR(&TOACEN) VALUE(&OTCENT)
             CHGVAR     VAR(&DATE6) VALUE(&TOACEN *CAT &TOADAT)
             CHGVAR     VAR(&DATE2) VALUE(&DATE6)
             MONMSG     MSGID(MCH1210)

             IF         COND(&DATE2 *LT &DATE1) THEN(DO)
             CHGVAR     VAR(&ERROR) VALUE(&ERR2)
             CHGVAR     VAR(&IN20) VALUE('1')
             CHGVAR     VAR(&IN21) VALUE('1')
             GOTO       CMDLBL(SCR1)
             ENDDO
             /**************************************************/
             IF         COND((&SEL *NE '1') *AND (&SEL *NE '2') *AND +
                          (&SEL *NE '3')) THEN(DO)
             CHGVAR     VAR(&ERROR) VALUE(&ERR3)
             CHGVAR     VAR(&IN22) VALUE('1')
             GOTO       CMDLBL(SCR1)
             ENDDO

             IF         COND(&IN92 *EQ '0') THEN(GOTO CMDLBL(SCR1))

             /**************************************************/
             DLTOVR     FILE(*ALL)
             CHGVAR     VAR(%SST(&LDA 1 6)) VALUE(&FRMDAT)
             CHGVAR     VAR(%SST(&LDA 7 6)) VALUE(&TODAT)
             CHGVAR     VAR(%SST(&LDA 13 1)) VALUE(&SEL)
             CHGDTAARA  DTAARA(*LDA (1 13)) VALUE(&LDA)
             CALL       PGM(SBM001) PARM('CHQ004JQ' &MBR)
             CALL       PGM(MSGJOBQ) PARM('CHQ004JQ')
 END:        ENDPGM
