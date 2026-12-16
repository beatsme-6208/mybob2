/*===================================================================*/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNO) TYPE(*DEC) LEN(3 0)

             DCL        VAR(&STRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&EXMNUM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EXMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&PERIOD) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&PERC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&RTYPE) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TTCHR) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&TCHRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&TTYPE) TYPE(*CHAR) LEN(1)
             DCL        VAR(&ENER) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ENERC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SXM561')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)


/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNO &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/

             CALL       PGM(SXM561) PARM(&INNBR &STRNO &EXMNUM +
                          &PERIOD &TTCHR &TTYPE &ENER &RTYPE &KEY1)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)


             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)
             CHGVAR     VAR(&STRC) VALUE(&STRNO)
             CHGVAR     VAR(&EXMC) VALUE(&EXMNUM)
             CHGVAR     VAR(&PERC) VALUE(&PERIOD)
             CHGVAR     VAR(&TCHRC) VALUE(&TTCHR)
             CHGVAR     VAR(&ENERC) VALUE(&ENER)

             SBMJOB     CMD(CALL PGM(SXM561JQ) PARM(&INNBRC &STRC +
                          &EXMC &PERC &TCHRC &TTYPE &ENERC &RTYPE)) +
                          JOB(SXM561JQ) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SXM561JQ')


 END:        ENDPGM
/*                                                                   */
