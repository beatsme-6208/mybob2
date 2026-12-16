             PGM        PARM(&MBR1)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        &MBR1   *CHAR 8
             DCL        VAR(&CLRFILE) TYPE(*CHAR) LEN(1) VALUE('N')

    /*  CREATE  SCHAUD FILES  */

             OVRDBF     FILE(WRKSCH) MBR(&MBR1)
             CALL       SPM629     /* CREATE SCHOOL  AUDIT RECORDS   */

    /*  CREATE  INCOME ANALYSIS TO SCHDET */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             SBMJOB     CMD(CALL PGM(SCH509JQ) PARM(&MBR1 &CLRFILE)) +
                          JOB(SCH509JQ) JOBQ(&RUNQ)

       /*    CALL       PGM(SBM002) PARM('SCH509JQ' &MBR1 &CLRFILE) */

             ENDPGM
