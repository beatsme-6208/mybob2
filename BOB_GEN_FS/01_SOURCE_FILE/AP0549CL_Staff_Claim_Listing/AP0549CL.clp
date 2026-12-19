/*********************************************************************/
/** Program Name : AP0549CL                                         **/
/** Created On   : 16/04/2014                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : print staff claim listing for ap vendor class    **/
/**              : 'S'-Staff clp                                    **/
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
             DCL        VAR(&WPYMT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&WOPYMT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&PYTDTL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             /*******************************************************/
             /** print staff claim listing (ap vendor class s) pmt **/
             /*******************************************************/
             CALL       PGM(AP0549) PARM(&FRCYMD &TOCYMD &FRDMYY +
                          &TODMYY &WPYMT &WOPYMT &PYTDTL &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&FRCYMD_C) VALUE(&FRCYMD)
             CHGVAR     VAR(&TOCYMD_C) VALUE(&TOCYMD)
             CHGVAR     VAR(&FRDMYY_C) VALUE(&FRDMYY)
             CHGVAR     VAR(&TODMYY_C) VALUE(&TODMYY)

             /*******************************************************/
             /** print staff claim listing for ap vendor class 's' **/
             /*******************************************************/
             CALL       PGM(SBM007) PARM('AP0550JQ' &FRCYMD_C +
                          &TOCYMD_C &FRDMYY_C &TODMYY_C &WPYMT +
                          &WOPYMT &PYTDTL)
             CALL       PGM(MSGJOBQ) PARM('STAF_CLAIM')

 END:        ENDPGM
