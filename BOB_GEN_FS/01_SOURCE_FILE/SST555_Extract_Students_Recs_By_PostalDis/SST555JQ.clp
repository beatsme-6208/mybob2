/*===================================================================*/
/* Date      Name     Descriptio                                     */
/* 080812    TAYLH    Add pass in parameter - INYMTC                 */
/*                    add zip WRKDEM                                 */
/*===================================================================*/
/*           PGM        PARM(&MBR1)                                  */
             PGM        PARM(&MBR1 &INYMTC)

             DCL        VAR(&INYMTO) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&INYMTC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&DOC) TYPE(*CHAR) LEN(88)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(80) +
                          VALUE('Students Records Extraction')

             DCL        VAR(&XDOCM1) TYPE(*CHAR) LEN(88)
             DCL        VAR(&XDOCMT) TYPE(*CHAR) LEN(94)
   /**       DCL        VAR(&DOC1) TYPE(*CHAR) LEN(94)       ***/
             DCL        VAR(&OPT#) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&OPT1#) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&TYP) TYPE(*CHAR) LEN(3)
    /***     DCL        VAR(&MSG) TYPE(*CHAR) LEN(80)     ***/
    /***     DCL        VAR(&ATTB) TYPE(*CHAR) LEN(94)    ***/

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(80)

     /***    DCL        VAR(&MSGSRC) TYPE(*CHAR) LEN(100)   ***/
     /***    DCL        VAR(&ATTSRC) TYPE(*CHAR) LEN(100)   ***/
             DCL        VAR(&MSGTAR) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTTAR) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTTYP) TYPE(*CHAR) LEN(3) VALUE('CSV')

             DCL        VAR(&FTYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FNAM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MSGFIL) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ATTFIL) TYPE(*CHAR) LEN(100)
             DCL        VAR(&EMAIL) TYPE(*CHAR) LEN(80)
             DCL        VAR(&MSGTX1) TYPE(*CHAR) LEN(250) +
                          VALUE('Note: +
                          Hsetype:H=HDB,A=Aptment,C/K=Bldg,Condo,U=Wa+
                          lkup,S=Landed,B/G/P/W=ReferSingPost')
             DCL        VAR(&MSGTX2) TYPE(*CHAR) LEN(250)

  /****************************************************************/
  /***  SET UP THE MESSAGE FILE FOR EMAIL *************************/
  /****************************************************************/
             OVRDBF     FILE(WRKDEM) MBR(&MBR1)
             OVRDBF     FILE(SCGIRX) MBR(&MBR1)

             CHGVAR     VAR(&INYMTO)  VALUE(&INYMTC)
/* 8/8/12    CALL       PGM(SST562)                             */
             CALL       PGM(SST562) PARM(&INYMTO)

             CALL       PGM(ADDMBR) PARM('SGPOST1'  &MBR1)
             OVRDBF     FILE(SGPOST1) MBR(&MBR1)

             CHGVAR     VAR(&FTYP) VALUE('CSV')
    /***     CALL       PGM(SST563) PARM(&MSG &ATTB &MBR1 &MSGTAR +
                          &ATTTAR)                                ***/
             CALL       PGM(DEV584) PARM(&TITLE &FTYP &MBR1 &EMAIL +
                          &MSGTX1 &MSGTX2)

             CHGVAR     VAR(&TYP) VALUE('MSG')
             CHGVAR     VAR(&OPT1#) VALUE(36)
             CHGVAR     VAR(&FNAM)  VALUE(&MBR1)
   /***      CALL       PGM(SPM847) PARM(&MBR1 &TYP &DOC &OPT1#) ***/
             CALL       PGM(DEV568) PARM(&FNAM &TYP &DOC &OPT1#)

             CHGVAR     VAR(&XDOCM1) VALUE(&XDOCM1 |< &DOC)

             CPYTOIMPF  FROMFILE(SGPOST1 &MBR1) TOSTMF(&XDOCM1) +
                          MBROPT(*ADD) RCDDLM(*CRLF) DTAFMT(*FIXED)

             MONMSG     MSGID(CPF2817) EXEC(GOTO CMDLBL(END))

 /**         CHGAUT     OBJ(&XDOCM1) USER(QNOTES) DTAAUT(*RWX) +
                          OBJAUT(*ALL)  **/

/*    Set up the attach file for email                               */

             CHGVAR     VAR(&OPT#) VALUE(37)
             CHGVAR     VAR(&TYP) VALUE('CSV')
   /***      CALL       PGM(SPM841) PARM(&OPT# &MBR1 &TYP +
                          &DOC1)                                 ***/
             CALL       PGM(DEV568) PARM(&FNAM &TYP &DOC &OPT#)

       /***  CHGVAR     VAR(&XDOCMT) VALUE(&XDOCMT |< &DOC1) ***/
             CHGVAR     VAR(&XDOCMT) VALUE(&XDOCMT |< &DOC)

             CPYTOIMPF  FROMFILE(SCGIRX &MBR1) TOSTMF(&XDOCMT) +
                          MBROPT(*ADD) +
                          STMFCODPAG(*PCASCII) RCDDLM(*LF) +
                          STRDLM(*NONE) FLDDLM(X'05') +
                          DECPNT(*PERIOD)

             MONMSG     MSGID(CPF2817)

             MONMSG     MSGID(CPF2817) EXEC(GOTO CMDLBL(END))

  /**        CHGAUT     OBJ(&XDOCMT) USER(QNOTES) DTAAUT(*RWX) +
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

             CHGVAR     VAR(&ATTTYP) VALUE('CSV')
    /***     CHGVAR     VAR(&MSGSRC) VALUE(&XDOCM1)          ***/
    /***     CHGVAR     VAR(&ATTSRC) VALUE(&XDOCMT)          ***/
    /***     CALL       PGM(SMLFTPCL) PARM(&MSGSRC &MSGTAR &ATTTYP +
                          &ATTSRC &ATTTAR)                  ***/

             CALL       PGM(SMLFTPC1) PARM(&MSGFIL &MSGTAR &ATTTYP +
                          &ATTFIL &ATTTAR)


   END:        DLTOVR     FILE(*ALL)
               CALL       PGM(ZAPMBR) PARM('SGPOST1 ' &MBR1)
               CALL       PGM(ZAPMBR) PARM('WRKDEM ' &MBR1)
               CALL       PGM(ZAPMBR) PARM('SCGIRX ' &MBR1)

             ENDPGM
