/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SPM738')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&PDMY) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&PDMYC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&PMTH) TYPE(*DEC) LEN(2 0)
             DCL        VAR(&PMTHC) TYPE(*CHAR) LEN(2)
             DCL        VAR(&STR#) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&STR#C) TYPE(*CHAR) LEN(3)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)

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
             DCL        VAR(&SEL1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SEL2) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SEL3) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SEL4) TYPE(*CHAR) LEN(1)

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

             CALL       PGM(SPM738) PARM(&INNBR &KEY1 &PDMY &PMTH +
                          &STR# &XRUNDT &XRUNTM)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)
             CHGVAR     VAR(&PDMYC) VALUE(&PDMY)
             CHGVAR     VAR(&PMTHC) VALUE(&PMTH)
             CHGVAR     VAR(&STR#C) VALUE(&STR#)
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

   /* SUBMIT SCHEDULE JOB   */


             /** to submit job as batch job **/

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(SPM747JQ) +
                          PARM(&INNBRC &PDMYC &PMTHC &STR#C)) +
                          JOB(SPM747JQ) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))


             ELSE       CMD(SBMJOB CMD(CALL PGM(SPM747CL) +
                          PARM(&INNBRC &PDMYC &PMTHC &STR#C)) +
                          JOB(SPM747CL) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('SPM747CL')

   /* END OF SCHEDULE JOB   */


 END:        ENDPGM
