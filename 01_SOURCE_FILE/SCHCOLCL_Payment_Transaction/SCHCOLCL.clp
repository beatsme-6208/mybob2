/*********************************************************************/
/** Program Name  :  SCHCOLCL                                       **/
/** Modified On   :  2nd December 2008                              **/
/** Modified By   :  TeeCH                                          **/
/** Description   :  Call SPM577CL instead of SPM577, for  school   **/
/**                  other income GSTAUD creation                   **/
/*********************************************************************/
/** Modified On   :  30 OCT 2009                                    **/
/** Modified By   :  LIM SWEE ANN                                   **/
/** Description   :  ADD IN NEW TXN 36                              **/
/*********************************************************************/
/** Modified On   :  21 JUL 2014                                    **/
/** Modified By   :  JANICE TAY                                     **/
/** Description   :  Call Discount record for on demand course      **/
/*********************************************************************/
             PGM

             DCL        VAR(&TRAN#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&INVOICE#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CUST#) TYPE(*DEC) LEN(9 0)
             DCL        VAR(&DATE) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CENT) TYPE(*DEC) LEN(1 0)
             DCL        &MBR    *CHAR 8
             DCL        &MBR1   *CHAR 8
             DCL        VAR(&SEQ#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STNUMB) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&INTIME) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CASHNO) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&STR#) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&DRAWER) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&PREDRW) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&REQYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TRANTY) TYPE(*DEC) LEN(2 0)
             DCL        VAR(&INV#) TYPE(*DEC) LEN(8 0) VALUE(0)
             DCL        VAR(&CUS#) TYPE(*DEC) LEN(9 0)
             DCL        VAR(&STU#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STU##) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&SEQ##) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&PAYTP1) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&PAYTP2) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&PAYTP3) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&PAYTP4) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&PAYTP5) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&AMT1) TYPE(*DEC) LEN(9 2)
             DCL        VAR(&AMT2) TYPE(*DEC) LEN(9 2)
             DCL        VAR(&AMT3) TYPE(*DEC) LEN(9 2)
             DCL        VAR(&AMT4) TYPE(*DEC) LEN(9 2)
             DCL        VAR(&AMT5) TYPE(*DEC) LEN(9 2)
             DCL        VAR(&TERMID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRTID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRTLOG) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&PAY#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&DRWOP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&REFUND) TYPE(*CHAR) LEN(1)
             DCL        &CATORD *CHAR 1
             DCL        &TXNTYP *CHAR 3

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&GOTREC) TYPE(*CHAR) LEN(1)

    /* ===================================== */
    /* KEY1 IS REFER TO CMD KEY FOR SCREEN 1 */
    /* KEY2 IS REFER TO CMD KEY FOR SCREEN 2 */
    /* KEY3 IS REFER TO CMD KEY FOR SCREEN 3 */
    /* KEY4 IS REFER TO CMD KEY FOR SCREEN 4 */
    /* KEY6 IS REFER TO CMD KEY FOR SOE PAYMENT */
    /* ===================================== */

             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY2) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY3) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY4) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY5) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY6) TYPE(*CHAR) LEN(2)

             CHGVAR     VAR(&REQYN) VALUE('S')
             CHGVAR     VAR(&CATORD) VALUE('N')
             CHGVAR     VAR(&TXNTYP) VALUE('SCH')

    /**/
    /*   CALL CASHIER AUTHORIATION VERFICATION  */
    /**/

 SCREEN1:    CALL       PGM(ARR805) PARM(&CASHNO &STR# &DRAWER +
                          &REQYN &TERMID &PRTID &KEY1 &PREDRW)
             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(ENDALL))
    /**/
    /*   CALL CASHIER TRANSACTION TYPE PROMPT */
    /**/

 SCREEN2:    CALL       PGM(ARR806) PARM(&CASHNO &STR# &DRAWER +
                          &TRANTY &TERMID &KEY2 &PREDRW &CATORD +
                          &TXNTYP)

             IF         COND(&KEY2 *EQ 'KA') THEN(GOTO CMDLBL(ENDALL))
             IF         COND(&KEY2 *EQ 'KF') THEN(GOTO +
                          CMDLBL(ENDPOSCL))
             IF         COND(&KEY2 *EQ 'KL') THEN(GOTO +
                          CMDLBL(ENDPROCL))
    /**/
    /*   CALL FOR PETTY CASH ENTRY */
    /**/
             IF         COND(&TRANTY *EQ 08) THEN(DO)
             CALL       PGM(ARR817) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY)
             GOTO       CMDLBL(SCREEN2)
             ENDDO

             IF         COND((&TRANTY *EQ 02) *OR (&TRANTY *EQ 03)) +
                          THEN(DO)

             /** call invoice & customer matching prompt **/
             CALL       PGM(ARR807) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &INVOICE# &CUST# &KEY6)
             IF         COND(&KEY6 *EQ 'KA') THEN(GOTO CMDLBL(SCREEN2))
             IF         COND(&KEY6 *EQ 'KG') THEN(DO)

             CHGVAR     VAR(&TRAN#) VALUE(0)
             /** call payment screen of cashiering program **/
 POSBAL:     CALL       PGM(ARR808) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &TRAN# &AMT1 &AMT2 &AMT3 +
                          &AMT4 &AMT5 &PAYTP1 &PAYTP2 &PAYTP3 +
                          &PAYTP4 &PAYTP5 &INVOICE# &CUST# &DRWOP +
                          &PRTLOG &INTIME &KEY4 &REQYN)

             IF         COND(&KEY4 *EQ 'KA') THEN(GOTO CMDLBL(SCREEN2))

             IF         COND(&KEY4 *EQ 'KG') THEN(DO)

             /** print payment & activate drawer **/
             IF         COND(&DRWOP *EQ 'Y') THEN(DO)
             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                             RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POS511)
             ENDDO

             OVRPRTF    FILE(REPPOS) RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(ARR809) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &TRAN# &AMT1 &AMT2 &AMT3 +
                          &AMT4 &AMT5 &PAYTP1 &PAYTP2 &PAYTP3 +
                          &PAYTP4 &PAYTP5 &INVOICE# &CUST# &PRTLOG +
                          &INTIME)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT1)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT)

             CHGVAR     VAR(&CUST#) VALUE(0)
             DLTOVR     FILE(*ALL)
             GOTO       CMDLBL(SCREEN2)
             ENDDO
             ENDDO
             ENDDO

    /**/
    /*   TRANSACTION TYPE 01 IS IGNORE BECAUSE IT WILL BE CALL BY */
    /*   POINT OF SALE CL */
    /**/
    /*   TXN 31 : COURSE PAYMENT */
    /*   TXN 32 : EXAM PAYMENT   */
    /*   TXN 33 : STUDIO PAYMENT */
    /*   TXN 34 : MISC PAYMENT   */
    /*   TXN 35 : SCHOOL REFUND  */
    /*   TXN 36 : ON DEMAND COURSE PAYMENT */

             IF         COND((&TRANTY *LT 31) *OR (&TRANTY *GT 36)) +
                          THEN(GOTO CMDLBL(SCREEN2))
    /**/
    /*   CALL COURSE PAYMENT PROMPT */
    /**/
             IF         COND(&TRANTY *EQ 31) THEN(DO)

 REPEAT31:   CALL       PGM(SPM518) PARM(&CASHNO &STR# &TERMID &KEY3 +
                          &PAY# &STNUMB &PRTID &SEQ#)

             IF         COND(&KEY3 *EQ 'KA') THEN(DO)
             GOTO CMDLBL(SCREEN2)
             ENDDO

             IF         COND(&KEY3 *EQ 'KG') THEN(DO)

    /**/
    /*   CALL PAYMENT SCREEN */
    /**/
             CHGVAR     VAR(&CUS#) VALUE(&STNUMB)
             CALL       PGM(ARR808) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &PAY# &AMT1 &AMT2 &AMT3 +
                          &AMT4 &AMT5 &PAYTP1 &PAYTP2 &PAYTP3 +
                          &PAYTP4 &PAYTP5 &INV# &CUS# &DRWOP +
                          &PRTLOG &INTIME &KEY4 &REQYN)

             IF         COND(&KEY4 *EQ 'KA') THEN(DO)
      /*                                                    */
      /*     VOID SCHOOL PAYMENT RECORD                     */
      /*                                                    */
             CHGVAR     VAR(&STU#) VALUE(&STNUMB)
             CALL       PGM(SPM573) PARM(&TERMID &PAY# &TRANTY &STU# +
                          &SEQ#)
      /*                                                    */
      /*     PRINT VOID RECEIPT                             */
      /*                                                    */
             OVRPRTF    FILE(REPPOS) RPLUNPRT(*NO) OUTQ(&PRTID)

             CALL       PGM(SPM574)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT1)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT)

             CHGVAR     VAR(&PAY#) VALUE(0)
             CHGVAR     VAR(&CUS#) VALUE(0)
             GOTO       CMDLBL(REPEAT31)
             ENDDO

             IF         COND(&KEY4 *EQ 'KG') THEN(DO)

      /*                                                    */
      /*     UPDATE & CREATE INVOICE    */
      /*     CRETAE GSTAUD AND SCHAUD AND PAYMENT AUDIT */
      /*     UPDATE STUDENT CLASS AND GENERAL PAYMENT FILE */
      /*     UPDATE PAYMENT FILE FOR RECEIPT NUMBER */
      /*                                                    */

/*  SET UP FILES FOR SCHOOL AUDIT UPDATE                       */

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSCH' &MBR1)
             OVRDBF     FILE(WRKSCH) MBR(&MBR1)


/*           CALL       PGM(SPM571) PARM(&CUS# &CASHNO &STR# &TERMID +
                          &PAY# &PRTLOG &SEQ#)   */
             CALL       PGM(SPM989) PARM(&CUS# &CASHNO &STR# &TERMID +
                          &PAY# &PRTLOG &SEQ#)


    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             DLTOVR     FILE(*ALL)
             SBMJOB     CMD(CALL PGM(SPM522JQ) PARM(&MBR1)) +
                   JOB(SPM522JQ) JOBQ(&RUNQ)

    /*       CALL       PGM(SBM001) PARM('SPM522JQ' &MBR1)  */

    /**/
    /*   CALL PRINTING AND DRAWER ACTIVATION */
    /**/

             IF         COND(&DRWOP *EQ 'Y') THEN(DO)
             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POS511)
             ENDDO

             OVRPRTF    FILE(REPPOS) RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(ARR809) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &PAY# &AMT1 &AMT2 &AMT3 +
                          &AMT4 &AMT5 &PAYTP1 &PAYTP2 &PAYTP3 +
                          &PAYTP4 &PAYTP5 &INV# &CUS# &PRTLOG &INTIME)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT1)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT)

             /* To create Course/Product Discount records */

             CALL       PGM(CPD509CL) PARM(&PRTLOG)

             /* To print Audit roll for product discount */
             OVRPRTF    FILE(REPPOS) RPLUNPRT(*NO) OUTQ(&PRTID)

             CALL       PGM(CPD511) PARM(&PRTLOG &GOTREC)

             IF         COND(&GOTREC *EQ 'Y') THEN(DO)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT1)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT)
             ENDDO

             CHGVAR     VAR(&PAY#) VALUE(0)
             CHGVAR     VAR(&CUS#) VALUE(0)

             ENDDO
             ENDDO
             GOTO       CMDLBL(REPEAT31)
             ENDDO

    /**/
    /*   CALL SCHOOL REFUND */
    /**/
             IF         COND(&TRANTY *EQ 35) THEN(DO)
 REPEAT35:   CALL       PGM(SPM615) PARM(&CASHNO &STR# &TERMID &KEY5 +
                          &PRTID &REFUND &DRAWER &PAY# &STNUMB)
             IF         COND(&KEY5 *EQ 'KA') THEN(GOTO CMDLBL(SCREEN2))
             IF         COND(&KEY5 *EQ 'KG') THEN(DO)
    /**/
    /* IF REFUND MODE IS CASH THAN CASH PROCESSING */
    /**/
             IF         COND(&REFUND *EQ 'C') THEN(DO)

             CHGVAR     VAR(&CUS#) VALUE(&STNUMB)
             CALL       PGM(ARR808) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &PAY# &AMT1 &AMT2 &AMT3 +
                          &AMT4 &AMT5 &PAYTP1 &PAYTP2 &PAYTP3 +
                          &PAYTP4 &PAYTP5 &INV# &CUS# &DRWOP +
                          &PRTLOG &INTIME &KEY4 &REQYN)

             IF         COND(&KEY4 *EQ 'KA') THEN(DO)
    /* VOID REFUND TXN */
             CHGVAR     VAR(&STU##) VALUE(0)
             CHGVAR     VAR(&SEQ##) VALUE(0)
             CALL       PGM(SPM573) PARM(&TERMID &PAY# &TRANTY +
                          &STU## &SEQ##)
      /*                                                    */
      /*     PRINT VOID RECEIPT                             */
      /*                                                    */
             OVRPRTF    FILE(REPPOS) RPLUNPRT(*NO) OUTQ(&PRTID)

             CALL       PGM(SPM574)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT1)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT)

             CHGVAR     VAR(&PAY#) VALUE(0)
             CHGVAR     VAR(&CUS#) VALUE(0)
             CHGVAR     VAR(&STNUMB) VALUE(0)
             GOTO       CMDLBL(REPEAT35)
             ENDDO

             IF         COND(&KEY4 *EQ 'KG') THEN(DO)
             CALL       PGM(SPM622) PARM(&STNUMB &CASHNO &STR# +
                          &TERMID &PAY# &PRTLOG)
    /**/
    /*   CALL PRINTING AND DRAWER ACTIVATION */
    /**/

             IF         COND(&DRWOP *EQ 'Y') THEN(DO)
             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POS511)
             ENDDO

             OVRPRTF    FILE(REPPOS) RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(ARR809) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &PAY# &AMT1 &AMT2 &AMT3 +
                          &AMT4 &AMT5 &PAYTP1 &PAYTP2 &PAYTP3 +
                          &PAYTP4 &PAYTP5 &INV# &CUS# &PRTLOG &INTIME)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT1)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT)

             CHGVAR     VAR(&PAY#) VALUE(0)
             CHGVAR     VAR(&CUS#) VALUE(0)
             CHGVAR     VAR(&STNUMB) VALUE(0)

             ENDDO

             ENDDO
    /**/
             GOTO       CMDLBL(REPEAT35)
             ENDDO
             ENDDO

    /**/
    /*   CALL ON DEMAND COURSE PAYMENT PROMPT */
    /**/
             IF         COND(&TRANTY *EQ 36) THEN(DO)

 REPEAT36:   CALL       PGM(SPM035) PARM(&CASHNO &STR# &TERMID &KEY3 +
                          &PAY# &STNUMB &PRTID &SEQ#)

             IF         COND(&KEY3 *EQ 'KA') THEN(DO)
             GOTO CMDLBL(SCREEN2)
             ENDDO

             IF         COND(&KEY3 *EQ 'KG') THEN(DO)

    /**/
    /*   CALL PAYMENT SCREEN */
    /**/
             CHGVAR     VAR(&CUS#) VALUE(&STNUMB)
             CALL       PGM(ARR808) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &PAY# &AMT1 &AMT2 &AMT3 +
                          &AMT4 &AMT5 &PAYTP1 &PAYTP2 &PAYTP3 +
                          &PAYTP4 &PAYTP5 &INV# &CUS# &DRWOP +
                          &PRTLOG &INTIME &KEY4 &REQYN)

             IF         COND(&KEY4 *EQ 'KA') THEN(DO)
      /*                                                    */
      /*     VOID SCHOOL PAYMENT RECORD                     */
      /*                                                    */
             CHGVAR     VAR(&STU#) VALUE(&STNUMB)
             CALL       PGM(SPM573) PARM(&TERMID &PAY# &TRANTY &STU# +
                          &SEQ#)
      /*                                                    */
      /*     PRINT VOID RECEIPT                             */
      /*                                                    */
             OVRPRTF    FILE(REPPOS) RPLUNPRT(*NO) OUTQ(&PRTID)

             CALL       PGM(SPM574)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT1)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT)

             CHGVAR     VAR(&PAY#) VALUE(0)
             CHGVAR     VAR(&CUS#) VALUE(0)
             GOTO       CMDLBL(REPEAT36)
             ENDDO

             IF         COND(&KEY4 *EQ 'KG') THEN(DO)

      /*                                                    */
      /*     UPDATE & CREATE INVOICE    */
      /*     CRETAE GSTAUD AND SCHAUD AND PAYMENT AUDIT */
      /*     UPDATE STUDENT CLASS AND GENERAL PAYMENT FILE */
      /*     UPDATE PAYMENT FILE FOR RECEIPT NUMBER */
      /*                                                    */

/*  SET UP FILES FOR SCHOOL AUDIT UPDATE                       */

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSCH' &MBR1)
             OVRDBF     FILE(WRKSCH) MBR(&MBR1)

             CALL       PGM(SPM042) PARM(&CUS# &CASHNO &STR# &TERMID +
                          &PAY# &PRTLOG &SEQ#)

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             DLTOVR     FILE(*ALL)
             SBMJOB     CMD(CALL PGM(SPM522JQ) PARM(&MBR1)) +
                   JOB(SPM522JQ) JOBQ(&RUNQ)

    /**/
    /*   CALL PRINTING AND DRAWER ACTIVATION */
    /**/

             IF         COND(&DRWOP *EQ 'Y') THEN(DO)
             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POS511)
             ENDDO

             OVRPRTF    FILE(REPPOS) RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(ARR809) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &PAY# &AMT1 &AMT2 &AMT3 +
                          &AMT4 &AMT5 &PAYTP1 &PAYTP2 &PAYTP3 +
                          &PAYTP4 &PAYTP5 &INV# &CUS# &PRTLOG &INTIME)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT1)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT)

             /* Added on 21/7/2014 to include on demand course */
             /* To create Course/Product Discount records */

             CALL       PGM(CPD509CL) PARM(&PRTLOG)

             /* To print Audit roll for product discount */
             OVRPRTF    FILE(REPPOS) RPLUNPRT(*NO) OUTQ(&PRTID)

             CHGVAR     VAR(&GOTREC) VALUE(' ')
             CALL       PGM(CPD511) PARM(&PRTLOG &GOTREC)

             IF         COND(&GOTREC *EQ 'Y') THEN(DO)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT1)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT)
             ENDDO

             CHGVAR     VAR(&PAY#) VALUE(0)
             CHGVAR     VAR(&CUS#) VALUE(0)

             ENDDO
             ENDDO
             GOTO       CMDLBL(REPEAT36)
             ENDDO


    /**/
    /*   CALL MISC PAYMENT PROMPT */
    /**/
             IF         COND((&TRANTY *EQ 32) *OR (&TRANTY *EQ 33) +
                          *OR (&TRANTY *EQ 34)) +
                          THEN(DO)
 REPEAT34:   CALL       PGM(SPM572) PARM(&CASHNO &STR# &TERMID &KEY3 +
                          &PAY# &STNUMB &PRTID &TRANTY)
             ENDDO

             IF         COND(&KEY3 *EQ 'KA') THEN(GOTO CMDLBL(SCREEN2))
             IF         COND(&KEY3 *EQ 'KG') THEN(DO)

    /**/
    /*   CALL PAYMENT SCREEN */
    /**/
             CHGVAR     VAR(&CUS#) VALUE(&STNUMB)
             CALL       PGM(ARR808) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &PAY# &AMT1 &AMT2 &AMT3 +
                          &AMT4 &AMT5 &PAYTP1 &PAYTP2 &PAYTP3 +
                          &PAYTP4 &PAYTP5 &INV# &CUS# &DRWOP +
                          &PRTLOG &INTIME &KEY4 &REQYN)

             IF         COND(&KEY4 *EQ 'KA') THEN(DO)
      /*                                                    */
      /*     VOID SCHOOL PAYMENT RECORD                     */
      /*                                                    */
             CHGVAR     VAR(&STU##) VALUE(0)
             CHGVAR     VAR(&SEQ##) VALUE(0)
             CALL       PGM(SPM573) PARM(&TERMID &PAY# &TRANTY +
                          &STU## &SEQ##)
      /*                                                    */
      /*     PRINT VOID RECEIPT                             */
      /*                                                    */
             OVRPRTF    FILE(REPPOS) RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(SPM574)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT1)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT)

             CHGVAR     VAR(&PAY#) VALUE(0)
             CHGVAR     VAR(&CUS#) VALUE(0)
             GOTO       CMDLBL(REPEAT34)
             ENDDO

             IF         COND(&KEY4 *EQ 'KG') THEN(DO)

      /*                                                    */
      /*     UPDATE SCHOOL PAYMENT RECORD&CREATE INVOICE    */
      /*                                                    */

             CALL       PGM(SPM514) PARM(&TRANTY &TERMID &PAY# &STR# +
                          &PRTLOG)
    /**/
    /*   CALL PRINTING AND DRAWER ACTIVATION */
    /**/

             IF         COND(&DRWOP *EQ 'Y') THEN(DO)
             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POS511)
             ENDDO

             OVRPRTF    FILE(REPPOS) RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(ARR809) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &PAY# &AMT1 &AMT2 &AMT3 +
                          &AMT4 &AMT5 &PAYTP1 &PAYTP2 &PAYTP3 +
                          &PAYTP4 &PAYTP5 &INV# &CUS# &PRTLOG &INTIME)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT1)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT)

             CHGVAR     VAR(&PAY#) VALUE(0)
             CHGVAR     VAR(&CUS#) VALUE(0)

             ENDDO
             GOTO       CMDLBL(REPEAT34)
             ENDDO

    /**/
    /**/
    /*   CALL FOR PETTY CASH ENTRY */
    /**/
             IF         COND(&TRANTY *EQ 08) THEN(DO)
             CALL       PGM(ARR817) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY)
             GOTO       CMDLBL(SCREEN2)
             ENDDO

    /**/
    /*   CALL FOR CASH LOAN OUT ENTRY */
    /**/
             IF         COND(&TRANTY *EQ 09) THEN(DO)
             CALL       PGM(ARR871) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY)
             GOTO       CMDLBL(SCREEN2)
             ENDDO

    /**/
    /*   CALL FOR CASH LOAN RETURN ENTRY */
    /**/
             IF         COND(&TRANTY *EQ 10) THEN(DO)
             CALL       PGM(ARR872) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY)
             GOTO       CMDLBL(SCREEN2)
             ENDDO

 ENDPOSCL:   CALL       PGM(POSSCHCL) PARM(&STR# &CASHNO &DRAWER +
                          &PRTID &TERMID)
             GOTO       CMDLBL(SCREEN2)

 ENDPROCL:   CALL       PGM(SPM577CL) PARM(&STR# &CASHNO &TERMID)
             CHGVAR     VAR(&CENT) VALUE(0)
             CHGVAR     VAR(&DATE) VALUE(0)
             CALL       PGM(POS521CL) PARM(&STR# &CASHNO &DRAWER +
                          &CENT &DATE)
             CALL       PGM(POS566) PARM(&STR# &CASHNO &DRAWER &CENT +
                          &DATE)

 ENDALL:     ENDPGM