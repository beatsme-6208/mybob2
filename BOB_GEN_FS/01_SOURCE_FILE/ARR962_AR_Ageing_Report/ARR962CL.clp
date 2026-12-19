 /********************************************************************/
 /*  Program Name : ARR962CL                                         */
 /*  Created On   : 14/10/2002                                       */
 /*  Created By   : Chua Ee Shan                                     */
 /*  Description  : A/R Ageing Report Calling CLP                    */
 /********************************************************************/
 /*  Modified On  : 05/04/2005                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add parameter CUSFLG                          */
 /********************************************************************/
 /*  Modified On  : 07/06/2005                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add parameter SEPBIL                          */
 /********************************************************************/
 /*  Modified On  : 11/10/2006                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to pass parameter CUSFLG to program ARR929JQ     */
 /********************************************************************/
 /*  Modified On  : 02/07/2010                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to put back printing by sales store selection    */
 /********************************************************************/
 /*  Modified On  : 06/08/2010                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add wrkdlc member for printing by sales store */
 /********************************************************************/
 /*  Modified On  : 24/04/2013                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to pass parameter SLSSTR to program ARR839JQ     */
 /********************************************************************/
 /*  Modified On  : 03/05/2013                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to remove SLSSTR, to add FSTORE & TSTORE         */
 /********************************************************************/
 /*  Modified On  : 14/10/2014                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add parameter SEL5 (by country code)          */
 /********************************************************************/
 /*  Modified On  : 08/07/2016                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add parameter CSVYN                           */
 /********************************************************************/
             PGM

             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SEL1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SEL2) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SEL3) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SEL4) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SEL5) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBRX) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SLSMBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&ANYMORE) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DATE) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XDORPT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&RPTTYP) TYPE(*CHAR) LEN(2)
             DCL        VAR(&FRMVAL1) TYPE(*CHAR) LEN(9)
             DCL        VAR(&TOVAL1) TYPE(*CHAR) LEN(9)
             DCL        VAR(&FRMVAL2) TYPE(*CHAR) LEN(9)
             DCL        VAR(&TOVAL2) TYPE(*CHAR) LEN(9)
             DCL        VAR(&FRMVAL3) TYPE(*CHAR) LEN(9)
             DCL        VAR(&TOVAL3) TYPE(*CHAR) LEN(9)
             DCL        VAR(&FRMVAL4) TYPE(*CHAR) LEN(9)
             DCL        VAR(&TOVAL4) TYPE(*CHAR) LEN(9)
             DCL        VAR(&DUMTYP) TYPE(*CHAR) LEN(1) VALUE(' ')
             DCL        VAR(&TYPRPT) TYPE(*CHAR) LEN(1) VALUE(' ')
             DCL        VAR(&XPGMTYP) TYPE(*CHAR) LEN(3) VALUE('AGE')
             DCL        VAR(&XINTCS) TYPE(*CHAR) LEN(1)
             DCL        VAR(&XINTC4) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INTYPE) TYPE(*CHAR) LEN(3) VALUE(' ')

             DCL        VAR(&DUEDAY) TYPE(*CHAR) LEN(1)
             DCL        VAR(&PRMPSL) TYPE(*CHAR) LEN(1) VALUE('N')
             DCL        VAR(&CUSFLG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SEPBIL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CSVYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FSTORE) TYPE(*CHAR) LEN(3) VALUE('000')
             DCL        VAR(&TSTORE) TYPE(*CHAR) LEN(3) VALUE('999')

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

AGAIN:     /*CHGVAR    &SEL1 ' ' */
           /*CHGVAR    &SEL2 ' ' */
           /*CHGVAR    &SEL3 ' ' */
           /*CHGVAR    &SEL4 ' ' */
             CHGVAR     VAR(&CANCOD) VALUE('        ')
/**********  CALL       PGM(ARR832) PARM(&CANCOD &SEL1 &SEL2 &SEL3 +
                          &SEL4 &DATE &XDORPT &XPGMTYP &DUEDAY +
                          &PRMPSL &XRUNDT &XRUNTM)**********/
