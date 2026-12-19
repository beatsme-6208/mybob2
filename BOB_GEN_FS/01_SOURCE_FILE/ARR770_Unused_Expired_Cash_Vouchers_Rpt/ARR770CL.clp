/*********************************************************************/
/** Program Name : ARR770CL                                         **/
/** Created On   : 15/01/2010                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print Unused Expired Cash Vouchers Report CLP    **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&EFYYMD_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ETYYMD_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&EFYYMD_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&ETYYMD_C) TYPE(*CHAR) LEN(8)

             /***************************/
             /** to call prompt screen **/
             /***************************/
             CALL       PGM(ARR770) PARM(&EFYYMD_D &ETYYMD_D &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&EFYYMD_C) VALUE(&EFYYMD_D)
             CHGVAR     VAR(&ETYYMD_C) VALUE(&ETYYMD_D)

             /*******************************/
             /** to submit to print report **/
             /*******************************/
             SBMJOB     CMD(CALL PGM(ARR771JQ) PARM(&EFYYMD_C +
                          &ETYYMD_C)) JOB(CASH_VCHR)

             CALL       PGM(MSGJOBQ) PARM('CASH_VCHR')

 END:        ENDPGM
