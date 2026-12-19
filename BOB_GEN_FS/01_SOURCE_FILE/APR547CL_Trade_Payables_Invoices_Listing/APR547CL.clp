/*********************************************************************/
/** Program Name : APR547CL                                         **/
/** Created On   : 08/12/2004                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : print trade payables invoices listing clp        **/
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

             /**************************************************/
             /** print trade payables invoices listing prompt **/
             /**************************************************/
             CALL       PGM(APR547) PARM(&FRCYMD &TOCYMD &FRDATE +
                          &TODATE &OPEN &HIST &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&FRCYMD_C) VALUE(&FRCYMD)
             CHGVAR     VAR(&TOCYMD_C) VALUE(&TOCYMD)
             CHGVAR     VAR(&FRDATE_C) VALUE(&FRDATE)
             CHGVAR     VAR(&TODATE_C) VALUE(&TODATE)

             /*******************************************/
             /** print trade payables invoices listing **/
             /*******************************************/
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('TRD_INV_PP')
             CALL       PGM(SBM006) PARM('APR548JQ' &FRCYMD_C +
                          &TOCYMD_C &FRDATE_C &TODATE_C &OPEN &HIST)
             CALL       PGM(MSGJOBQ) PARM('TRD_INV_PP')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

 END:        ENDPGM
