/*===================================================================*/
             PGM

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&KEY1)   TYPE(*CHAR) LEN(2)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

/*                                                                   */
/*===================================================================*/
/*  Call Program                                                     */
/*===================================================================*/
/*                                                                   */
 START:      CALL       PGM(MBRGET) PARM(&MBR1)
/*                                                                   */
             CALL       PGM(ADDMBR) PARM('WRKSCH' &MBR1)
             OVRDBF     FILE(WRKSCH) MBR(&MBR1)
/*                                                                   */
             CALL       PGM(SPM729) PARM(&KEY1)
/*                                                                   */
             DLTOVR     FILE(*ALL)
/*                                                                   */
             IF         COND(&KEY1 *EQ 'KA') THEN(DO)
             CALL       ZAPMBR ('WRKSCH' &MBR1)
             GOTO       CMDLBL(ENDALL)
             ENDDO
             IF         COND(&KEY1 *EQ 'KG') THEN(DO)


/* FINALLY SUBMIT THE AUDIT FILE CREATION PROCESS */
    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             SBMJOB     CMD(CALL PGM(SPM522JQ) PARM(&MBR1)) +
                   JOB(SPM522JQ) JOBQ(&RUNQ)
             GOTO       CMDLBL(START)
             ENDDO


 ENDALL:     ENDPGM
