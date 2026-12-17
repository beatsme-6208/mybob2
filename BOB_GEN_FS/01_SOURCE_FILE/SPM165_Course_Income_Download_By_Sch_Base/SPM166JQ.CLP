     /************************************************************* +
        PROGRAM NAME: SPM166JQ                                      +
        WRITTEN ON  : 11 JUL 2017                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM166JQ                               +
/*===================================================================*/
/*  Date     Name     Description                                    */
     /**************************************************************/
 START:      PGM        PARM(&FRYMC &TOYMC)

             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&FNAM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&FRYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TOYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TOYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&FYM6)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FYM4)  TYPE(*DEC) LEN(4 0)
             DCL        VAR(&FYM2)  TYPE(*DEC) LEN(2 0)
             DCL        VAR(&TYM6)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TYM4)  TYPE(*DEC) LEN(4 0)
             DCL        VAR(&TYM2)  TYPE(*DEC) LEN(2 0)
             DCL        VAR(&FRDATE) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&ENDATE) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRDATC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&ENDATC) TYPE(*CHAR) LEN(6)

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

             CHGVAR     VAR(&FRYM)  VALUE(&FRYMC)
             CHGVAR     VAR(&TOYM)  VALUE(&TOYMC)

             CHGVAR     VAR(&FYM2)  VALUE(&FRYM /10000)
             CHGVAR     VAR(&FYM6)  VALUE(&FYM2 * 10000)
             CHGVAR     VAR(&FYM4)  VALUE(&FRYM  - &FYM6)
             CHGVAR     VAR(&FRDATE) VALUE((&FYM4  * 100) + 01)

             CHGVAR     VAR(&TYM2)  VALUE(&TOYM /10000)
             CHGVAR     VAR(&TYM6)  VALUE(&TYM2 * 10000)
             CHGVAR     VAR(&TYM4)  VALUE(&TOYM  - &TYM6)
             CHGVAR     VAR(&ENDATE) VALUE((&TYM4  * 100) + 31)
             CHGVAR     VAR(&FRDATC) VALUE(&FRDATE)
             CHGVAR     VAR(&ENDATC) VALUE(&ENDATE)
    /**/
             CHGVAR     VAR(&SELCON) VALUE('(STRCEN *EQ 1) *AND +
                          (STXDAT *GE (' || &FRDATC || ')) *AND +
                          (STXDAT *LE (' || &ENDATC || ')) ')
 /*                                                                 */
             OVRDBF     FILE(SCHAUD) SHARE(*YES)
             OPNQRYF    FILE((SCHAUD)) QRYSLT(&SELCON) +
                          MAPFLD((STXDAT 'SCHAUD/STXDAT') (STRCEN +
                          'SCHAUD/STRCEN'))
             CLRPFM     FILE(WRKSCH) MBR(&MBR1)
             CALL       PGM(SPM167)
             DLTOVR     FILE(SCHAUD)
             CLOF       OPNID(SCHAUD)

             OPNQRYF    FILE((WRKSCH)) KEYFLD((STRLOC) (SGBNUM) +
                          (SGBSBS) (SGBCAT) (SGBSCT) (STRREF) +
                          (STITEM)) OPNID(WRKSCH1)
     /*                                                            */
             CALL       PGM(SPM166) PARM(&FRYM &TOYM &TITLE)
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
