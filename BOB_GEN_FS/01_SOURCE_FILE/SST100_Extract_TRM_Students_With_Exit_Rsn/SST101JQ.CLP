     /************************************************************* +
        PROGRAM NAME: SST101JQ                                      +
        WRITTEN ON  :  2 Feb 2023                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : JQ for SST100                                 +
     /**************************************************************/
     /*  Date   Name   Description                                  +
     /**************************************************************/
 START:      PGM        PARM(&FRYMC &TOYMC &MSTR &MCSE &MRSN         +
                        &MBR1)

             DCL        VAR(&MRSN)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&MCSE)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&MSTR)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&FRYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TOYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TOYMC) TYPE(*CHAR) LEN(6)

             DCL        VAR(&MBR1)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&RUNQ)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS)  TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&TYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FTYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&OPT#) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&XDOCMT) TYPE(*CHAR) LEN(88)
             DCL        VAR(&XDOCM1) TYPE(*CHAR) LEN(88)
             DCL        VAR(&DOC) TYPE(*CHAR) LEN(88)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(80)
             DCL        VAR(&MSGFIL) TYPE(*CHAR) LEN(100)
             DCL        VAR(&MSGTAR) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTFIL) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTTAR) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTTYP) TYPE(*CHAR) LEN(3) VALUE('CSV')

             DCL        VAR(&FNAM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&EMAIL) TYPE(*CHAR) LEN(80)
             DCL        VAR(&MSGTX1) TYPE(*CHAR) LEN(250)
             DCL        VAR(&MSGTX2) TYPE(*CHAR) LEN(250)

/* FINALLY SUBMIT THE AUDIT FILE CREATION PROCESS */
    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSCN' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSST' &MBR1)
             CALL       PGM(ADDMBR) PARM('WORKF999' &MBR1)
             OVRDBF     FILE(WRKDBT) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKSCN) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKSST) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDBS) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WORKF999) MBR(&MBR1) SHARE(*YES)
/*                                                                   */
             CHGVAR     VAR(&FRYM) VALUE(&FRYMC)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&TOYM) VALUE(&TOYMC)
             MONMSG     MSGID(CPF0818)
 /*                                                                 */
 /* Extract student class recs (Trm) into WRKSCN                     */
             CLRPFM     FILE(WRKDBT) MBR(&MBR1)
             CALL       PGM(SST101) PARM(&MSTR &MCSE &FRYM &TOYM)
 /*                                                                 */
             CLRPFM     FILE(WRKSCN) MBR(&MBR1)
             CALL       PGM(SST102) PARM(&MRSN &FRYM &TOYM)
 /*                                                                 */
             CLRPFM     FILE(WRKSST) MBR(&MBR1)
             CALL       PGM(SST103)
 /*                                                                 */
             CALL       PGM(SST104) PARM(&FRYMC &TOYMC &TITLE)
     /*                                                            */
     /*  Extract data for reports                                  */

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
             CALL       ZAPMBR ('WRKSCN' &MBR1)
             CALL       ZAPMBR ('WRKSST' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)
             CALL       ZAPMBR ('WRKDBS' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WORKF999' &MBR1)

             ENDPGM
