/*===================================================================*/
/*  Date     Name     Description                                    */
/*===================================================================*/
 START:      PGM        PARM(&YYMMC &MTRNUM &MCRSCD &MBR1)

             DCL        VAR(&MBR1)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&MTRNUM) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MCRSCD) TYPE(*CHAR) LEN(1)

             DCL        VAR(&FNAM)  TYPE(*CHAR) LEN(10)
             DCL        VAR(&TYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FTYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&OPT#) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&XDOCMT) TYPE(*CHAR) LEN(94)
             DCL        VAR(&XDOCM1) TYPE(*CHAR) LEN(88)
             DCL        VAR(&DOC) TYPE(*CHAR) LEN(88)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(80)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(80)

             DCL        VAR(&MSGFIL) TYPE(*CHAR) LEN(100)
             DCL        VAR(&MSGTAR) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTFIL) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTTAR) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTTYP) TYPE(*CHAR) LEN(3)

             DCL        VAR(&EMAIL) TYPE(*CHAR) LEN(80)
             DCL        VAR(&MSGTX1) TYPE(*CHAR) LEN(250)
             DCL        VAR(&MSGTX2) TYPE(*CHAR) LEN(250)

/* FINALLY SUBMIT THE AUDIT FILE CREATION PROCESS */
    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS QBATCH */
/*                                                                   */
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR1)
             CALL       PGM(ADDMBR) PARM('WORKF999' &MBR1)
             OVRDBF     FILE(WRKDBT) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WORKF999) MBR(&MBR1) SHARE(*YES)

             CLRPFM     FILE(WRKDBT) MBR(&MBR1)

             CALL       PGM(SST999) PARM(&YYMMC &MTRNUM &MCRSCD)

             CALL       PGM(SST998) PARM(&YYMMC &TITLE)

             CHGVAR     VAR(&FTYP) VALUE('CSV')
             CALL       PGM(DEV567) PARM(&TITLE &FTYP &MBR1)

             CALL       PGM(DEV584) PARM(&TITLE &FTYP &MBR1 &EMAIL +
                          &MSGTX1 &MSGTX2)

             CHGVAR     VAR(&TYP)   VALUE('MSG')
             CHGVAR     VAR(&OPT#) VALUE(36)
             CHGVAR     VAR(&FNAM)  VALUE(&MBR1)

             CALL       PGM(DEV568) PARM(&FNAM &TYP &DOC &OPT#)
             CHGVAR     VAR(&XDOCM1) VALUE(&DOC)

             CPYTOIMPF  FROMFILE(WORKF999 &MBR1) TOSTMF(&XDOCM1) +
                          MBROPT(*ADD) RCDDLM(*CRLF) DTAFMT(*FIXED)

  /****************************************************************/
  /***  SET UP THE ATTACH FILE FOR EMAIL  *************************/
  /****************************************************************/

             CHGVAR     VAR(&OPT#) VALUE(37)
             CHGVAR     VAR(&TYP) VALUE('CSV')
             CALL       PGM(DEV568) PARM(&FNAM &TYP &DOC &OPT#)
             CHGVAR     VAR(&XDOCMT) VALUE(&DOC)


             CPYTOIMPF  FROMFILE(WORKF999 &MBR1) TOSTMF(&XDOCMT) +
                          STMFCODPAG(*PCASCII) RCDDLM(*LF) +
                          DTAFMT(*FIXED)

             MONMSG     MSGID(CPF2817) EXEC(GOTO CMDLBL(END))

             /**********************************/
             /** to ftp files to email server **/
             /**********************************/

             /** to get optione# 200 & 201    **/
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

             CHGVAR     VAR(&ATTTYP) VALUE('CSV')

             CALL       PGM(SMLFTPC1) PARM(&MSGFIL &MSGTAR &ATTTYP +
                          &ATTFIL &ATTTAR)

 END:        DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WORKF999 ' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)

             ENDPGM
