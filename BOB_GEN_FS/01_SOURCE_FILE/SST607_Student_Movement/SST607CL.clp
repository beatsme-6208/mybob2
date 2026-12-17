/*===================================================================*/
/*  Date     Name     Description                                    */
/* 300409    TAYLH    Add work file WRKCEF to prompt outstanding     */
/*                    and AP refundable if exist and student quited  */
/* 030609    TAYLH    Add WRKDBTL7                                   */
/* 300609    TAYLH    Zap WRKDBT/WRKDBTL7 at the end of program      */
/*                    Add WRKPAYL1 for deposit to AP                 */
/* 080611    TAYLH    Recompile due to added new filed in WRKDBT     */
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST607')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR2) TYPE(*CHAR) LEN(8) VALUE(' ')
             DCL        VAR(&KEY1)   TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY2)   TYPE(*CHAR) LEN(2)
             DCL        VAR(&TARGET) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CLASSF) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SEQ#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CONF)   TYPE(*CHAR) LEN(1)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO +
                          CMDLBL(ENDALL))
/*                                                                   */
/*===================================================================*/
/*  Call Student Movement Program                                    */
/*===================================================================*/
/*                                                                   */
 START:      CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSST' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDBA' &MBR1)
             OVRDBF     FILE(WRKSST) MBR(&MBR1)
             OVRDBF     FILE(WRKDBA) MBR(&MBR1)
/*                                                                   */
/* Create WRKCEF under member 2, only delete at the end of program   */
             IF         COND(&MBR2 *EQ ' ') THEN(DO)
             CHGVAR     VAR(&MBR2) VALUE(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKCEF'   &MBR2)
             CALL       PGM(ADDLFMBR) PARM('WRKCEFL1' 'WRKCEF' &MBR2)
             ENDDO
             IF         COND(&MBR2 *NE ' ') THEN(DO)
             OVRDBF     FILE(WRKCEF)   MBR(&MBR2)
             OVRDBF     FILE(WRKCEFL1) MBR(&MBR2)
             ENDDO
/*                                                                   */
             CALL       PGM(SST607) PARM(&INNBR &STRNUM &TARGET +
                          &CLASSF &SEQ# &CONF &KEY1)
             IF         COND(&KEY1 *EQ 'KA') THEN(DO)
             DLTOVR     FILE(WRKSST)
             DLTOVR     FILE(WRKDBA)
             DLTOVR     FILE(WRKCEFL1)
             DLTOVR     FILE(WRKCEF)
             CALL       ZAPMBR ('WRKSST'   &MBR1)
             CALL       ZAPMBR ('WRKDBA'   &MBR1)
             CALL       ZAPMBR ('WRKCEFL1' &MBR2)
             CALL       ZAPMBR ('WRKCEF'   &MBR2)
             GOTO       END
             ENDDO

             IF         COND(&KEY1 *EQ 'KG') THEN(DO)

/*                                                                   */
             CALL       PGM(ADDMBR) PARM('WRKMPY' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKMPYL1' 'WRKMPY' &MBR1)
             OVRDBF     FILE(WRKMPY) MBR(&MBR1)
             OVRDBF     FILE(WRKMPYL1) MBR(&MBR1)
/*                                                                   */
             CALL       PGM(ADDMBR) PARM('WRKPAY' &MBR1)
/*                                                                   */
/* add on 1/7/09 for deposit to AP process                           */
             CALL       PGM(ADDLFMBR) PARM('WRKPAYL1' 'WRKPAY' &MBR1)
             OVRDBF     FILE(WRKPAY) MBR(&MBR1)
             OVRDBF     FILE(WRKPAYL1) MBR(&MBR1)
/*                                                                   */
             CALL       PGM(ADDMBR) PARM('WRKSCH' &MBR1)
             OVRDBF     FILE(WRKSCH) MBR(&MBR1)
/*                                                                   */
/*  03/06/09 add WRKDBT to take deposit transfer school              */
/*                                                                   */
             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKDBTL7' 'WRKDBT' &MBR1)
             OVRDBF     FILE(WRKDBT) MBR(&MBR1)
             OVRDBF     FILE(WRKDBTL7) MBR(&MBR1)
/*                                                                   */
             CALL       PGM(SST608) PARM(&INNBR &TARGET &CLASSF +
                          &SEQ# &KEY2)
             IF         COND(&KEY2 *EQ 'NK') THEN(GOTO CMDLBL(ENDALL))

             DLTOVR     FILE(*ALL)

/* FINALLY SUBMIT THE AUDIT FILE CREATION PROCESS */
     /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
     /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             SBMJOB     CMD(CALL PGM(SPM522JQ) PARM(&MBR1)) +
                   JOB(SPM522JQ) JOBQ(&RUNQ)
             SBMJOB     CMD(CALL PGM(SEN501JQ) PARM(&MBR1)) +
                   JOB(SEN501JQ) JOBQ(&RUNQ)

/*                                                                   */
/* date: 26/04/2005  add printing of confirmation slip if 'Y'      */
             IF         COND(&CONF *EQ 'Y') THEN(DO)
             OVRDBF     FILE(WRKDBA) MBR(&MBR1)
             CALL       PGM(SST744)
             DLTOVR     FILE(WRKDBA)
             ENDDO


/* Clear work file and return to START */
             CALL       ZAPMBR ('WRKDBA' &MBR1)
             CALL       ZAPMBR ('WRKMPYL1' &MBR1)
             CALL       ZAPMBR ('WRKMPY' &MBR1)
             CALL       ZAPMBR ('WRKPAYL1' &MBR1)
             CALL       ZAPMBR ('WRKPAY' &MBR1)
             CALL       ZAPMBR ('WRKDBTL7' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             GOTO       CMDLBL(START)
             ENDDO

 END:

 ENDALL:     ENDPGM
