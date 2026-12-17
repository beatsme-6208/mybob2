/*===================================================================*/
             PGM

             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&FRDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODTC) TYPE(*CHAR) LEN(8)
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


/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/

             CALL       PGM(SPM097) PARM(&FRDT &TODT     +
                                     &XRUNDT &XRUNTM &KEY1)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&FRDTC)   VALUE(&FRDT)
             CHGVAR     VAR(&TODTC)   VALUE(&TODT)
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

   /* SUBMIT SCHEDULE JOB   */


             /** to submit job as batch job **/

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(SPM098JQ) +
                          PARM(&FRDTC &TODTC)) +
                          JOB(SPM098JQ) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(SPM098JQ) +
                          PARM(&FRDTC &TODTC)) +
                          JOB(SPM098JQ) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('SPM098JQ')

   /* END OF SCHEDULE JOB   */

 END:        ENDPGM
