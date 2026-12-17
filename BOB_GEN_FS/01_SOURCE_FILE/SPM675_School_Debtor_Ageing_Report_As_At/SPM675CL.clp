/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SPM675')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&CKEY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&PDMY) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&PDMYC) TYPE(*CHAR) LEN(8)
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

             DCL        VAR(&ASEL4) TYPE(*CHAR) LEN(1) VALUE('N')

             DCL        VAR(&WK1F8) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&WK1T8) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&WK2F8) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&WK2T8) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&WK3F8) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&WK3T8) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&WK4F8) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&WK4T8) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&WK5F8) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&WK5T8) TYPE(*DEC) LEN(8 0)

             DCL        VAR(&WK1FC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&WK1TC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&WK2FC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&WK2TC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&WK3FC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&WK3TC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&WK4FC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&WK4TC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&WK5FC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&WK5TC) TYPE(*CHAR) LEN(8)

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

             CALL       PGM(SPM675) PARM(&INNBR &KEY1 &PDMY &SEL1 +
                          &SEL2 &SEL3 &SEL4 &XRUNDT &XRUNTM)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))

             IF         COND(&SEL4 *EQ 'Y') THEN(DO)
             CALL       PGM(SPM126) PARM(&INNBR &CKEY &PDMY &WK1F8 +
                          &WK1T8 &WK2F8 &WK2T8 &WK3F8 &WK3T8 &WK4F8 +
                          &WK4T8 &WK5F8 &WK5T8)

             IF         COND(&CKEY *EQ 'KA') THEN(GOTO CMDLBL(NXTX))

             CHGVAR     VAR(&ASEL4) VALUE('Y')
             CHGVAR     VAR(&WK1FC) VALUE(&WK1F8)
             CHGVAR     VAR(&WK1TC) VALUE(&WK1T8)
             CHGVAR     VAR(&WK2FC) VALUE(&WK2F8)
             CHGVAR     VAR(&WK2TC) VALUE(&WK2T8)
             CHGVAR     VAR(&WK3FC) VALUE(&WK3F8)
             CHGVAR     VAR(&WK3TC) VALUE(&WK3T8)
             CHGVAR     VAR(&WK4FC) VALUE(&WK4F8)
             CHGVAR     VAR(&WK4TC) VALUE(&WK4T8)
             CHGVAR     VAR(&WK5FC) VALUE(&WK5F8)
             CHGVAR     VAR(&WK5TC) VALUE(&WK5T8)

             ENDDO
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
 NXTX:
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)
             CHGVAR     VAR(&PDMYC) VALUE(&PDMY)
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

   /* SUBMIT SCHEDULE JOB   */

             /** to submit job as batch job **/

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(SPM676JQ) +
                          PARM(&INNBRC &PDMYC &SEL1 &SEL2 &SEL3 +
                          &ASEL4 &WK1FC &WK1TC &WK2FC &WK2TC &WK3FC +
                          &WK3TC &WK4FC &WK4TC &WK5FC &WK5FC)) +
                          JOB(SPM676JQ) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))


             ELSE       CMD(SBMJOB CMD(CALL PGM(SPM676CL) +
                          PARM(&INNBRC &PDMYC &SEL1 &SEL2 &SEL3 +
                          &ASEL4 &WK1FC &WK1TC &WK2FC &WK2TC &WK3FC +
                          &WK3TC &WK4FC &WK4TC &WK5FC &WK5FC)) +
                          JOB(SPM676CL) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('SPM676CL')

   /* END OF SCHEDULE JOB   */


 END:        ENDPGM