/***         CALL       PGM(ARR832) PARM(&CANCOD &SEL1 &SEL2 &SEL3 +
                          &SEL4 &DATE &XDORPT &XPGMTYP &DUEDAY +
                          &PRMPSL &CUSFLG &SEPBIL &XRUNDT &XRUNTM)***/
             CALL       PGM(ARR832) PARM(&CANCOD &SEL1 &SEL2 &SEL3 +
                          &SEL4 &SEL5 &DATE &XDORPT &XPGMTYP +
                          &DUEDAY &PRMPSL &CUSFLG &SEPBIL &CSVYN +
                          &XRUNDT &XRUNTM)

             CHGVAR     VAR(&MBRX) VALUE('AG' *CAT &DATE)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBRX)
             OVRDBF     FILE(WRKDLC) MBR(&MBRX)

             IF         COND(&CANCOD *EQ 'CANCEL  ') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('WRKDLC' &MBRX)
             GOTO       CMDLBL(END)
             ENDDO

             IF         COND(&SEL5 *EQ 'X') THEN(CALL PGM(ZAPMBR) +
                          PARM('WRKDLC' &MBRX))

 /*==================================================================*/
 /*  SELECT A/R AGEING BY CUSTOMER                                   */
 /*==================================================================*/

             IF         COND(&SEL1 *EQ 'X') THEN(DO)

             CALL       PGM(ARR833) PARM(&CANCOD &FRMVAL1 &TOVAL1 +
                          &XINTCS &XPGMTYP)

             IF         COND(&CANCOD *EQ 'CANCEL  ') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('WRKDLC' &MBRX)
             GOTO       CMDLBL(AGAIN)
             ENDDO
             ENDDO      /*  &SEL1 *EQ 'X'  */

 /*==================================================================*/
 /*  SELECT A/R AGEING BY CUSTOMER TYPE                              */
 /*==================================================================*/

             IF         COND(&SEL2 *EQ 'X') THEN(DO)

             CALL       PGM(ARR835) PARM(&CANCOD &FRMVAL2 &TOVAL2 +
                          &DUMTYP &XPGMTYP)

             IF         COND(&CANCOD *EQ 'CANCEL  ') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('WRKDLC' &MBRX)
             GOTO       CMDLBL(AGAIN)
             ENDDO

             CHGVAR     VAR(&TYPRPT) VALUE(&DUMTYP)

             ENDDO      /*  &SEL2 *EQ 'X'  */

 /*==================================================================*/
 /*  SELECT A/R AGEING BY CUSTOMER SALESPERSON                       */
 /*==================================================================*/

             IF         COND(&SEL4 *EQ 'X') THEN(DO)

             CALL       PGM(ARR839) PARM(&CANCOD &FRMVAL4 &TOVAL4 +
                          &DUMTYP &XINTC4 &SLSMBR &XPGMTYP)

             IF         COND(&CANCOD *EQ 'CANCEL  ') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('WRKDLC' &MBRX)
             GOTO       CMDLBL(AGAIN)
             ENDDO

             CHGVAR     VAR(&TYPRPT) VALUE(&DUMTYP)

             ENDDO      /*  &SEL4 *EQ 'X'  */

 /*==================================================================*/
 /*  SELECT A/R AGEING BY CUSTOMER SALES STORE                       */
 /*==================================================================*/

             IF         COND(&SEL3 *EQ 'X') THEN(DO)

             CALL       PGM(ARR837) PARM(&CANCOD &FRMVAL3 &TOVAL3)

             IF         COND(&CANCOD *EQ 'CANCEL  ') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('WRKDLC' &MBRX)
             GOTO       CMDLBL(AGAIN)
             ENDDO

             ENDDO      /*  &SEL3 *EQ 'X'  */

             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

 /*==================================================================*/
 /*  COPY ALL THE RECORDS IN ARCNTRLF TO ARAGEF                      */
 /*==================================================================*/
