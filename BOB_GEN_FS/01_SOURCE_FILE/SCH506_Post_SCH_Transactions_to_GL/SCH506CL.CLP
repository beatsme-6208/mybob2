/*********************************************************************/
/** Program Name  :  SCH506CL                                       **/
/** Created On    :  23rd October 2001                              **/
/** Created By    :  Chua Ee Shan                                   **/
/** Description   :  to post school transactions to g/l clp         **/
/*********************************************************************/
             PGM

             /** to declare program variables **/
             DCL        VAR(&XWAVE) TYPE(*DEC) LEN(2 0)
             DCL        VAR(&XFRDAT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XTODAT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XCMDKY) TYPE(*CHAR) LEN(6)

             DCL        VAR(&XXWAVE) TYPE(*CHAR) LEN(2)
             DCL        VAR(&XFDATE) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XTDATE) TYPE(*CHAR) LEN(6)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)

             /** to call post sch txns to g/l prompt screen **/
             CALL       PGM(SCH506) PARM(&XWAVE &XFRDAT &XTODAT +
                          &XCMDKY &XRUNDT &XRUNTM)

             /** to end program if user presses cmd 01 key **/
             IF         COND(&XCMDKY *EQ 'CANCEL') THEN(GOTO +
                          CMDLBL(END))

             /** to convert variables from dec to char **/
             CHGVAR     VAR(&XXWAVE) VALUE(&XWAVE)
             CHGVAR     VAR(&XFDATE) VALUE(&XFRDAT)
             CHGVAR     VAR(&XTDATE) VALUE(&XTODAT)
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

             CALL       PGM(GETJQ) PARM(&JOBQ)

             /** to submit job as batch job **/
             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(SCH506JQ) +
                          PARM(&XXWAVE &XFDATE &XTDATE)) +
                          JOB(SCH_GL_INT) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(SCH506JQ) +
                          PARM(&XXWAVE &XFDATE &XTDATE)) +
                          JOB(SCH_GL_INT) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('SCH_GL_INT')

 END:        ENDPGM
