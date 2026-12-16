/*===================================================================*/
/*  Program     :  SST858CL                                          */
/*  Created By  :  Janice Tay                                        */
/*  Created Date:  12 Nov 2009                                       */
/*===================================================================*/
/*  Date     Name     Description                                    */
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST858')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&KEY1)   TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY2)   TYPE(*CHAR) LEN(2)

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
/*  Cancel On Demand Class Registration - before payment             */
/*===================================================================*/
/*                                                                   */
 START:      CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSST' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSCH' &MBR1)
             OVRDBF     FILE(WRKSST) MBR(&MBR1)
             OVRDBF     FILE(WRKSCH) MBR(&MBR1)
/*                                                                   */
             CALL       PGM(SST858) PARM(&KEY1)
             IF         COND(&KEY1 *EQ 'KA') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKSST'   &MBR1)
             CALL       ZAPMBR ('WRKSCH'   &MBR1)
             GOTO       ENDALL
             ENDDO

             IF         COND(&KEY1 *EQ 'KG') THEN(DO)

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
             ENDDO

 ENDALL:     ENDPGM
