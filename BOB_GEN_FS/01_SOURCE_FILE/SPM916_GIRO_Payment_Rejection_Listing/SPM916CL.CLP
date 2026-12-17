/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&SCHDTE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&SCHDTEC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&VALUED) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&VALUEDC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5 0) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&STRNO) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&STRNOC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&BTCH#) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&BTCH#C) TYPE(*CHAR) LEN(5)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SPM916')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)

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
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Calling Printing Program                                        */
/*===================================================================*/

             CALL       PGM(SPM916) PARM(&INNBR &SCHDTE &VALUED +
                          &STRNO &KEY1 &BTCH#)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)
             CHGVAR     VAR(&SCHDTEC) VALUE(&SCHDTE)
             CHGVAR     VAR(&VALUEDC) VALUE(&VALUED)
             CHGVAR     VAR(&STRNOC) VALUE(&STRNO)
             CHGVAR     VAR(&BTCH#C) VALUE(&BTCH#)

             SBMJOB     CMD(CALL PGM(SPM917) PARM(&INNBRC &SCHDTEC +
                          &VALUEDC &STRNOC &BTCH#C)) JOB(SPM917) +
                          JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SPM917')


 END:        ENDPGM
