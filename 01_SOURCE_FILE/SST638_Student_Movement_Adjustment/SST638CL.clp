/*  Date     Name     Description                                    */
/* 020709    TAYLH    Add WRKPAYL1 for deposit to AP    SPM844       */
/*                    Add WRKDBTL7 for deposit transfer SPM023       */
/* 190621    TAYLH    Chg backend process from *ST608 to SST995      */
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST638')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&KEY1)   TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY2)   TYPE(*CHAR) LEN(2)
             DCL        VAR(&TARGET) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CLASSF) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SEQ#) TYPE(*DEC) LEN(8 0)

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
             OVRDBF     FILE(WRKSST) MBR(&MBR1)
/*                                                                   */
             CALL       PGM(SST638) PARM(&INNBR &STRNUM &TARGET +
                          &CLASSF &SEQ# &KEY1)
             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))

             IF         COND(&KEY1 *EQ 'KG') THEN(DO)
/*                                                                   */
             CALL       PGM(ADDMBR) PARM('WRKMPY' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKMPYL1' 'WRKMPY' &MBR1)
             OVRDBF     FILE(WRKMPY) MBR(&MBR1)
             OVRDBF     FILE(WRKMPYL1) MBR(&MBR1)
/*                                                                   */
             CALL       PGM(ADDMBR) PARM('WRKPAY' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKPAYL1' 'WRKPAY' &MBR1)
             OVRDBF     FILE(WRKPAY) MBR(&MBR1)
             OVRDBF     FILE(WRKPAYL1) MBR(&MBR1)
/*                                                                   */
             CALL       PGM(ADDMBR) PARM('WRKSCH' &MBR1)
             OVRDBF     FILE(WRKSCH) MBR(&MBR1)
/*                                                                   */
             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKDBTL7' 'WRKDBT' &MBR1)
             OVRDBF     FILE(WRKDBT) MBR(&MBR1)
             OVRDBF     FILE(WRKDBTL7) MBR(&MBR1)
/*                                                                   */
/*                                                                   */
/** 190621   CALL       PGM(*ST608) PARM(&INNBR &TARGET &CLASSF +  ***/
/**                       &SEQ# &KEY2)                             ***/
/*                                                                   */
             CALL       PGM(SST995) PARM(&INNBR &TARGET &CLASSF +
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


/* Clear work file and return to START */
             CALL       ZAPMBR ('WRKMPYL1' &MBR1)
             CALL       ZAPMBR ('WRKMPY' &MBR1)
             CALL       ZAPMBR ('WRKPAYL1' &MBR1)
             CALL       ZAPMBR ('WRKPAY' &MBR1)
             CALL       ZAPMBR ('WRKDBTL7' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             CALL       ZAPMBR ('WRKSST' &MBR1)
             GOTO       CMDLBL(START)
             ENDDO

 END:        DLTOVR     FILE(WRKSST)
             CALL       ZAPMBR ('WRKSST' &MBR1)

 ENDALL:     ENDPGM
