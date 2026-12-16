             PGM

             DCL        VAR(&CONF) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CARD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&RFRFLG) TYPE(*CHAR) LEN(1)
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
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST601')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)

     /* SCREEN PARAMETERS */

             DCL        VAR(&STU#)   TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STRDT)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CLASS#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&GUNUM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&DAY#) TYPE(*CHAR) LEN(1)

     /* ===================================== */
     /* KEY1 IS REFER TO CMD KEY FOR SCREEN 1 */
     /* KEY2 IS REFER TO CMD KEY FOR SCREEN 2 */
     /* ===================================== */

             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY2) TYPE(*CHAR) LEN(2)

/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/

             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO +
                          CMDLBL(ENDALL))

     /**/
     /*   CALL STUDENT REGISTRATION (SST601)  */
     /**/

 SCREEN1:    CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSST' &MBR1)
             OVRDBF     FILE(WRKSST) MBR(&MBR1)

             CALL       PGM(SST601) PARM(&CLASS# &YYMM &GUNUM &DAY# +
                          &KEY1 &INNBR &STRNUM)
             IF         COND(&KEY1 *EQ 'KA') THEN(DO)
   /* Clear work file and return to main menu */
             DLTOVR     FILE(WRKSST)
             CALL       ZAPMBR ('WRKSST' &MBR1)
             GOTO CMDLBL(ENDALL)
             ENDDO

     /**/
     /*   CLASS REGISTRATION */
     /**/
 SCREEN2:    CALL       PGM(SST602) PARM(&CLASS# &INNBR &STRNUM +
                        &STU# &STRDT &CONF &CARD &RFRFLG &KEY2)

             IF         COND(&KEY2 *EQ 'KA') THEN(DO)
   /* Clear work file and return to START */
             DLTOVR     FILE(WRKSST)
             CALL       ZAPMBR ('WRKSST' &MBR1)
             GOTO CMDLBL(SCREEN1)
             ENDDO

     /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
     /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             SBMJOB     CMD(CALL PGM(SEN501JQ) PARM(&MBR1)) +
                   JOB(SEN501JQ) JOBQ(&RUNQ)

     /*                       */
     /*  CALL CONFIRMATION SLIP PRINTING PROGRAM         */
     /*                       */
             IF         COND(&CONF *EQ 'Y') THEN(DO)
             CALL       PGM(SST738CL) PARM(&STU# &CLASS# &STRDT)
             ENDDO

     /*                       */
     /*  CALL CONFIRMATION SLIP PRINTING PROGRAM         */
     /*                       */
             IF         COND(&CARD *EQ 'Y') THEN(DO)
             CALL       PGM(SST739CL) PARM(&STU# &CLASS# &STRDT)
             ENDDO

     /* IF referral student   */

             IF         COND(&RFRFLG *EQ 'Y') THEN(DO)
             CALL       PGM(SST513) PARM(&INNBR &STU# &CLASS# &STRDT)
             ENDDO

             GOTO CMDLBL(SCREEN1)

 ENDALL:     ENDPGM
