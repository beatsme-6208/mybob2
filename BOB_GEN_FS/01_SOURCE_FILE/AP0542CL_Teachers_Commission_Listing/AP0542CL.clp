/*********************************************************************/
/** Program Name : AP0542CL                                         **/
/** Created On   : 05/06/2013                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : print teacher's commission listing (from ap) clp **/
/*********************************************************************/
/** Modified On  : 09/09/2014                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to add sort by                                   **/
/*********************************************************************/
/** Modified On  : 27/09/2017                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to add csv y/n (for without payment only)        **/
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
             DCL        VAR(&SORTBY) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&SORTBY_C) TYPE(*CHAR) LEN(1)
             DCL        VAR(&WPYMT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&WOPYMT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&PYTDTL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CSVYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             /******************************************************/
             /** print teacher's commission listing (from ap) pmt **/
             /******************************************************/
             CALL       PGM(AP0542) PARM(&FRCYMD &TOCYMD &FRDMYY +
                          &TODMYY &SORTBY &WPYMT &WOPYMT &PYTDTL +
                          &CSVYN &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&FRCYMD_C) VALUE(&FRCYMD)
             CHGVAR     VAR(&TOCYMD_C) VALUE(&TOCYMD)
             CHGVAR     VAR(&FRDMYY_C) VALUE(&FRDMYY)
             CHGVAR     VAR(&TODMYY_C) VALUE(&TODMYY)
             CHGVAR     VAR(&SORTBY_C) VALUE(&SORTBY)

             /**************************************************/
             /** print teacher's commission listing (from ap) **/
             /**************************************************/
             /************************/
             /** sort by vendor no. **/
             /************************/
             IF         COND(&SORTBY *EQ 1) THEN(CALL PGM(SBM008) +
                          PARM('AP0543JQ' &FRCYMD_C &TOCYMD_C +
                          &FRDMYY_C &TODMYY_C &WPYMT &WOPYMT +
                          &PYTDTL &CSVYN))

             /**********************/
             /** sort by location **/
             /**********************/
             IF         COND(&SORTBY *EQ 2) THEN(CALL PGM(SBM006) +
                          PARM('AP0543J2' &FRCYMD_C &TOCYMD_C +
                          &FRDMYY_C &TODMYY_C &WPYMT &WOPYMT))

             CALL       PGM(MSGJOBQ) PARM('TCRCOMM_AP')

 END:        ENDPGM
