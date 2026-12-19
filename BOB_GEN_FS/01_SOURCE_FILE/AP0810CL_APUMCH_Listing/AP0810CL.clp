/************************************************************/
/******                                                 *****/
/****** CREATED ON   : 06/07/93                         *****/
/****** PROGRAMMER   : CATHERINE KONG C K               *****/
/****** PROGRAM NAME : AP0810CL                         *****/
/******                                                 *****/
/************************************************************/
/****** Modified On  : 22/02/1999                       *****/
/****** Modified By  : Chua Ee Shan                     *****/
/****** Modification : to submit AP0811 (generate       *****/
/******              : report) to batch                 *****/
/************************************************************/
             /* CL TO PRINT UNMATCHED INVOICES */
             PGM

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
             DCL        VAR(&SEL) TYPE(*CHAR) LEN(1)

 AGN:        CHGVAR     VAR(&SEL) VALUE(N)
             CALL       PGM(AP0810) PARM(&SEL)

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

             SBMJOB     CMD(CALL PGM(AP0811)) JOB(UNMTCH_INV) +
                          JOBQ(&RUNQ)

             CALL       PGM(MSGJOBQ) PARM('UNMTCH_INV')

 END:        ENDPGM
