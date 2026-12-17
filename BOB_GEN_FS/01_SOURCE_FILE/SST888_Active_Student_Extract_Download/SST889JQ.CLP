     /************************************************************* +
        PROGRAM NAME: SST889JQ                                      +
        WRITTEN ON  : 22 Feb 2010                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       :                                               +
/*===================================================================*/
/*  Date     Name     Description                                    */
/* 110311    TAYLH    Call MENU55 to get optione# 200 & 201          */
/*                    Rename XDOCMT to XDOCM1 for OPT1=36 (MSG)      */
/*                    Add program SMLFTPCL                           */
/* 210311    TAYLH    Change SMLFTPCL parameters - add ATTTYP        */
/* 260116    TAYLH    Chg call FTP program                           */
/* 191223    TAYLH    Chg call from txt to csv                       */
/* 100524    TAYLH    Chg file to WORKFILE                           */
/* 191125    TAYLH    Add summary extracted file                     */
/*********************************************************************/
 START:      PGM        PARM(&RPYMC &MSTR &MCRSEU &REP1 &REP2 &MBR1)

             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&FNAM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MCRSEU) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MSTR) TYPE(*CHAR) LEN(1)
             DCL        VAR(&RPYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&RPYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&REP1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP2) TYPE(*CHAR) LEN(1)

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

/***         CALL       PGM(ADDMBR) PARM('*CGIRX'  &MBR1)     ***/
/***         OVRDBF     FILE(*CGIRX) MBR(&MBR1)               ***/
             CALL       PGM(ADDMBR) PARM('SGPOST1'  &MBR1)
             OVRDBF     FILE(SGPOST1) MBR(&MBR1)
             CALL       PGM(ADDMBR) PARM('WORKFILE'  &MBR1)
             OVRDBF     FILE(WORKFILE) MBR(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSSN'  &MBR1)
             OVRDBF     FILE(WRKSSN) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)

             CHGVAR     VAR(&RPYM)    VALUE(&RPYMC)
             CALL       PGM(SST890) PARM(&MSTR &MCRSEU &RPYM)
     /*                                                            */
     /*  Extract data for reports                                  */

             IF         COND(&REP1 = 'X') THEN(DO)

             OPNQRYF    FILE((WRKSSN)) KEYFLD((SSNCSM) (SSNUSM) +
                 (SSNSTR) (SSNTX2) (SSNCLN)) OPNID(WRKSSN1)
             CALL       PGM(SST889) PARM(&RPYM &TITLE)
             CLOF       OPNID(WRKSSN1)

             CHGVAR     VAR(&FTYP) VALUE('CSV')
   /***      CALL       PGM(SST891) PARM(&TITLE &FTYP &MBR1)  ***/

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

  /****      CHGAUT     OBJ(&XDOCM1) USER(QNOTES) DTAAUT(*RWX) +
                          OBJAUT(*ALL)                             **/

  /****************************************************************/
  /***  SET UP THE ATTACH FILE FOR EMAIL  *************************/
  /****************************************************************/

             CHGVAR     VAR(&OPT#) VALUE(37)
             CHGVAR     VAR(&TYP) VALUE('CSV')
             CALL       PGM(DEV568) PARM(&FNAM &TYP &DOC &OPT#)
             CHGVAR     VAR(&XDOCMT) VALUE(&DOC)

 /***        CPYTOIMPF  FROMFILE(*CGIRX &MBR1) TOSTMF(&XDOCMT) +
                          STMFCODPAG(*PCASCII) RCDDLM(*LF) +
                          DTAFMT(*FIXED)                         ***/

             CPYTOIMPF  FROMFILE(WORKFILE &MBR1) TOSTMF(&XDOCMT) +
                          STMFCODPAG(*PCASCII) RCDDLM(*LF) +
                          DTAFMT(*FIXED)

             MONMSG     MSGID(CPF2817) EXEC(GOTO CMDLBL(END))

  /***       CHGAUT     OBJ(&XDOCMT) USER(QNOTES) DTAAUT(*RWX) +
                          OBJAUT(*ALL)                            **/

             /**********************************/
             /** to ftp files to email server **/
             /**********************************/

             /** to get optione# 200 & 201    **/
             CHGVAR     VAR(&CTLQS) VALUE(0200)
             CHGVAR     VAR(&CTLQAL) VALUE(' ')
             CALL       PGM(MENU55) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&MSGTAR) VALUE(&CTLQAL)

      /***   CHGVAR     VAR(&CTLQS) VALUE(0201)   ***/
             CHGVAR     VAR(&CTLQS) VALUE(0214)

             CHGVAR     VAR(&CTLQAL) VALUE(' ')
             CALL       PGM(MENU55) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&ATTTAR) VALUE(&CTLQAL)

             CHGVAR     VAR(&MSGFIL) VALUE(&XDOCM1)
             CHGVAR     VAR(&ATTFIL) VALUE(&XDOCMT)

             CHGVAR     VAR(&ATTTYP) VALUE('CSV')
       /***  CALL       PGM(SMLFTPCL) PARM(&MSGFIL &MSGTAR &ATTTYP +
                          &ATTFIL &ATTTAR)                     ***/

             CALL       PGM(SMLFTPC1) PARM(&MSGFIL &MSGTAR &ATTTYP +
                          &ATTFIL &ATTTAR)
             DLTOVR     FILE(WORKFILE)
             CALL       PGM(ZAPMBR) PARM('WORKFILE' &MBR1)
             ENDDO

             IF         COND(&REP2 = 'X') THEN(DO)
             CALL       PGM(SST889J2) PARM(&RPYMC)
             ENDDO


END:         DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('SGPOST1 ' &MBR1)
 /***        CALL       PGM(ZAPMBR) PARM('*CGIRX  ' &MBR1)   ***/
 /***        CALL       PGM(ZAPMBR) PARM('WORKFILE' &MBR1)   ***/
             CALL       PGM(ZAPMBR) PARM('WRKSSN  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             ENDPGM
