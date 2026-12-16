     /************************************************************* +
        PROGRAM NAME: SPM203JQ                                      +
        WRITTEN ON  :  9 Nov 2020                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM203JQ                               +
/*===================================================================*/
/*  Date     Name     Description                                    */
     /**************************************************************/
 START:      PGM        PARM(&FRDTC &TODTC)

             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&FNAM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&FRDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&FRD6)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TOD6)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRD6C) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TOD6C) TYPE(*CHAR) LEN(6)

             DCL        VAR(&FYM8)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FYM2)  TYPE(*DEC) LEN(2 0)
             DCL        VAR(&TYM8)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TYM2)  TYPE(*DEC) LEN(2 0)

             DCL        VAR(&OPT)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&TYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FTYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&MSG) TYPE(*CHAR) LEN(80)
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
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(100)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('SGPOST1'  &MBR1)
             OVRDBF     FILE(SGPOST1) MBR(&MBR1)
             CALL       PGM(ADDMBR) PARM('WORKFILE'  &MBR1)
             OVRDBF     FILE(WORKFILE) MBR(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC'  &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1) SHARE(*YES)
             CALL       PGM(ADDMBR) PARM('WRKSCH'  &MBR1)
             OVRDBF     FILE(WRKSCH) MBR(&MBR1) SHARE(*YES)

             CHGVAR     VAR(&FRDT)  VALUE(&FRDTC)
             CHGVAR     VAR(&TODT)  VALUE(&TODTC)

             CHGVAR     VAR(&FYM2)  VALUE(&FRDT /1000000)
             CHGVAR     VAR(&FYM8)  VALUE(&FYM2 * 1000000)
             CHGVAR     VAR(&FRD6)  VALUE(&FRDT  - &FYM8)
             CHGVAR     VAR(&FRD6C) VALUE(&FRD6)

             CHGVAR     VAR(&TYM2)  VALUE(&TODT /1000000)
             CHGVAR     VAR(&TYM8)  VALUE(&TYM2 * 1000000)
             CHGVAR     VAR(&TOD6)  VALUE(&TODT  - &TYM8)
             CHGVAR     VAR(&TOD6C) VALUE(&TOD6)
    /**/
             CHGVAR     VAR(&SELCON) VALUE('(STRCEN *EQ 1) *AND +
                          (STXDAT *GE (' || &FRD6C || ')) *AND +
                          (STXDAT *LE (' || &TOD6C || ')) ')
 /*                                                                 */
             OVRDBF     FILE(SCHAUD) SHARE(*YES)
             OPNQRYF    FILE((SCHAUD)) QRYSLT(&SELCON) +
                          MAPFLD((STXDAT 'SCHAUD/STXDAT') (STRCEN +
                          'SCHAUD/STRCEN'))
             CLRPFM     FILE(WRKSCH) MBR(&MBR1)
             CALL       PGM(SPM857)
             DLTOVR     FILE(SCHAUD)
             CLOF       OPNID(SCHAUD)

             OPNQRYF    FILE((WRKSCH)) KEYFLD((STRLOC) (SGBNUM) +
                          (STRREF) +
                          (STITEM)) OPNID(WRKSCH1)
     /*                                                            */
             CALL       PGM(SPM203) PARM(&FRDT &TODT &TITLE)
     /*                                                            */
             CLOF       OPNID(WRKSCH1)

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
             CALL       PGM(ZAPMBR) PARM('WORKFILE' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKSCH  ' &MBR1)
             ENDPGM
