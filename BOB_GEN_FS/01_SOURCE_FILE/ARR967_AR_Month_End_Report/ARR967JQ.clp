 /********************************************************************/
 /*  Program Name  :  ARR967JQ                                       */
 /*  Created On    :  16/10/2002                                     */
 /*  Created By    :  Chua Ee Shan                                   */
 /*  Description   :  A/R Month End Report (4 in 1) JQ               */
 /*                :  (Customer Stmt/Ageing Rpt/Credit Bal Rpt JQ)   */
 /********************************************************************/
 /*  Modified On   :  11/09/2003                                     */
 /*  Modified By   :  Chua Ee Shan                                   */
 /*  Modification  :  to default XNILBL (incl-nil-balances) as 'Y'   */
 /*                :  as AFD would like to print statements of       */
 /*                :  customers with zero balances if they have      */
 /*                :  transactions (di or payment) in current month  */
 /********************************************************************/
 /*  Modified On   :  11/12/2003                                     */
 /*  Modified By   :  Chua Ee Shan                                   */
 /*  Modification  :  to add incl-current-month-zero-balance option  */
 /*                :  & default as 'Y';                              */
 /*                :  to call program ARR975 for zero balance        */
 /*                :  customer listing;                              */
 /*                :  not to default XNILBL as 'Y'                   */
 /********************************************************************/
 /** Modified On   :  23/02/2004                                    **/
 /** Modified By   :  Chua Ee Shan                                  **/
 /** Modification  :  to print customer statement using the         **/
 /**               :  infoprint format                              **/
 /********************************************************************/
 /*  Modified On  : 06/04/2005                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to pass in local or foreign or both customers,   */
 /*               : to read aragex file                              */
 /********************************************************************/
 /*  Modified On  : 08/06/2005                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to set separate trade bill receivable invoices   */
 /*               : as 'y'es as default                              */
 /********************************************************************/
 /** Modified On  : 20/04/2011                                      **/
 /** Modified By  : Chua Ee Shan                                    **/
 /** Modification : to pass OVRYN to ARR976                         **/
 /********************************************************************/
 /** Modified On  : 24/04/2013                                      **/
 /** Modified By  : Chua Ee Shan                                    **/
 /** Modification : to pass SLSSTR to ARR840                        **/
 /********************************************************************/
 /** Modified On  : 03/05/2013                                      **/
 /** Modified By  : Chua Ee Shan                                    **/
 /** Modification : to remove SLSSTR, to add FSTORE & TSTORE        **/
 /********************************************************************/
 /*  Modified On  : 08/07/2016                                       */
 /*  Modified By  : Chua Ee Shan                                     */
 /*  Modification : to pass in parameter CSVYN                       */
 /********************************************************************/
 /** Modified On  : 27/03/2018                                      **/
 /** Modified By  : Chua Ee Shan                                    **/
 /** Modification : to pass last reminder date to ARR976            **/
 /********************************************************************/
 /** Modified On  : 17/02/2022                                      **/
 /** Modified By  : Chua Ee Shan                                    **/
 /** Modification : to add debit balance customers listing          **/
 /********************************************************************/
             PGM        PARM(&XDATE &XAGDAY &XCSNUM &XRPTYP &CUSFLG +
                          &FSTORE &TSTORE)

             DCL        VAR(&SEPBIL) TYPE(*CHAR) LEN(1) VALUE('Y')
             DCL        VAR(&CUSFLG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FSTORE) TYPE(*CHAR) LEN(3)
             DCL        VAR(&TSTORE) TYPE(*CHAR) LEN(3)
             DCL        VAR(&MBRX) TYPE(*CHAR) LEN(8)
             DCL        VAR(&XDATE) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XAGDAY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&XCSNUM) TYPE(*CHAR) LEN(9)
             DCL        VAR(&XRPTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&XBLANK) TYPE(*CHAR) LEN(9)
             DCL        VAR(&XCUST#) TYPE(*CHAR) LEN(9)
             DCL        VAR(&XCONRF) TYPE(*CHAR) LEN(12)
             DCL        VAR(&XRPTCT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&RPTTYP) TYPE(*CHAR) LEN(2) VALUE('CB')
             DCL        VAR(&XCSTYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&XCRBAL) TYPE(*CHAR) LEN(1) VALUE('N')
             DCL        VAR(&XNILBL) TYPE(*CHAR) LEN(1) VALUE('N')
             DCL        VAR(&XFINCO) TYPE(*CHAR) LEN(1) VALUE('N')
             DCL        VAR(&INCMTH) TYPE(*CHAR) LEN(1) VALUE('Y')
             DCL        VAR(&FRMVAL) TYPE(*CHAR) LEN(9) +
                          VALUE('000000000')
             DCL        VAR(&TOVAL) TYPE(*CHAR) LEN(9) +
                          VALUE('999999999')
             DCL        VAR(&TYPRPT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&PRTRPT) TYPE(*CHAR) LEN(1) VALUE('Y')
             DCL        VAR(&OVRYN) TYPE(*CHAR) LEN(1) VALUE('N')
             DCL        VAR(&LRDMYY) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CSVYN) TYPE(*CHAR) LEN(1)

             CHGVAR     VAR(&MBRX) VALUE('AG' *CAT &XDATE)

             CHKOBJ     OBJ(ARAGEF) OBJTYPE(*FILE) MBR(&MBRX)
             MONMSG     MSGID(CPF9801 CPF9815) EXEC(GOTO +
                          CMDLBL(ADDMEMBR))

             CALL       PGM(RLSMBR) PARM('ARAGEF' &MBRX)

             CHKOBJ     OBJ(ARAGEX) OBJTYPE(*FILE) MBR(&MBRX)
             MONMSG     MSGID(CPF9801 CPF9815) EXEC(GOTO CMDLBL(SKIP))
             CALL       PGM(RLSMBR) PARM('ARAGEX' &MBRX)

 SKIP:
 ADDMEMBR:   CALL       PGM(ADDMBR) PARM('ARAGEF' &MBRX)
             CALL       PGM(ADDMBR) PARM('ARAGEX' &MBRX)
             CALL       PGM(ADDMBR) PARM('WORKFIL1' &MBRX)
             OVRDBF     FILE(WORKFIL1) MBR(&MBRX) SHARE(*YES)

             OVRDBF     FILE(ARAGEF) MBR(&MBRX)
             OVRDBF     FILE(ARAGEX) MBR(&MBRX)
             CALL       PGM(ARR961) PARM(&XDATE)
             CALL       PGM(ARR971)

             /*******************************/
             /** ageing report by customer **/
             /*******************************/
             OVRDBF     FILE(ARAGEF) MBR(&MBRX)
             OVRDBF     FILE(ARAGEX) MBR(&MBRX)
             CHGVAR     VAR(&XRPTCT) VALUE('2') /* by customer */
             CALL       PGM(ARR919) PARM(&XDATE &FRMVAL &TOVAL +
                          &XRPTCT &CUSFLG &SEPBIL &CSVYN)

             /***************************/
             /** credit balance report **/
             /***************************/
             OVRDBF     FILE(ARAGEF) MBR(&MBRX)
             OVRDBF     FILE(ARAGEX) MBR(&MBRX)
             CALL       PGM(ARR840) PARM(&XDATE &RPTTYP &FRMVAL +
                          &TOVAL &TYPRPT &CUSFLG &SEPBIL &FSTORE +
                          &TSTORE)

             /************************************/
             /** ageing report by customer type **/
             /************************************/
             OVRDBF     FILE(ARAGEF) MBR(&MBRX)
             OVRDBF     FILE(ARAGEX) MBR(&MBRX)
             CHGVAR     VAR(&XRPTCT) VALUE('1') /* by customer type */
             CALL       PGM(ARR919) PARM(&XDATE &XBLANK &XBLANK +
                          &XRPTCT &CUSFLG &SEPBIL &CSVYN)

             /***********************************/
             /** zero balance customer listing **/
             /***********************************/
             CALL       PGM(ARR975) PARM(&XDATE &PRTRPT)

             /************************************/
             /** debit balance customer listing **/
             /************************************/
             CALL       PGM(ARR659) PARM(&XDATE &PRTRPT)

             /************************/
             /** customer statement **/
             /************************/
             OVRDBF     FILE(ARAGEF) MBR(&MBRX)
             OVRDBF     FILE(ARAGEX) MBR(&MBRX)
/******      CALL       PGM(ARR964) PARM(&XDATE &TYPRPT &XCSTYP +
                          &XCRBAL &XNILBL &XFINCO &INCMTH &XCUST# +
                          &XCONRF)*******/

             CALL       PGM(ARR976) PARM(&XDATE &TYPRPT &XCSTYP +
                          &XCRBAL &XNILBL &XFINCO &INCMTH &CUSFLG +
                          &OVRYN &LRDMYY &XCUST# &XCONRF)

             CALL       PGM(ZAPMBR) PARM('WORKFIL1' &MBRX)

             ENDPGM
