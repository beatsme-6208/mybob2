/*===================================================================*/
/*  Date     Name     Description                                    */
/*===================================================================*/
 START:      PGM        PARM(&RFYMC &RTYMC &MBR1)

             DCL        VAR(&RFYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&RFYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&RTYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&RTYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&STRDTE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ENDDTE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STRDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&ENDDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(100)


             DCL        VAR(&MBR1)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&RUNQ)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS)  TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(80)

             DCL        VAR(&MAILYN) TYPE(*CHAR) LEN(1)

  /*Setup for Email */

             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&DOC) TYPE(*CHAR) LEN(88)
             DCL        VAR(&DOC1) TYPE(*CHAR) LEN(88)

             DCL        VAR(&XDOCM1) TYPE(*CHAR) LEN(88)
             DCL        VAR(&XDOCMT) TYPE(*CHAR) LEN(88)
             DCL        VAR(&OPT#) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&OPT1#) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&TYP) TYPE(*CHAR) LEN(3)

             DCL        VAR(&MSGTAR) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTTAR) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTTYP) TYPE(*CHAR) LEN(3) VALUE('CSV')

             DCL        VAR(&FTYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FNAM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MSGFIL) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTFIL) TYPE(*CHAR) LEN(100)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(80)
             DCL        VAR(&EMAIL) TYPE(*CHAR) LEN(80)
             DCL        VAR(&MSGTX1) TYPE(*CHAR) LEN(250)
             DCL        VAR(&MSGTX2) TYPE(*CHAR) LEN(250)

/* FINALLY SUBMIT THE AUDIT FILE CREATION PROCESS */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSCN' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKSCNL2' 'WRKSCN' &MBR1)
             CALL       PGM(ADDMBR) PARM('WORKF999' &MBR1)

             OVRDBF     FILE(WRKDBT) MBR(&MBR1)
             OVRDBF     FILE(WRKSCN) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKSCNL2) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDLC)   MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDPT)   MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WORKF999) MBR(&MBR1) SHARE(*YES)
/*                                                                   */

             CHGVAR     VAR(&RFYM) VALUE(&RFYMC)
             CHGVAR     VAR(&RTYM) VALUE(&RTYMC)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&STRDTE) VALUE((&RFYM * 100) + 01)
             CHGVAR     VAR(&ENDDTE) VALUE((&RTYM * 100) + 31)
             CHGVAR     VAR(&STRDTC) VALUE(&STRDTE)
             CHGVAR     VAR(&ENDDTC) VALUE(&ENDDTE)

    /**/
             CHGVAR     VAR(&SELCON) VALUE('(SCLASD *LT (' || +
                          &ENDDTC || ')) *AND (SCLAED *GT (' || +
                          &STRDTC || '))')
 /*                                                                 */
             OVRDBF     FILE(SGMCLS) SHARE(*YES)
             OPNQRYF    FILE((SGMCLS)) QRYSLT(&SELCON) +
                          MAPFLD((SCLASD 'SGMCLS/SCLASD'))

 /*                                                                 */
 /* Extract Class master recs into WRKDBT (Read WRKDLC,WRKDPT)       */
             CLRPFM     FILE(WRKDBT) MBR(&MBR1)
             CLRPFM     FILE(WRKSCN) MBR(&MBR1)
             CALL       PGM(SRM538) PARM(&RFYM &RTYM )

             CLOF       OPNID(SGMCLS)

 /*                                                                 */
 /* If user request download data                                   */
 /*                                                                 */
             CALL       PGM(SGM670) PARM(&MAILYN)
/*                                                                   */
             IF         COND(&MAILYN *NE 'Y') THEN(GOTO +
                          CMDLBL(END))
/*                                                                   */
             CALL       PGM(SRM539) PARM(&RFYMC &RTYMC &TITLE)
 /*For creatinf CSV file, and send by email */

             CALL       PGM(ADDMBR) PARM('SGPOST1'  &MBR1)
             OVRDBF     FILE(SGPOST1) MBR(&MBR1)

             CHGVAR     VAR(&FTYP) VALUE('CSV')
             CALL       PGM(DEV584) PARM(&TITLE &FTYP &MBR1 &EMAIL +
                          &MSGTX1 &MSGTX2)

             CHGVAR     VAR(&TYP) VALUE('MSG')
             CHGVAR     VAR(&OPT1#) VALUE(36)
             CHGVAR     VAR(&FNAM)  VALUE(&MBR1)
             CALL       PGM(DEV568) PARM(&FNAM &TYP &DOC &OPT1#)

             CHGVAR     VAR(&XDOCM1) VALUE(&XDOCM1 |< &DOC)

             CPYTOIMPF  FROMFILE(SGPOST1 &MBR1) TOSTMF(&XDOCM1) +
                          MBROPT(*ADD) RCDDLM(*CRLF) DTAFMT(*FIXED)

             MONMSG     MSGID(CPF2817) EXEC(GOTO CMDLBL(END))


/*    Set up the attach file for email                               */

             CHGVAR     VAR(&OPT#) VALUE(37)
             CHGVAR     VAR(&TYP) VALUE('CSV')
             CALL       PGM(DEV568) PARM(&FNAM &TYP &DOC1 &OPT#)

             CHGVAR     VAR(&XDOCMT) VALUE(&XDOCMT |< &DOC1)


             CPYTOIMPF  FROMFILE(WORKF999 &MBR1) TOSTMF(&XDOCMT) +
                          MBROPT(*ADD) STMFCODPAG(*PCASCII) +
                          RCDDLM(*LF) STRDLM(*NONE) FLDDLM(X'05') +
                          DECPNT(*PERIOD)
             MONMSG     MSGID(CPF2817)

             MONMSG     MSGID(CPF2817) EXEC(GOTO CMDLBL(END))


             /**********************************/
             /** to ftp files to email server **/
             /**********************************/

             CHGVAR     VAR(&CTLQS) VALUE(0200)
             CHGVAR     VAR(&CTLQAL) VALUE(' ')
             CALL       PGM(MENU55) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&MSGTAR) VALUE(&CTLQAL)

             CHGVAR     VAR(&CTLQS) VALUE(0214)
             CHGVAR     VAR(&CTLQAL) VALUE(' ')
             CALL       PGM(MENU55) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&ATTTAR) VALUE(&CTLQAL)

             CHGVAR     VAR(&MSGFIL) VALUE(&XDOCM1)
             CHGVAR     VAR(&ATTFIL) VALUE(&XDOCMT)


             CALL       PGM(SMLFTPC1) PARM(&MSGFIL &MSGTAR &ATTTYP +
                          &ATTFIL &ATTTAR)


 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKSCNL2' &MBR1)
             CALL       ZAPMBR ('WRKSCN' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)
             CALL       ZAPMBR ('SGPOST1' &MBR1)
             CALL       ZAPMBR ('WORKF999' &MBR1)

             ENDPGM
