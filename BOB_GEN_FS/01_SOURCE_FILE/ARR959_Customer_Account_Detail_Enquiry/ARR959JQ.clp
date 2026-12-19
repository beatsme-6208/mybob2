 /********************************************************************/
 /** Program Name :  ARR959JQ                                       **/
 /** Created On   :  23/10/2002                                     **/
 /** Created By   :  Chua Ee Shan                                   **/
 /** Description  :  Customer Account Details Printed Analysis JQ   **/
 /********************************************************************/
 /** Modified On  :  11/12/2003                                     **/
 /** Modified By  :  Chua Ee Shan                                   **/
 /** Modification :  to add incl-current-month-zero-balance option  **/
 /**              :  & default as 'Y'                               **/
 /********************************************************************/
 /** Modified On  : 23/02/2004                                      **/
 /** Modified By  : Chua Ee Shan                                    **/
 /** Modification : to print customer statement using the           **/
 /**              : infoprint format                                **/
 /********************************************************************/
 /** Modified On  : 08/04/2005                                      **/
 /** Modified By  : Chua Ee Shan                                    **/
 /** Modification : to pass CUSFLG to ARR976                        **/
 /********************************************************************/
 /** Modified On  : 20/04/2011                                      **/
 /** Modified By  : Chua Ee Shan                                    **/
 /** Modification : to pass OVRYN to ARR976                         **/
 /********************************************************************/
 /** Modified On  : 27/03/2018                                      **/
 /** Modified By  : Chua Ee Shan                                    **/
 /** Modification : to pass last reminder date to ARR976            **/
 /********************************************************************/
             PGM        PARM(&XDATE &XCUST# &XCONRF)

             DCL        VAR(&XDATE) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TYPRPT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&XCSTYP) TYPE(*CHAR) LEN(3)
             DCL        VAR(&XCUST#) TYPE(*CHAR) LEN(9)
             DCL        VAR(&XCONRF) TYPE(*CHAR) LEN(12)
             DCL        VAR(&XCRBAL) TYPE(*CHAR) LEN(1) VALUE('N')
             DCL        VAR(&XNILBL) TYPE(*CHAR) LEN(1) VALUE('N')
             DCL        VAR(&XFINCO) TYPE(*CHAR) LEN(1) VALUE('N')
             DCL        VAR(&INCMTH) TYPE(*CHAR) LEN(1) VALUE('Y')
             DCL        VAR(&CUSFLG) TYPE(*CHAR) LEN(1) VALUE('3')
             DCL        VAR(&OVRYN) TYPE(*CHAR) LEN(1) VALUE('N')
             DCL        VAR(&LRDMYY) TYPE(*CHAR) LEN(8)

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

             CALL       PGM(GETQJ) PARM(&QUE &JOBD &JOBQ &PGMNAM)
             /********************************************************/
             /** get option value to determine the name of the JOBQ **/
             /********************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(9323)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

/*******     SBMJOB     CMD(CALL PGM(ARR964) PARM(&XDATE &TYPRPT +
                          &XCSTYP &XCRBAL &XNILBL &XFINCO &INCMTH +
                          &XCUST# &XCONRF)) JOB(CUST_STMT) +
                          JOBD(&JOBD) JOBQ(&JOBQ) +
             CALL       PGM(MSGJOBQ) PARM('CUST_STMT')*******/

             SBMJOB     CMD(CALL PGM(ARR976) PARM(&XDATE &TYPRPT +
                          &XCSTYP &XCRBAL &XNILBL &XFINCO &INCMTH +
                          &CUSFLG &OVRYN &LRDMYY &XCUST# &XCONRF)) +
                          JOB(CUST_STMT) JOBD(&JOBD) JOBQ(&JOBQ)
             CALL       PGM(MSGJOBQ) PARM('CUST_STMT')

             ENDPGM