/***         IF         COND((&SEL1 *EQ 'X') *OR (&SEL2 *EQ 'X') *OR +
                       (&SEL3 *EQ 'X') *OR (&SEL4 *EQ 'X')) THEN(DO)**/
             IF         COND((&SEL1 *EQ 'X') *OR (&SEL2 *EQ 'X') *OR +
                          (&SEL3 *EQ 'X') *OR (&SEL4 *EQ 'X') *OR +
                          (&SEL5 *EQ 'X')) THEN(DO)

             CHGVAR     VAR(&MBRX) VALUE('AG' *CAT &DATE)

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
                          PARM(&DATE &MBRX &XDORPT)) +
                          JOB(AGEING_DTA) JOBD(&JOBD) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR961JQ) PARM(&DATE +
                          &MBRX &XDORPT)) JOB(AGEING_DTA) +
                          JOBD(&JOBD) JOBQ(&JOBQ))

             ENDDO      /*  &XSEL1 / &XSEL2 / &XSEL3 / &XSEL4  */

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

 /*  SELECT A/R AGEING BY CUSTOMER                                   */
             IF         COND(&SEL1 *EQ 'X') THEN(DO)

             CHGVAR     VAR(&ANYMORE) VALUE('N')
             IF         COND((&SEL2 *EQ 'X') *OR (&SEL3 *EQ 'X') *OR +
                          (&SEL4 *EQ 'X')) THEN(DO)
             CHGVAR     VAR(&ANYMORE) VALUE('Y')
             ENDDO

             IF         COND(&XINTCS *EQ 'N') THEN(CHGVAR +
                          VAR(&RPTTYP) VALUE('CS')) /* Customer Rpt */
             ELSE       CMD(CHGVAR VAR(&RPTTYP) VALUE('CI')) +
                        /* Separate 'INT' Customers */

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(ARR839JQ) +
                          PARM(&DATE &MBRX &ANYMORE &RPTTYP +
                          &FRMVAL1 &TOVAL1 &TYPRPT &INTYPE &CUSFLG +
                          &SEPBIL &CSVYN &FSTORE &TSTORE)) +
                          JOB(AGERPT_CUS) JOBD(&JOBD) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR839JQ) PARM(&DATE +
                          &MBRX &ANYMORE &RPTTYP &FRMVAL1 &TOVAL1 +
                          &TYPRPT &INTYPE &CUSFLG &SEPBIL &CSVYN +
                          &FSTORE &TSTORE)) JOB(AGERPT_CUS) +
                          JOBD(&JOBD) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('AGERPT_CUS')
             ENDDO      /*  &SEL1 *EQ 'X'  */

 /*  SELECT A/R AGEING BY CUSTOMER TYPE                              */
             IF         COND(&SEL2 *EQ 'X') THEN(DO)

             CHGVAR     VAR(&ANYMORE) VALUE('N')
             CHGVAR     VAR(&RPTTYP) VALUE('CT')
             IF         COND((&SEL3 *EQ 'X') *OR (&SEL4 *EQ 'X')) +
                          THEN(DO)
             CHGVAR     VAR(&ANYMORE) VALUE('Y')
             ENDDO

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(ARR839JQ) +
                          PARM(&DATE &MBRX &ANYMORE &RPTTYP +
                          &FRMVAL2 &TOVAL2 &TYPRPT &INTYPE &CUSFLG +
                          &SEPBIL &CSVYN &FSTORE &TSTORE)) +
                          JOB(AGERPT_TYP) JOBD(&JOBD) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR839JQ) PARM(&DATE +
                          &MBRX &ANYMORE &RPTTYP &FRMVAL2 &TOVAL2 +
                          &TYPRPT &INTYPE &CUSFLG &SEPBIL &CSVYN +
                          &FSTORE &TSTORE)) JOB(AGERPT_TYP) +
                          JOBD(&JOBD) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('AGERPT_TYP')
             ENDDO      /*  &SEL2 *EQ 'X'  */

 /*  SELECT A/R AGEING BY CUSTOMER SALESPERSON                       */
             IF         COND(&SEL4 *EQ 'X') THEN(DO)

             CHGVAR     VAR(&ANYMORE) VALUE('N')
             CHGVAR     VAR(&RPTTYP) VALUE('SL')

             IF         COND(&SLSMBR *EQ '        ') THEN(DO)
             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(ARR839JQ) +
                          PARM(&DATE &MBRX &ANYMORE &RPTTYP +
                          &FRMVAL4 &TOVAL4 &TYPRPT &INTYPE &CUSFLG +
                          &SEPBIL &CSVYN &FSTORE &TSTORE)) +
                          JOB(AGERPT_SLS) JOBD(&JOBD) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR839JQ) PARM(&DATE +
                          &MBRX &ANYMORE &RPTTYP &FRMVAL4 &TOVAL4 +
                          &TYPRPT &INTYPE &CUSFLG &SEPBIL &CSVYN +
                          &FSTORE &TSTORE)) JOB(AGERPT_SLS) +
                          JOBD(&JOBD) JOBQ(&JOBQ))
             ENDDO      /* &SLSMBR *EQ ' ' */

             ELSE       CMD(DO)

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(ARR929JQ) +
                          PARM(&DATE &MBRX &ANYMORE &RPTTYP &TYPRPT +
                          &CUSFLG &SLSMBR)) JOB(AGERPT_SLS) +
                          JOBD(&JOBD) JOBQ(&JOBQ) SCDDATE(&XSCHDT) +
                          SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR929JQ) PARM(&DATE +
                          &MBRX &ANYMORE &RPTTYP &TYPRPT &CUSFLG +
                          &SLSMBR)) JOB(AGERPT_SLS) JOBD(&JOBD) +
                          JOBQ(&JOBQ))
             ENDDO      /* &SLSMBR *NE *NULL */

             CALL       PGM(MSGJOBQ) PARM('AGERPT_SLS')
             ENDDO      /*  &SEL4 *EQ 'X'  */

 /*  SELECT A/R AGEING BY CUSTOMER SALES STORE                       */
             IF         COND(&SEL3 *EQ 'X') THEN(DO)

             CHGVAR     VAR(&ANYMORE) VALUE('N')
             CHGVAR     VAR(&RPTTYP) VALUE('ST')
             IF         COND(&SEL4 *EQ 'X') THEN(DO)
             CHGVAR     VAR(&ANYMORE) VALUE('Y')
             ENDDO

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(ARR839JQ) +
                          PARM(&DATE &MBRX &ANYMORE &RPTTYP +
                          &FRMVAL3 &TOVAL3 &TYPRPT &INTYPE &CUSFLG +
                          &SEPBIL &CSVYN &FSTORE &TSTORE)) +
                          JOB(AGERPT_STR) JOBD(&JOBD) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR839JQ) PARM(&DATE +
                          &MBRX &ANYMORE &RPTTYP &FRMVAL3 &TOVAL3 +
                          &TYPRPT &INTYPE &CUSFLG &SEPBIL &CSVYN +
                          &FSTORE &TSTORE)) JOB(AGERPT_STR) +
                          JOBD(&JOBD) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('AGERPT_STR')
             ENDDO      /*  &SEL3 *EQ 'X'  */

 /*  SELECT A/R AGEING BY COUNTRY CODE                               */
             IF         COND(&SEL5 *EQ 'X') THEN(DO)

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(ARR962JQ) +
                          PARM(&DATE &MBRX &CUSFLG)) +
                          JOB(AGERPT_CTY) JOBD(&JOBD) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR962JQ) PARM(&DATE +
                          &MBRX &CUSFLG)) JOB(AGERPT_CTY) +
                          JOBD(&JOBD) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('AGERPT_CTY')
             ENDDO      /*  &SEL5 *EQ 'X'  */

END:         ENDPGM
