 /********************************************************************/
 /*  Program Name  :  ARR963CL                                       */
 /*  Created On    :  16/10/2002                                     */
 /*  Created By    :  Chua Ee Shan                                   */
 /*  Description   :  to Print Customer Statement CLP                */
 /********************************************************************/
 /*  Modified On   :  11/12/2003                                     */
 /*  Modified By   :  Chua Ee Shan                                   */
 /*  Modification  :  to add incl-current-month-zero-balance option  */
 /********************************************************************/
 /** Modified On   :  23/02/2004                                    **/
 /** Modified By   :  Chua Ee Shan                                  **/
 /** Modification  :  to print customer statement using the         **/
 /**               :  infoprint format                              **/
 /********************************************************************/
 /*  Modified On  : 06/04/2005                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add parameter CUSFLG                          */
 /********************************************************************/
 /*  Modified On  : 20/04/2011                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add parameter OVRYN                           */
 /********************************************************************/
 /*  Modified On  : 27/03/2018                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add parameter last reminder date              */
 /********************************************************************/
             PGM

             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&XDATE) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XCSTYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&XCRBAL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&XNILBL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&XFINCO) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCMTH) TYPE(*CHAR) LEN(1)
             DCL        VAR(&XDORPT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&RPTTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CUSFLG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&OVRYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&LRDMYY) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&LRDMYY_C) TYPE(*CHAR) LEN(8)

             DCL        VAR(&MBRX) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TYPMBR) TYPE(*CHAR) LEN(8)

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
             CALL       PGM(ARR932) PARM(&CANCOD &RPTTYP &XDATE +
                          &XCSTYP &XCRBAL &XNILBL &XFINCO &INCMTH +
                          &CUSFLG &OVRYN &LRDMYY &XDORPT &XRUNDT +
                          &XRUNTM &TYPMBR)

             IF         COND(&CANCOD *EQ 'CANCEL  ') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO

             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             CHGVAR     VAR(&LRDMYY_C) VALUE(&LRDMYY)

             CHGVAR     VAR(&MBRX) VALUE('AG' *CAT &XDATE)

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
                          JOB(AGEING_DTA) JOBD(&JOBD) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR961JQ) +
                          PARM(&XDATE &MBRX &XDORPT)) +
                          JOB(AGEING_DTA) JOBD(&JOBD) JOBQ(&JOBQ))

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

/******      IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(ARR964JQ) +
                          PARM(&RPTTYP &XDATE &XCSTYP &XCRBAL +
                          &XNILBL &XFINCO &INCMTH &TYPMBR &MBRX)) +
                          JOB(CUST_STMTS) JOBD(&JOBD) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))+
                                                            +
             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR964JQ) +
                          PARM(&RPTTYP &XDATE &XCSTYP &XCRBAL +
                          &XNILBL &XFINCO &INCMTH &TYPMBR &MBRX)) +
                          JOB(CUST_STMTS) JOBD(&JOBD) JOBQ(&JOBQ))****/

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(ARR976JQ) +
                          PARM(&RPTTYP &XDATE &XCSTYP &XCRBAL +
                          &XNILBL &XFINCO &INCMTH &TYPMBR &MBRX +
                          &CUSFLG &OVRYN &LRDMYY_C)) JOB(CUST_STMTS) +
                          JOBD(&JOBD) JOBQ(&JOBQ) SCDDATE(&XSCHDT) +
                          SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR976JQ) +
                          PARM(&RPTTYP &XDATE &XCSTYP &XCRBAL +
                          &XNILBL &XFINCO &INCMTH &TYPMBR &MBRX +
                          &CUSFLG &OVRYN &LRDMYY_C)) JOB(CUST_STMTS) +
                          JOBD(&JOBD) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('CUST_STMTS')

END:         ENDPGM
