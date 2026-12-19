/*********************************************************************/
/** Program Name : AP0559CL                                         **/
/** Created On   : 11/03/2016                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print Expense Payables Invoices Listing          **/
/**              : (Vendor Class = 'I') CLP                         **/
/*********************************************************************/
             PGM

             /**************************/
             /** to declare variables **/
             /**************************/
             DCL        VAR(&FRCYMD) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&TOCYMD) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&FRCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&TOCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&FRDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDATE_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODATE_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&OPEN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&HIST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             /*******************************************************/
             /** prt expense invoices listing (vdr cls='i') prompt **/
             /*******************************************************/
             CALL       PGM(AP0559) PARM(&FRCYMD &TOCYMD &FRDATE +
                          &TODATE &OPEN &HIST &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&FRCYMD_C) VALUE(&FRCYMD)
             CHGVAR     VAR(&TOCYMD_C) VALUE(&TOCYMD)
             CHGVAR     VAR(&FRDATE_C) VALUE(&FRDATE)
             CHGVAR     VAR(&TODATE_C) VALUE(&TODATE)

             /**************************************************/
             /** prt expense invoices listing (vdr cls = 'i') **/
             /**************************************************/
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('EXP_INV')
             CALL       PGM(SBM006) PARM('AP0560JQ' &FRCYMD_C +
                          &TOCYMD_C &FRDATE_C &TODATE_C &OPEN &HIST)
             CALL       PGM(MSGJOBQ) PARM('EXP_INV')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

 END:        ENDPGM
