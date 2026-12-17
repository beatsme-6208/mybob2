             PGM        PARM(&USR# &TERMID &STU# &CLS# &STRDT +
                          &SRCTYP &ERRMSG &RECYN)
             DCL        VAR(&USR#)   TYPE(*DEC)  LEN(5 0)
             DCL        VAR(&TERMID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&STU#)   TYPE(*DEC)  LEN(8 0)
             DCL        VAR(&CLS#)   TYPE(*DEC)  LEN(8 0)
             DCL        VAR(&STRDT)  TYPE(*DEC)  LEN(8 0)
             DCL        VAR(&SRCTYP) TYPE(*DEC)  LEN(2 0)
             DCL        VAR(&ERRMSG) TYPE(*CHAR) LEN(60)
             DCL        VAR(&RECYN)  TYPE(*CHAR) LEN(1)

             DCL        &DOJOB  *CHAR 1
             DCL        &MBR1   *CHAR 8

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

    /* SCREEN PARAMETERS */

/*  SET UP FILES FOR SCHOOL AUDIT UPDATE                       */

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSCH' &MBR1)
             OVRDBF     FILE(WRKSCH) MBR(&MBR1)


    /**/
    /*   CALL PROGRAM CREATE INVOICE HEADER/DETAILS & INVTRN         */
    /**/

             CALL       PGM(SPM037) PARM(&USR# &TERMID &STU# &CLS# +
                          &STRDT &SRCTYP &ERRMSG &RECYN)
             DLTOVR     FILE(WRKSCH)

/* FINALLY SUBMIT THE AUDIT FILE CREATION PROCESS */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             SBMJOB     CMD(CALL PGM(SPM522JQ) PARM(&MBR1)) +
                   JOB(SPM522JQ) JOBQ(&RUNQ)


 ENDALL:     ENDPGM
