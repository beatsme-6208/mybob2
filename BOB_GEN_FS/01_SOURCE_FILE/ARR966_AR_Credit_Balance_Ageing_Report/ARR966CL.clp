 /********************************************************************/
 /*  Program Name  :  ARR966CL                                       */
 /*  Created On    :  16/10/2002                                     */
 /*  Created By    :  Chua Ee Shan                                   */
 /*  Description   :  A/R Credit Balance Ageing Report CLP           */
 /********************************************************************/
 /*  Modified On  : 06/04/2005                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add parameter CUSFLG                          */
 /********************************************************************/
 /*  Modified On  : 09/06/2005                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add parameter SEPBIL                          */
 /********************************************************************/
 /*  Modified On  : 24/04/2013                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add parameter SLSSTR                          */
 /********************************************************************/
 /*  Modified On  : 03/05/2013                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to remove SLSSTR, to add FSTORE & TSTORE         */
 /********************************************************************/
 /*  Modified On  : 08/07/2016                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add parameter CSVYN                           */
 /********************************************************************/
             PGM

             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&FRMVAL1) TYPE(*CHAR) LEN(9)
             DCL        VAR(&TOVAL1) TYPE(*CHAR) LEN(9)
             DCL        VAR(&XDATE) TYPE(*CHAR) LEN(6)
             DCL        VAR(&MBRX) TYPE(*CHAR) LEN(8)
             DCL        VAR(&ANYMORE) TYPE(*CHAR) LEN(1) VALUE('N')
             DCL        VAR(&RPTTYP) TYPE(*CHAR) LEN(2) VALUE('CB')
             DCL        VAR(&TYPRPT) TYPE(*CHAR) LEN(1) VALUE(' ')
             DCL        VAR(&XDORPT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INTYPE) TYPE(*CHAR) LEN(3)
             DCL        VAR(&CUSFLG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SEPBIL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CSVYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FSTORE) TYPE(*CHAR) LEN(3)
             DCL        VAR(&TSTORE) TYPE(*CHAR) LEN(3)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&PGMNAM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&QUE) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBD) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&YRCUR_C) TYPE(*CHAR) LEN(3)
             DCL        VAR(&YRCUR_D) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&YRNXT_C) TYPE(*CHAR) LEN(2)
             DCL        VAR(&YRNXT_D) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&YRNXT_2D) TYPE(*DEC) LEN(2 0)
             DCL        VAR(&XRUNDT_C) TYPE(*CHAR) LEN(6)
             DCL        VAR(&OTTIME) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&DATEJDEC) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&DATEJCHAR) TYPE(*CHAR) LEN(5)

 /*==================================================================*/
 /*  PROMPT THE USER FOR REPORT SELECTIONS                           */
 /*==================================================================*/
             CHGVAR     VAR(&CANCOD) VALUE('        ')
/*********   CALL       PGM(ARR883) PARM(&CANCOD &FRMVAL1 &TOVAL1 +
                          &XDORPT &INTYPE &XDATE &XRUNDT &XRUNTM)****/
             CALL       PGM(ARR883) PARM(&CANCOD &FRMVAL1 &TOVAL1 +
                          &XDORPT &INTYPE &CUSFLG &SEPBIL &FSTORE +
                          &TSTORE &XDATE &XRUNDT &XRUNTM)

             IF         COND(&CANCOD *EQ 'CANCEL  ') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO

             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

 /*==================================================================*/
 /*  COPY ALL THE RECORDS IN ARCNTRLF TO ARAGEF                      */
 /*==================================================================*/
             CHGVAR     VAR(&MBRX) VALUE('AG' *CAT &XDATE)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBRX)
             OVRDBF     FILE(WRKDLC) MBR(&MBRX)

             CALL       PGM(GETQJ) PARM(&QUE &JOBD &JOBQ &PGMNAM)
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(9323)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(ARR961JQ) +
                          PARM(&XDATE &MBRX &XDORPT)) +
                          JOB(CR_BAL_DTA) JOBD(&JOBD) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR961JQ) +
                          PARM(&XDATE &MBRX &XDORPT)) +
                          JOB(CR_BAL_DTA) JOBD(&JOBD) JOBQ(&JOBQ))

 /*==================================================================*/
 /*  SUBMIT THE BATCH JOB TO PRINT THE REPORT                        */
 /*==================================================================*/

             /** add 1 sec to the scheduled time of 2nd submit job **/
             CALL       PGM(TIM500) PARM(&XRUNTM &OTTIME)

             IF         COND(&OTTIME *EQ 000000) THEN(DO)
             CHGVAR     VAR(&XRUNDT_C) VALUE(&XRUNDT)
             CVTDAT     DATE(&XRUNDT_C) TOVAR(&DATEJCHAR) +
                          FROMFMT(*DMY) TOFMT(*JUL) TOSEP(*NONE)
             CHGVAR     VAR(&DATEJDEC) VALUE(&DATEJCHAR)
             CHGVAR     VAR(&DATEJDEC) VALUE(&DATEJDEC + 1)
             CHGVAR     VAR(&DATEJCHAR) VALUE(&DATEJDEC)
             CVTDAT     DATE(&DATEJCHAR) TOVAR(&XRUNDT_C) +
                          FROMFMT(*JUL) TOFMT(*DMY) TOSEP(*NONE)

             MONMSG     MSGID(CPF0555) EXEC(DO)
             CHGVAR     VAR(&YRCUR_C) VALUE(%SST(&DATEJCHAR 1 2))
             CHGVAR     VAR(&YRCUR_D) VALUE(&YRCUR_C)
             CHGVAR     VAR(&YRNXT_D) VALUE(&YRCUR_D + 1)
             IF         COND(&YRNXT_D *GE 100) THEN(CHGVAR +
                          VAR(&YRNXT_2D) VALUE(&YRNXT_D - 100))
             ELSE       CMD(CHGVAR VAR(&YRNXT_2D) VALUE(&YRNXT_D))
             CHGVAR     VAR(&YRNXT_C) VALUE(&YRNXT_2D)
             CHGVAR     VAR(&XRUNDT_C) VALUE('0101' || &YRNXT_C)
             ENDDO

             CHGVAR     VAR(&XRUNDT) VALUE(&XRUNDT_C)
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             ENDDO

             CHGVAR     VAR(&XSCHTM) VALUE(&OTTIME)

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(ARR839JQ) +
                          PARM(&XDATE &MBRX &ANYMORE &RPTTYP +
                          &FRMVAL1 &TOVAL1 &TYPRPT &INTYPE &CUSFLG +
                          &SEPBIL &CSVYN &FSTORE &TSTORE)) +
                          JOB(CR_BAL_RPT) JOBD(&JOBD) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR839JQ) +
                          PARM(&XDATE &MBRX &ANYMORE &RPTTYP +
                          &FRMVAL1 &TOVAL1 &TYPRPT &INTYPE &CUSFLG +
                          &SEPBIL &CSVYN &FSTORE &TSTORE)) +
                          JOB(CR_BAL_RPT) JOBD(&JOBD) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('CR_BAL_RPT')

END:         ENDPGM
