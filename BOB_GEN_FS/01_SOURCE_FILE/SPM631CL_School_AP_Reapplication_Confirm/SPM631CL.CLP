/**          PGM**/
             PGM        PARM(&INUMB# &STNUMB &TYP &CLS &STRDTE +
                          &PAYUTL &CURBAL &DISRAT &DISMAX &DEP +
                          &OTHER &DPAMT &APMTH &INV# &CMDKEY)

             DCL        &MBR    *CHAR 8
             DCL        &MBR1   *CHAR 8
             DCL        &MBR2   *CHAR 8
             DCL        VAR(&TYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INUMB#) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&STNUMB) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CLS) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STRDTE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&PAYUTL) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CURBAL) TYPE(*DEC) LEN(7 2)
             DCL        VAR(&DISRAT) TYPE(*DEC) LEN(5 2)
             DCL        VAR(&DISMAX) TYPE(*DEC) LEN(7 2)
             DCL        VAR(&DEP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&OTHER) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DPAMT) TYPE(*DEC) LEN(7 2)
             DCL        VAR(&APMTH) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&INV#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&XCFTUT) TYPE(*DEC) LEN(7 2)
             DCL        VAR(&XCFFAC) TYPE(*DEC) LEN(7 2)
             DCL        VAR(&XCFMSC) TYPE(*DEC) LEN(7 2)
             DCL        VAR(&XCFASF) TYPE(*DEC) LEN(7 2)
             DCL        VAR(&LASTX) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CMDKEY) TYPE(*CHAR) LEN(2)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

/*  SET UP FILES FOR SCHOOL AUDIT UPDATE                       */

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKSCH' &MBR)
             OVRDBF     FILE(WRKSCH) MBR(&MBR)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKRPD' &MBR1)
             CALL       PGM(MBRGET) PARM(&MBR2)
             CALL       PGM(ADDMBR) PARM('WRKLIN' &MBR2)

             OVRDBF     FILE(WRKRPD) MBR(&MBR1)
             OVRDBF     FILE(WRKLIN) MBR(&MBR2)

             CALL       PGM(SPM631) PARM(&INUMB# &STNUMB &TYP &CLS +
                          &STRDTE &PAYUTL &CURBAL &DISRAT &DISMAX +
                          &DEP &OTHER &DPAMT &APMTH &INV#  +
                          &CMDKEY)
             IF         COND(&CMDKEY *NE 'KG') THEN(GOTO CMDLBL(END1))

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             DLTOVR     FILE(*ALL)
             SBMJOB     CMD(CALL PGM(SPM522JQ) PARM(&MBR)) +
                   JOB(SPM522JQ) JOBQ(&RUNQ)

             GOTO       CMDLBL(END2)
 END1:
             CALL       PGM(ZAPMBR) PARM('WRKSCH' &MBR)
             DLTOVR     FILE(*ALL)
 END2:
             CALL       PGM(ZAPMBR) PARM('WRKRPD' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKLIN' &MBR2)
             DLTOVR     FILE(*ALL)

 END:        ENDPGM
