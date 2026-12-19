   /******************************************************************/
   /*  YAMAHA MUSIC (ASIA) PTE LTD, INFORMATION TECHNOLOGY DIVISION  */
   /*----------------------------------------------------------------*/
   /*  PROGRAM NAME  :  SVC600CL                                     */
   /*  DESCRIPTION   :  Technical Cashiering CLP                     */
   /*  DATE WRITTEN  :  10th April 1996                              */
   /*  WRITTEN BY    :  Jacinta Kong                                 */
   /******************************************************************/
   /*  DATE MODIFIED :  13th February 1997                           */
   /*  MODIFIED BY   :  Jacinta Kong                                 */
   /*  NOTES         :  Call 'MBRGET' instead of 'ALCMBR'            */
   /******************************************************************/
   /*  Modified On   :  02/02/2000                                   */
   /*  Modified By   :  Chua Ee Shan                                 */
   /*  Modification  :  to pass this program name to svc562          */
   /******************************************************************/
   /*  Modified On   :  21/03/2000                                   */
   /*  Modified By   :  LIM SWEE ANN                                 */
   /*  Modification  :  TO ADD A PARAMETER TO ARR806                 */
   /*                   TO PREVENT INVALID ARCTRN TYPE ENTER IN      */
   /*                   ARR806 AND CAUSED POS UPDATE TO PROCESS      */
   /******************************************************************/
   /*  Modified On   :  29/08/2002                                   */
   /*  Modified By   :  Chua Ee Shan                                 */
   /*  Modification  :  to use poscut instead of posejc              */
   /******************************************************************/
   /*  Modified On   :  16/07/2009                                   */
   /*  Modified By   :  Chua Ee Shan                                 */
   /*  Modification  :  to pass printer id to svc600 in order to     */
   /*                :  pass to svc629                               */
   /******************************************************************/
   /*  Modified On   :  01/04/2013                                   */
   /*  Modified By   :  Chua Ee Shan                                 */
   /*  Modification  :  to call service job agent claim maintenance  */
   /******************************************************************/
             PGM

             DCL        VAR(&INTIME) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CASHNO) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&STR#) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&DRAWER) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&PREDRW) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&REQYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TRANTY) TYPE(*DEC) LEN(2 0)
             DCL        VAR(&XDOCMT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&XVREWN) TYPE(*DEC) LEN(2 0)
             DCL        VAR(&XTOPAY) TYPE(*CHAR) LEN(1)
             DCL        VAR(&XSALES) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INV#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&XARCUS) TYPE(*DEC) LEN(9 0)
             DCL        VAR(&XSVCUS) TYPE(*DEC) LEN(9 0)
             DCL        VAR(&TERMID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRTID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRTLOG) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&DRWOP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CATORD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&XVCNUM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XMBR1) TYPE(*CHAR) LEN(10)
             DCL        VAR(&XMBR2) TYPE(*CHAR) LEN(10)
             DCL        VAR(&XOPTN#) TYPE(*DEC) LEN(4 0) VALUE(1908)
             DCL        VAR(&XSEQ#) TYPE(*DEC) LEN(4 0) VALUE(0)
             DCL        VAR(&XFLAG) TYPE(*CHAR) LEN(1) VALUE('M')
             DCL        VAR(&XCANCL) TYPE(*CHAR) LEN(2)
             DCL        VAR(&XTYPE) TYPE(*CHAR) LEN(1)

             DCL        VAR(&INPROG) TYPE(*CHAR) LEN(10) +
                          VALUE('SVC600CL')

/*******************************************************************/
/****  XKEY1  ==>  CMD Key for SCREEN 1 - VALIDATE CASHIER      ****/
/****  XKEY2  ==>  CMD Key for SCREEN 2 - ENTER TXN TYPE        ****/
/****  XKEY3  ==>  CMD Key for SCREEN 3 - SELECT CONTRACT/JOB   ****/
/****  XKEY4  ==>  CMD Key for SCREEN 4 - UPDATE SVC JOB        ****/
/****  XKEY5  ==>  CMD Key for SCREEN 5 - CASHIERING & PRINT    ****/
/****                                     RECEIPT               ****/
/*******************************************************************/

             DCL        VAR(&XKEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&XKEY2) TYPE(*CHAR) LEN(2)
             DCL        VAR(&XKEY3) TYPE(*CHAR) LEN(2)
             DCL        VAR(&XKEY4) TYPE(*CHAR) LEN(2)
             DCL        VAR(&XKEY5) TYPE(*CHAR) LEN(2)
             DCL        &TXNTYP *CHAR 3

             CHGVAR     VAR(&REQYN) VALUE('N')
             CHGVAR     VAR(&CATORD) VALUE('N')
             CHGVAR     VAR(&TXNTYP) VALUE('SVC')

    /*****************************************************/
    /*****  Call Cashier Authorization Verification  *****/
    /*****************************************************/

 SCREEN1:    CALL       PGM(ARR805) PARM(&CASHNO &STR# &DRAWER +
                          &REQYN &TERMID &PRTID &XKEY1 &PREDRW)
             IF         COND(&XKEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))

    /******************************************/
    /*****  Call Transaction Type PROMPT  *****/
    /******************************************/

 SCREEN2:    CALL       PGM(ARR806) PARM(&CASHNO &STR# &DRAWER +
                          &TRANTY &TERMID &XKEY2 &PREDRW &CATORD +
                          &TXNTYP)

             IF         COND((&XKEY2 *EQ 'KA') *OR (&XKEY2 *EQ 'KL')) +
                          THEN(GOTO CMDLBL(END))

    /*************************************************************/
    /*****  Skip if  NOT  Technical Cashiering Transactions  *****/
    /*************************************************************/
             IF         COND((&TRANTY *NE 03) *AND (&TRANTY *NE 05) +
                          *AND (&TRANTY *NE 08)) THEN(GOTO +
                          CMDLBL(SCREEN2))

             IF         COND(&TRANTY *EQ 08) THEN(GOTO CMDLBL(SCREEN6))

    /*****************************************************/
    /*****  Select Service Contract/Job for Payment  *****/
    /*****************************************************/
/** SCREEN3:    CALL       PGM(SVC600) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &XDOCMT &XVREWN &XKEY3)**/
 SCREEN3:    CALL       PGM(SVC600) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &XDOCMT &XVREWN &PRTID +
                          &XKEY3)

             IF         COND(&XKEY3 *EQ 'KA') THEN(GOTO +
                          CMDLBL(SCREEN2))

    /**********************************************************/
    /*****  Update Completed Service Job Payment Details  *****/
    /**********************************************************/
             IF         COND(&TRANTY *EQ 03) THEN(DO)
             CALL       PGM(SVC562) PARM(&XDOCMT &XSEQ# &INPROG +
                          &XFLAG &XCANCL)

             CHGVAR     VAR(&XVCNUM) VALUE(0)
             CALL       PGM(MBRGET) PARM(&XMBR1)
             CALL       PGM(ADDMBR) PARM('INVTRN' &XMBR1)
             OVRDBF     FILE(INVTRN) MBR(&XMBR1)

 SCREEN4:    CALL       PGM(SVC601) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &XDOCMT &XKEY4 &XTOPAY +
                          &XVCNUM &XSALES &INV# &XARCUS &PRTID)

             DLTOVR     FILE(INVTRN)

             IF         COND(&XKEY4 *EQ 'KA') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('INVTRN' &XMBR1)
             GOTO       CMDLBL(SCREEN3)
             ENDDO      /* &XKEY4 = 'KA' */

             IF         COND(&XSALES *EQ 'Y') THEN(DO)
 /*****  Write INVTRN records for Sales Txns to INVAUD  *****/
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('SVC_SALES')
             CALL       PGM(SBM002) PARM('INV038CL' &XMBR1 &XOPTN#)
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
             ENDDO      /* &XSALES *EQ 'Y' */
             ELSE       CMD(CALL PGM(ZAPMBR) PARM('INVTRN' &XMBR1))

 /*****  Write Store Use Txns to INVTRN  *****/
             IF         COND(&XVCNUM *NE 0) THEN(DO)
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('SVC_STRUSE')
             CALL       PGM(SBM001) PARM('DEL513JQ' &XVCNUM)
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
             ENDDO

    /*******************************************/
    /*****  Enter Service Job Agent Claim  *****/
    /*******************************************/
             CALL       PGM(SVC587) PARM(&XDOCMT)

             IF         COND(&XTOPAY *EQ 'N') THEN(GOTO +
                          CMDLBL(SCREEN2))
             ENDDO      /* &TRANTY = 03 */

    /*****************************************/
    /*****  Enter Apply Credit Balances  *****/
    /*****************************************/
             CALL       PGM(ARR828) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &INV# &XARCUS &XTYPE)

             IF         COND(&XTYPE *EQ 'N') THEN(GOTO CMDLBL(SCREEN2))

    /**************************************************/
    /*****  Enter Payment Details (Tender Types)  *****/
    /**************************************************/
             CALL       PGM(MBRGET) PARM(&XMBR2)
             CALL       PGM(ADDMBR) PARM('WORKFILE' &XMBR2)
             OVRDBF     FILE(WORKFILE) MBR(&XMBR2)

 SCREEN5:    CALL       PGM(SVC602) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &XDOCMT &XVREWN &XARCUS +
                          &XSVCUS &INV# &DRWOP &PRTLOG &INTIME +
                          &XKEY5 &REQYN)

             IF         COND(&XKEY5 *EQ 'KA') THEN(DO)
             DLTOVR     FILE(WORKFILE)
             CALL       PGM(ZAPMBR) PARM('WORKFILE' &XMBR2)
             GOTO       CMDLBL(SCREEN2)
             ENDDO      /* &XKEY5 = 'KA' */

             IF         COND(&XKEY5 *EQ 'KG') THEN(DO)

    /***********************************************/
    /*****  Print Receipt and Activate Drawer  *****/
    /***********************************************/

             IF         COND(&DRWOP *EQ 'Y') THEN(DO)
             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POS511)
             ENDDO      /* &DRWOP *EQ 'Y' */

             OVRPRTF    FILE(REPPOS) RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(SVC603) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &XDOCMT &XVREWN &XARCUS +
                          &XSVCUS &INV# &PRTLOG &INTIME)

/*           OVRPRTF    FILE(REPORT) PAGESIZE(10) OVRFLW(9) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)        +
                                                            +
             CALL       PGM(POSEJC)                         +
             DLYJOB     DLY(1)                              */

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT1)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT)

             DLTOVR     FILE(WORKFILE)
             CALL       PGM(ZAPMBR) PARM('WORKFILE' &XMBR2)

             GOTO       CMDLBL(SCREEN2)
             ENDDO      /* &XKEY5 *EQ 'KG' */

    /******************************/
    /*****  Petty Cash entry  *****/
    /******************************/
             IF         COND(&TRANTY *EQ 08) THEN(DO)
 SCREEN6:    CALL       PGM(ARR817) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY)
             GOTO       CMDLBL(SCREEN2)
             ENDDO

 END:        ENDPGM
