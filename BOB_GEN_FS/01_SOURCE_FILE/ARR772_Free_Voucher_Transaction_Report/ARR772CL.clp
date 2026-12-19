/*********************************************************************/
/** Program Name : ARR772CL                                         **/
/** Created On   : 04/01/2010                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print Free Voucher Transaction Report CLP        **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&TFYYMD_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TTYYMD_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&SALVAL_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&SALEQN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&TFYYMD_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TTYYMD_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SALVAL_C) TYPE(*CHAR) LEN(7)

             /***************************/
             /** to call prompt screen **/
             /***************************/
             CALL       PGM(ARR772) PARM(&TFYYMD_D &TTYYMD_D +
                          &SALVAL_D &SALEQN &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&TFYYMD_C) VALUE(&TFYYMD_D)
             CHGVAR     VAR(&TTYYMD_C) VALUE(&TTYYMD_D)
             CHGVAR     VAR(&SALVAL_C) VALUE(&SALVAL_D)

             /*******************************/
             /** to submit to print report **/
             /*******************************/
             SBMJOB     CMD(CALL PGM(ARR774JQ) PARM(&TFYYMD_C +
                          &TTYYMD_C &SALVAL_C &SALEQN)) JOB(FREE_VCHR)

             CALL       PGM(MSGJOBQ) PARM('FREE_VCHR')

 END:        ENDPGM
