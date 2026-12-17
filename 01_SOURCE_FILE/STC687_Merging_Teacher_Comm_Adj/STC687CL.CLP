/*===================================================================*/
/* Date    Name    Description                                       */
/* 301018  TAYLH   Add STC857 - View Teacher Referral Commission B4 */
/*                 payment                                          */
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('STC687')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&ADJYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&AYM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&WSTS)  TYPE(*CHAR) LEN(2)
             DCL        VAR(&WSTS2) TYPE(*CHAR) LEN(2)

/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/
             CALL       PGM(STC854) PARM(&ADJYM &WSTS)
             IF         COND(&WSTS *EQ 'KA') THEN(GOTO CMDLBL(END))

             CALL       PGM(STC857) PARM(&ADJYM &WSTS2)
             IF         COND(&WSTS2 *EQ 'KA') THEN(GOTO CMDLBL(END))

             CALL       PGM(STC687) PARM(&INNBR &KEY1 &ADJYM)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))

      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&AYM) VALUE(&ADJYM)

             SBMJOB     CMD(CALL PGM(STC553JQ) PARM(&AYM)) +
                          JOB(STC553) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('STC553JQ')

 END:        ENDPGM
