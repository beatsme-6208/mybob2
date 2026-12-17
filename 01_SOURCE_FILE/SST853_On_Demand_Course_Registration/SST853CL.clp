             PGM

             DCL        VAR(&STU#)   TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CLASS#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CARD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRDT)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST853')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/

             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO +
                          CMDLBL(ENDALL))

    /**/
    /*   CALL  ON DEMAND REGISTRATION   */
    /**/

             CHGVAR     VAR(&KEY1) VALUE(' ')
 SCREEN1:    CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSST' &MBR1)
             OVRDBF     FILE(WRKSST) MBR(&MBR1)

             CALL       PGM(SST853) PARM(&INNBR &STRNUM &CLASS# +
                          &STU# &STRDT &CARD &KEY1)
             IF         COND(&KEY1 *EQ 'KA') THEN(DO)
   /* Clear work file and return to main menu */
             DLTOVR     FILE(WRKSST)
             CALL       ZAPMBR ('WRKSST' &MBR1)
             GOTO CMDLBL(ENDALL)
             ENDDO

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             SBMJOB     CMD(CALL PGM(SEN501JQ) PARM(&MBR1)) +
                   JOB(SEN501JQ) JOBQ(&RUNQ)
    /*                                                              */
    /*                                                              */
             IF         COND(&CARD *EQ 'Y') THEN(DO)
             CALL       PGM(SST739CL) PARM(&STU# &CLASS# &STRDT)
             ENDDO

/*Registrattion Confirmation Slip*/

             CALL       PGM(SPM050CL) PARM(&STU# &CLASS#)

             GOTO CMDLBL(SCREEN1)

 ENDALL:     ENDPGM
