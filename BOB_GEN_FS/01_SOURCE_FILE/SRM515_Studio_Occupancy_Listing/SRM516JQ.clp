/*===================================================================*/
/*  Date     Name     Description                                    */
/* 031011    TAYLH    Check email address exist before send email    */
/*                    Add parameter to indicate user request data    */
/*                    download                                       */
/* 150722    TAYLH    Change work file to bigger one                 */
/* 301224    TAYLH    Temporary stop remove work file SGPOST1       */
/*===================================================================*/
 START:      PGM        PARM(&RPYMC &DAY &REP1 &REP2 &REP3 &DWNYN +
                          &MBR1)

             DCL        VAR(&RPYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&RPYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&DAY)   TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRDTE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ENDDTE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STRDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&ENDDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(100)

             DCL        VAR(&REP1)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP2)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP3)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&DWNYN) TYPE(*CHAR) LEN(1)

             DCL        VAR(&MBR1)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&RUNQ)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS)  TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
   /***      DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)    ***/
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(80)

             DCL        VAR(&MAILYN) TYPE(*CHAR) LEN(1)

  /*Setup for Email */

             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&DOC) TYPE(*CHAR) LEN(88)
             DCL        VAR(&DOC1) TYPE(*CHAR) LEN(88)

             DCL        VAR(&XDOCM1) TYPE(*CHAR) LEN(88)
             DCL        VAR(&XDOCMT) TYPE(*CHAR) LEN(88)
   /***      DCL        VAR(&XDOCMT) TYPE(*CHAR) LEN(94)  ***/
   /***      DCL        VAR(&DOC1) TYPE(*CHAR) LEN(94)    ***/
             DCL        VAR(&OPT#) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&OPT1#) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&TYP) TYPE(*CHAR) LEN(3)
   /***      DCL        VAR(&MSG) TYPE(*CHAR) LEN(80)     ***/
   /***      DCL        VAR(&ATTB) TYPE(*CHAR) LEN(94)    ***/

    /***     DCL        VAR(&MSGSRC) TYPE(*CHAR) LEN(100)   ***/
    /***     DCL        VAR(&ATTSRC) TYPE(*CHAR) LEN(100)   ***/
             DCL        VAR(&MSGTAR) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTTAR) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTTYP) TYPE(*CHAR) LEN(3) VALUE('CSV')

             DCL        VAR(&FTYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FNAM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MSGFIL) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTFIL) TYPE(*CHAR) LEN(100)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(80)
 /** 200722               VALUE('Studio Occupancy Records Extraction')  **/
             DCL        VAR(&EMAIL) TYPE(*CHAR) LEN(80)
             DCL        VAR(&MSGTX1) TYPE(*CHAR) LEN(250)
             DCL        VAR(&MSGTX2) TYPE(*CHAR) LEN(250)

/* FINALLY SUBMIT THE AUDIT FILE CREATION PROCESS */
    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSCN' &MBR1)
/*For Store studio Recs*/
/** 15/7/22  CALL       PGM(ADDMBR) PARM('*CGIRX' &MBR1)         ***/
             CALL       PGM(ADDMBR) PARM('WORKF999' &MBR1)

             OVRDBF     FILE(WRKDBT) MBR(&MBR1)
             OVRDBF     FILE(WRKSCN) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDLC)   MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDPT)   MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WORKF999) MBR(&MBR1) SHARE(*YES)
/** 15/7/22  OVRDBF     FILE(*CGIRX) MBR(&MBR1)                ***/
/*                                                                   */

             CHGVAR     VAR(&RPYM) VALUE(&RPYMC)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&STRDTE) VALUE((&RPYM * 100) + 01)
             CHGVAR     VAR(&ENDDTE) VALUE((&RPYM * 100) + 31)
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
             CALL       PGM(SRM516) PARM(&RPYM &DAY)

             CLOF       OPNID(SGMCLS)

 /*                                                                 */
 /* Print Studio Occupancy by Sch,Day, Studio#, StartTime, Class#   */
             IF         COND(&REP1 = 'X') THEN(DO)
             OPNQRYF    FILE((WRKSCN)) KEYFLD((SCNSTR) (SCNDAY) +
                          (SCNSBS) (SCNCAT) (SCNSTH) (SCNCLN)) +
                          OPNID(WRKSCN1)
             CALL       PGM(SRM517) PARM(&RPYM)
             CLOF       OPNID(WRKSCN1)
             ENDDO
 /*                                                                 */
 /* Print Studio Occupancy by Sch, Studio#, Day, StartTime, Class#   */
             IF         COND(&REP2 = 'X') THEN(DO)
             OPNQRYF    FILE((WRKSCN)) KEYFLD((SCNSTR) (SCNSBS) +
                          (SCNCAT) (SCNDAY) (SCNSTH) (SCNCLN)) +
                          OPNID(WRKSCN2)
             CALL       PGM(SRM518) PARM(&RPYM)
             CLOF       OPNID(WRKSCN2)
             ENDDO

 /*                                                                 */
 /* Print Studio Occupancy by Teacher#, Day, StartTime, Class#      */
 /*                                                                 */
             IF         COND(&REP3 = 'X') THEN(DO)
             OPNQRYF    FILE((WRKSCN)) KEYFLD((SCNTCH) (SCNDAY)  +
                          (SCNSTH) (SCNSTR) (SCNCLN)) +
                          OPNID(WRKSCN3)
             CALL       PGM(SRM519) PARM(&RPYM)
             CLOF       OPNID(WRKSCN3)
             ENDDO
 /*                                                                 */
 /*  Extract studio occupancy rec and email to user                 */
 /*                                                                 */
             IF         COND(&DWNYN *NE 'Y') THEN(GOTO +
                          CMDLBL(END))
 /*                                                                 */
 /*                                                                 */
 /* If user request download data                                   */
 /*                                                                 */
             CALL       PGM(SGM670) PARM(&MAILYN)
