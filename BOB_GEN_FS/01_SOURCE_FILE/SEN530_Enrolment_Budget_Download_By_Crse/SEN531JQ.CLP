     /************************************************************* +
        PROGRAM NAME: SEN531JQ                                      +
        WRITTEN ON  : 30 Oct 2023                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       :                                               +
/*===================================================================*/
/*  Date     Name     Description                                    */
/*  301224   TAYLH    Temporary stop remove work file WORKFILE      */
/*===================================================================*/
 START:      PGM        PARM(&RPYMC)

             DCL        VAR(&MBR1)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&FNAM)  TYPE(*CHAR) LEN(10)
             DCL        VAR(&RPYM)  TYPE(*DEC)  LEN(6 0)
             DCL        VAR(&RPYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&PRVYM) TYPE(*DEC)  LEN(6 0)
             DCL        VAR(&LRPYM) TYPE(*DEC)  LEN(6 0)

             DCL        VAR(&OPT#) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&TYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FTYP) TYPE(*CHAR) LEN(3)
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

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDBT '  &MBR1)
             OVRDBF     FILE(WRKDBT) MBR(&MBR1) SHARE(*YES)
             CALL       PGM(ADDMBR) PARM('SGPOST1'  &MBR1)
             OVRDBF     FILE(SGPOST1) MBR(&MBR1)
             CALL       PGM(ADDMBR) PARM('WORKFILE'  &MBR1)
             OVRDBF     FILE(WORKFILE) MBR(&MBR1)

             CHGVAR     VAR(&RPYM)  VALUE(&RPYMC)
    /**/
             CALL       PGM(SEN532) PARM(&RPYM &PRVYM &LRPYM)
             OPNQRYF    FILE((WRKDBT)) KEYFLD((WSTELH) (WCLNUM)) +
                           OPNID(WRKDB1)
     /*                                                            */
             CALL       PGM(SEN531) PARM(&RPYM &PRVYM &LRPYM &TITLE)
             CLOF       OPNID(WRKDB1)
     /*                                                            */
             CHGVAR     VAR(&FTYP) VALUE('CSV')
             CALL       PGM(DEV567) PARM(&TITLE &FTYP &MBR1)

             CALL       PGM(DEV584) PARM(&TITLE &FTYP &MBR1 &EMAIL +
                          &MSGTX1 &MSGTX2)

             CHGVAR     VAR(&TYP)   VALUE('MSG')
             CHGVAR     VAR(&OPT#) VALUE(36)
             CHGVAR     VAR(&FNAM)  VALUE(&MBR1)

             CALL       PGM(DEV568) PARM(&FNAM &TYP &DOC &OPT#)
             CHGVAR     VAR(&XDOCM1) VALUE(&DOC)

             CPYTOIMPF  FROMFILE(SGPOST1 &MBR1) TOSTMF(&XDOCM1) +
                          MBROPT(*ADD) RCDDLM(*CRLF) DTAFMT(*FIXED)


  /****************************************************************/
  /***  SET UP THE ATTACH FILE FOR EMAIL  *************************/
  /****************************************************************/

             CHGVAR     VAR(&OPT#) VALUE(37)
             CHGVAR     VAR(&TYP) VALUE('CSV')
             CALL       PGM(DEV568) PARM(&FNAM &TYP &DOC &OPT#)
             CHGVAR     VAR(&XDOCMT) VALUE(&DOC)


             CPYTOIMPF  FROMFILE(WORKFILE &MBR1) TOSTMF(&XDOCMT) +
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

END:         DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('SGPOST1 ' &MBR1)
/** 301224   CALL       PGM(ZAPMBR) PARM('WORKFILE' &MBR1)      ***/
             CALL       PGM(ZAPMBR) PARM('WRKDBT  ' &MBR1)
             ENDPGM
