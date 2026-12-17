/*===================================================================*/
             PGM

             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SPM148')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&FRYM)   TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC)  TYPE(*CHAR) LEN(6)
             DCL        VAR(&TOYM)   TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TOYMC)  TYPE(*CHAR) LEN(6)
             DCL        VAR(&ASDT)   TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ASDTC)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&WSYMTY) TYPE(*CHAR) LEN(1)
             DCL        VAR(&WDWNYN) TYPE(*CHAR) LEN(1)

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

             DCL        VAR(&MTRNUM) TYPE(*CHAR) LEN(1)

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

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)

             CALL       PGM(SPM148) PARM(&KEY1 &MTRNUM &WSYMTY +
                          &WDWNYN &FRYM &TOYM &ASDT &XRUNDT &XRUNTM)

             IF         COND(&KEY1 *EQ 'KA') THEN(DO)
             DLTOVR     FILE(WRKDLC)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             GOTO       END
             ENDDO

      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

   /* SUBMIT SCHEDULE JOB   */

             CHGVAR     VAR(&FRYMC)   VALUE(&FRYM)
             CHGVAR     VAR(&TOYMC)   VALUE(&TOYM)
             CHGVAR     VAR(&ASDTC)   VALUE(&ASDT)

             /** to submit job as batch job **/

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(SPM149JQ) +
                          PARM(&MTRNUM &WSYMTY &WDWNYN &FRYMC +
                          &TOYMC &ASDTC &MBR1)) JOB(SPM149JQ) +
                          JOBQ(&JOBQ) SCDDATE(&XSCHDT) +
                          SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(SPM149JQ) +
                          PARM(&MTRNUM &WSYMTY &WDWNYN &FRYMC +
                          &TOYMC &ASDTC &MBR1)) JOB(SPM149JQ) +
                          JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('SPM149JQ')


   /* END OF SCHEDULE JOB   */

 END:        ENDPGM
