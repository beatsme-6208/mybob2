/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('STC548')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&PYYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PYYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&ADDFLG) TYPE(*CHAR) LEN(1)

             DCL        VAR(&STR#) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&STR#C) TYPE(*CHAR) LEN(3)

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
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/
             CALL       PGM(STC548) PARM(&INNBR &PYYMM &ADDFLG &STR# +
                          &KEY1)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&PYYMMC) VALUE(&PYYMM)

             IF         COND(&STR# *EQ 0) THEN(DO)
             CHGVAR     VAR(&STR#C) VALUE(' ')
             ENDDO
             IF         COND(&STR# *NE 0) THEN(DO)
             CHGVAR     VAR(&STR#C) VALUE(&STR#)
             ENDDO

             IF         COND(&STR#C *EQ ' ') THEN(DO)
             SBMJOB     CMD(CALL PGM(STC540JQ) PARM(&PYYMMC +
                          &ADDFLG)) JOB(STC540JQ) JOBQ(&JOBQ)
             CALL       PGM(MSGJOBQ) PARM('STC540JQ')
             GOTO       CMDLBL(END)
             ENDDO

             IF         COND(&STR#C *NE ' ') THEN(DO)
             SBMJOB     CMD(CALL PGM(STC703JQ) PARM(&PYYMMC +
                          &STR#C &ADDFLG)) JOB(STC703JQ) JOBQ(&JOBQ)
             CALL       PGM(MSGJOBQ) PARM('STC703JQ')
             ENDDO

 END:        ENDPGM