/*                                                                   */
             IF         COND(&MAILYN *NE 'Y') THEN(GOTO +
                          CMDLBL(END))
/*                                                                   */
/** 200722   CALL       PGM(SRM506)         **/
             CALL       PGM(SRM506) PARM(&RPYMC &TITLE)
 /*For creatinf CSV file, and send by email */

             CALL       PGM(ADDMBR) PARM('SGPOST1'  &MBR1)
             OVRDBF     FILE(SGPOST1) MBR(&MBR1)

             CHGVAR     VAR(&FTYP) VALUE('CSV')
    /***     CALL       PGM(SRM507) PARM(&MSG &ATTB &MBR1 &MSGTAR +
                          &ATTTAR)                              ***/
             CALL       PGM(DEV584) PARM(&TITLE &FTYP &MBR1 &EMAIL +
                          &MSGTX1 &MSGTX2)

             CHGVAR     VAR(&TYP) VALUE('MSG')
             CHGVAR     VAR(&OPT1#) VALUE(36)
             CHGVAR     VAR(&FNAM)  VALUE(&MBR1)
     /***    CALL       PGM(SPM847) PARM(&MBR1 &TYP &DOC &OPT1#) ***/
             CALL       PGM(DEV568) PARM(&FNAM &TYP &DOC &OPT1#)

             CHGVAR     VAR(&XDOCM1) VALUE(&XDOCM1 |< &DOC)

             CPYTOIMPF  FROMFILE(SGPOST1 &MBR1) TOSTMF(&XDOCM1) +
                          MBROPT(*ADD) RCDDLM(*CRLF) DTAFMT(*FIXED)

             MONMSG     MSGID(CPF2817) EXEC(GOTO CMDLBL(END))

 /**         CHGAUT     OBJ(&XDOCM1) USER(QNOTES) DTAAUT(*RWX) +
                          OBJAUT(*ALL) **/

/*    Set up the attach file for email                               */

             CHGVAR     VAR(&OPT#) VALUE(37)
             CHGVAR     VAR(&TYP) VALUE('CSV')
    /***     CALL       PGM(SPM841) PARM(&OPT# &MBR1 &TYP +
                          &DOC1)                              ***/
             CALL       PGM(DEV568) PARM(&FNAM &TYP &DOC1 &OPT#)

             CHGVAR     VAR(&XDOCMT) VALUE(&XDOCMT |< &DOC1)

/** 15/7/22  CPYTOIMPF  FROMFILE(*CGIRX &MBR1) TOSTMF(&XDOCMT) +
                          MBROPT(*ADD) +
                          STMFCODPAG(*PCASCII) RCDDLM(*LF) +
                          STRDLM(*NONE) FLDDLM(X'05') +
                          DECPNT(*PERIOD)                         ***/

             CPYTOIMPF  FROMFILE(WORKF999 &MBR1) TOSTMF(&XDOCMT) +
                          MBROPT(*ADD) STMFCODPAG(*PCASCII) +
                          RCDDLM(*LF) STRDLM(*NONE) FLDDLM(X'05') +
                          DECPNT(*PERIOD)
             MONMSG     MSGID(CPF2817)

             MONMSG     MSGID(CPF2817) EXEC(GOTO CMDLBL(END))

   /**       CHGAUT     OBJ(&XDOCMT) USER(QNOTES) DTAAUT(*RWX) +
                          OBJAUT(*ALL) **/

             /**********************************/
             /** to ftp files to email server **/
             /**********************************/

             /** to get optione# 200 & 214    **/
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

    /***     CHGVAR     VAR(&MSGSRC) VALUE(&XDOCM1)             ***/
    /***     CHGVAR     VAR(&ATTSRC) VALUE(&XDOCMT)             ***/
    /***     CALL       PGM(SMLFTPCL) PARM(&MSGSRC &MSGTAR &ATTTYP +
                          &ATTSRC &ATTTAR)                      ***/

             CALL       PGM(SMLFTPC1) PARM(&MSGFIL &MSGTAR &ATTTYP +
                          &ATTFIL &ATTTAR)



 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKSCN' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)
/** 30/12/24 CALL       PGM(ZAPMBR) PARM('WORKF999' &MBR1)   ***/
/** 15/7/22  CALL       ZAPMBR ('*CGIRX' &MBR1)              **/
             CALL       ZAPMBR ('SGPOST1' &MBR1)

             ENDPGM
