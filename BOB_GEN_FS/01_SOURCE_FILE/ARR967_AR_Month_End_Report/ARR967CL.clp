 /********************************************************************/
 /*  Program Name  :  ARR967CL                                       */
 /*  Created On    :  16/10/2002                                     */
 /*  Created By    :  Chua Ee Shan                                   */
 /*  Description   :  A/R Month End Report (4 in 1) CLP              */
 /*                :  (Customer Stmt/Ageing Rpt/Credit Bal Rpt CLP)  */
 /********************************************************************/
 /*  Modified On  : 06/04/2005                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add parameter CUSFLG                          */
 /********************************************************************/
 /*  Modified On  : 24/04/2013                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to add parameter SLSSTR_C                        */
 /********************************************************************/
 /*  Modified On  : 03/05/2013                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to remove SLSSTR_C, to add FSTORE & TSTORE       */
 /********************************************************************/
             PGM

             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&XDATE) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XAGDAY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&XCSNUM) TYPE(*CHAR) LEN(9)
             DCL        VAR(&XRPTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CUSFLG) TYPE(*CHAR) LEN(1)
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

 /*==================================================================*/
 /*  PROMPT THE USER FOR REPORT SELECTIONS                           */
 /*==================================================================*/

             CHGVAR     VAR(&CANCOD) VALUE('        ')
             CALL       PGM(ARR967) PARM(&CANCOD &XDATE &XAGDAY +
                          &XCSNUM &XRPTYP &CUSFLG &XRUNDT &XRUNTM)

             IF         COND(&CANCOD *EQ 'CANCEL  ') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO

             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

             CALL       PGM(GETQJ) PARM(&QUE &JOBD &JOBQ &PGMNAM)
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(9323)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(ARR967JQ) +
                          PARM(&XDATE &XAGDAY &XCSNUM &XRPTYP +
                          &CUSFLG &FSTORE &TSTORE)) JOB(CUST_STMTS) +
                          JOBD(&JOBD) JOBQ(&JOBQ) SCDDATE(&XSCHDT) +
                          SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR967JQ) +
                          PARM(&XDATE &XAGDAY &XCSNUM &XRPTYP +
                          &CUSFLG &FSTORE &TSTORE)) JOB(CUST_STMTS) +
                          JOBD(&JOBD) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('CUST_STMTS')

END:         ENDPGM
