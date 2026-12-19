/************************************************************/
/******                                                 *****/
/****** CREATED ON   : 06/07/93                         *****/
/****** PROGRAMMER   : CATHERINE KONG C K               *****/
/****** PROGRAM NAME : AP0812CL                         *****/
/******                                                 *****/
/************************************************************/
/****** Modified On  : 22/02/1999                       *****/
/****** Modified By  : Chua Ee Shan                     *****/
/****** Modification : to submit AP0813, AP0814, AP0815 *****/
/******              : generate reports) to batch       *****/
/************************************************************/
/************************************************************/
             /* INQUIRE INTO APOPEN - PROMPT FOR DATE & VENDOR TYPE */
             PGM
             DCL        VAR(&SEL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TYPE1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TYPE2) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TYPE3) TYPE(*CHAR) LEN(1)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

 AGN:        CHGVAR     VAR(&SEL) VALUE(N)
             CALL       PGM(AP0812) PARM(&SEL &TYPE1 &TYPE2 &TYPE3)

             IF         COND(&SEL *EQ 'N') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO

             IF         COND(&SEL *EQ 'R') THEN(DO)
             GOTO       CMDLBL(AGN)
             ENDDO

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             IF         COND(&TYPE1 *EQ 'X') THEN(DO)
             SBMJOB     CMD(CALL PGM(AP0813)) JOB(UNMTCH_INV) +
                          JOBQ(&RUNQ)
             ENDDO

             IF         COND(&TYPE2 *EQ 'X') THEN(DO)
             SBMJOB     CMD(CALL PGM(AP0814)) JOB(UNMTCH_INV) +
                          JOBQ(&RUNQ)
             ENDDO

             IF         COND(&TYPE3 *EQ 'X') THEN(DO)
             SBMJOB     CMD(CALL PGM(AP0815)) JOB(UNMTCH_INV) +
                          JOBQ(&RUNQ)
             ENDDO

             CALL       PGM(MSGJOBQ) PARM('UNMTCH_INV')

 END:        ENDPGM
