/*===================================================================*/
             PGM

             DCL        VAR(&FID) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDC) TYPE(*CHAR) LEN(3)

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC776')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&RYYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&RYYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)

             DCL        VAR(&OPT) TYPE(*CHAR) LEN(1)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)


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
             CALL       PGM(SFC776) PARM(&INNBR &FID &KEY1 &YYMM +
                        &RYYM  &XRUNDT &XRUNTM &OPT)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)
             CHGVAR     VAR(&FIDC) VALUE(&FID)
             CHGVAR     VAR(&YYMMC) VALUE(&YYMM)
             CHGVAR     VAR(&RYYMC) VALUE(&RYYM)
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

             /** to submit job as batch job **/

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(SFC777JQ) +
                          PARM(&INNBRC &FIDC &YYMMC &RYYMC &OPT)) +
                          JOB(SFC777JQ) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(SFC777JQ) +
                          PARM(&INNBRC &FIDC &YYMMC &RYYMC &OPT)) +
                          JOB(SFC777JQ) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('SFC777JQ')

 END:        ENDPGM
