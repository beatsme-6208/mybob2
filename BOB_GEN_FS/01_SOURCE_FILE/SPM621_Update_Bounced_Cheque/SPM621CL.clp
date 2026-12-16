/*===================================================================*/
             PGM

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SPM621')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&KEY1)   TYPE(*CHAR) LEN(2)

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
/*  Call Bounced Cheque Program                                      */
/*===================================================================*/
 START:      CALL       PGM(MBRGET) PARM(&MBR1)
/*                                                                   */
             CALL       PGM(ADDMBR) PARM('WRKSPM' &MBR1)
             OVRDBF     FILE(WRKSPM) MBR(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSCH' &MBR1)
             OVRDBF     FILE(WRKSCH) MBR(&MBR1)

             CALL       PGM(SPM621) PARM(&INNBR  &KEY1)
             IF         COND(&KEY1 *EQ 'NK') THEN(GOTO CMDLBL(ENDALL))
             DLTOVR     FILE(WRKSCH)
             DLTOVR     FILE(WRKSPM)

/* IF USER ENTER RETURN, THEN CLEAR FILES & EXIT PROGRAM  */
             IF         COND(&KEY1 *EQ 'KA') THEN(DO)
             CALL       ZAPMBR ('WRKSCH' &MBR1)
             CALL       ZAPMBR ('WRKSPM' &MBR1)
             GOTO CMDLBL(ENDALL)
             ENDDO

/* FINALLY SUBMIT THE AUDIT FILE CREATION PROCESS */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             SBMJOB     CMD(CALL PGM(SPM629JQ) PARM(&MBR1)) +
                   JOB(SPM629JQ) JOBQ(&RUNQ)

    /*       CALL       PGM(SBM001) PARM('SPM629JQ' &MBR1) */

             CALL       ZAPMBR ('WRKSPM' &MBR1)
             GOTO CMDLBL(START)
 ENDALL:     ENDPGM
