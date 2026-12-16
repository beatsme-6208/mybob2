    /******************************************************************/
    /*  YAMAHA MUSIC (ASIA) PTE LTD, INFORMATION TECHNOLOGY DIVISION  */
    /*----------------------------------------------------------------*/
    /*  PROGRAM NAME  :  ARR921CL                                     */
    /*  DESCRIPTION   :  Submit Update of Customer Master (all libs)  */
    /*  DATE WRITTEN  :  29th February 1996                           */
    /*  WRITTEN BY    :  Jacinta Kong                                 */
    /******************************************************************/
             PGM        PARM(&XCUST# &XUSER# &XMODUL &CMPLIB)

             DCL        VAR(&XCUST#) TYPE(*CHAR) LEN(9)
             DCL        VAR(&XUSER#) TYPE(*CHAR) LEN(5)
             DCL        VAR(&XMODUL) TYPE(*CHAR) LEN(3)
             DCL        VAR(&CMPLIB) TYPE(*CHAR) LEN(10)

             DCL        VAR(&PGMNAM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&QUE) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBD) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)


    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CALL       PGM(GETQJ) PARM(&QUE &JOBD &JOBQ &PGMNAM)

             SBMJOB     CMD(CALL PGM(ARR921JQ) PARM(&XCUST# &XUSER# +
                          &XMODUL &CMPLIB)) JOB(UPDAT_CUST) +
                          JOBD(&JOBD) JOBQ(&RUNQ)
      /*     CALL       PGM(MSGJOBQ) PARM('UPDAT_CUST')  */

END:         ENDPGM
