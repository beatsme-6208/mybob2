/*********************************************************************/
/** Program Name : AP0554CL                                         **/
/** Created On   : 12/08/2015                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print AP Expense Vendors with Withholding Tax CLP**/
/*********************************************************************/
             PGM

             /**************************/
             /** to declare variables **/
             /**************************/
             DCL        VAR(&FRCYMD) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&TOCYMD) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&FRCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&TOCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&FRDMYY) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODMYY) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDMYY_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODMYY_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&OPEN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&HIST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             /*******************************************************/
             /** print ap expense vendors with withholding tax pmt **/
             /*******************************************************/
             CALL       PGM(AP0554) PARM(&FRCYMD &TOCYMD &FRDMYY +
                          &TODMYY &OPEN &HIST &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&FRCYMD_C) VALUE(&FRCYMD)
             CHGVAR     VAR(&TOCYMD_C) VALUE(&TOCYMD)
             CHGVAR     VAR(&FRDMYY_C) VALUE(&FRDMYY)
             CHGVAR     VAR(&TODMYY_C) VALUE(&TODMYY)

             /***************************************************/
             /** print ap expense vendors with withholding tax **/
             /***************************************************/
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('VEN_WTAX')
             CALL       PGM(SBM006) PARM('AP0555JQ' &FRCYMD_C +
                          &TOCYMD_C &FRDMYY_C &TODMYY_C &OPEN &HIST)
             CALL       PGM(MSGJOBQ) PARM('VEN_WTAX')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

 END:        ENDPGM
