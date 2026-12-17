 /********************************************************************/
 /*****  PROGRAM NAME :  SGM594CL                                *****/
 /*****  DESCRIPTION  :  Print Course Unit Subject Details List  *****/
 /*****  DATE WRITTEN :  15/12/2000                              *****/
 /*****  WRITTEN BY   :  Janice Tay                              *****/
 /********************************************************************/
             PGM

             DCL        VAR(&XCMDKY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&XGUNUM) TYPE(*DEC) LEN(6 0)

             DCL        VAR(&ZGUNUM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&PGMNAM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&QUE) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBD) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)


             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

 /*==================================================================*/
 /*  PROMPT THE USER FOR REPORT SELECTIONS                           */
 /*==================================================================*/

             CHGVAR     VAR(&XCMDKY) VALUE('  ')
             CALL       PGM(SGM594) PARM(&XCMDKY &XGUNUM)

             IF         COND(&XCMDKY *EQ 'KA') THEN(GOTO CMDLBL(END))
             CHGVAR     VAR(&ZGUNUM) VALUE(&XGUNUM)

             CALL       PGM(GETQJ) PARM(&QUE &JOBD &JOBQ &PGMNAM)
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)


             SBMJOB     CMD(CALL PGM(SGM595) PARM(&ZGUNUM))       +
                        JOB(SGM595) JOBD(&JOBD) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SGM595')

END:         ENDPGM
