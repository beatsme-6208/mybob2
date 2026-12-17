             PGM        PARM(&MBR1)

             DCL        &MBR2   *CHAR 8
             DCL        &MBR1   *CHAR 8
             DCL        VAR(&CLRFILE) TYPE(*CHAR) LEN(1) VALUE('N')

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             OVRDBF     FILE(WRKSST) MBR(&MBR1)

             CALL       PGM(MBRGET) PARM(&MBR2)
             CALL       PGM(ADDMBR) PARM('WRKSEN' &MBR2)
             OVRDBF     FILE(WRKSEN) MBR(&MBR2)

    /*  Create SCHSEN Record   */

             CALL       SEN500     /* Create Enrolment Details Rec   */
             CALL       SEN501     /* Write rec into SCHSEN          */

             DLTOVR     FILE(WRKSST)
             DLTOVR     FILE(WRKSEN)


    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS STRJOBQ */

    /*  Create Enrolment Analysis to SENDET */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             SBMJOB     CMD(CALL PGM(SCH512JQ) PARM(&MBR2 &CLRFILE)) +
                          JOB(SCH512JQ) JOBQ(&RUNQ)

     /*      CALL       PGM(SBM002) PARM('SCH512JQ' &MBR2 &CLRFILE) */

             CALL       ZAPMBR ('WRKSST' &MBR1)

             ENDPGM
