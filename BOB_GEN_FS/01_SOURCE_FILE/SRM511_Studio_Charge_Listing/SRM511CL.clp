 /********************************************************************/
 /*****  PROGRAM NAME :  SRM511CL                                *****/
 /*****  DESCRIPTION  :  Print Studio Booking Charge Listing     *****/
 /*****  DATE WRITTEN :  17th Nov 2000                           *****/
 /*****  WRITTEN BY   :  Janice Tay                              *****/
 /********************************************************************/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SRM511')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&XCMDKY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&XTDSTR) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&XSTSF)  TYPE(*CHAR) LEN(1)

             DCL        VAR(&ZTDSTR) TYPE(*CHAR) LEN(3)
             DCL        VAR(&ZTDNUM) TYPE(*CHAR) LEN(3)
             DCL        VAR(&ZUSRID) TYPE(*CHAR) LEN(5)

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

/*===================================================================*/
/*  Retrieve User ID                                                 */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
 /*==================================================================*/
 /*  PROMPT THE USER FOR REPORT SELECTIONS                           */
 /*==================================================================*/

             CHGVAR     VAR(&XCMDKY) VALUE('  ')
             CALL       PGM(SRM511) PARM(&XCMDKY &XTDSTR  +
                          &XSTSF &INNBR)

             IF         COND(&XCMDKY *EQ 'KA') THEN(GOTO CMDLBL(END))
             CHGVAR     VAR(&ZTDSTR) VALUE(&XTDSTR)
             CHGVAR     VAR(&ZUSRID) VALUE(&INNBR)

             CALL       PGM(GETQJ) PARM(&QUE &JOBD &JOBQ &PGMNAM)
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             SBMJOB     CMD(CALL PGM(SRM512) PARM(&ZTDSTR &ZUSRID +
                        &XSTSF)) JOB(SRM512) JOBD(&JOBD) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SRM512')

END:         ENDPGM