/*********************************************************************/
/** Program Name : ARR583CL                                         **/
/** Created On   : 12/04/2013                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Unpaid Credit Card Dummy Invoice Listing CLP     **/
/*********************************************************************/
             PGM

             /**********************************/
             /** to declare program variables **/
             /**********************************/
             DCL        VAR(&CUSTNO_D) TYPE(*DEC) LEN(9 0)
             DCL        VAR(&CFCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&CTCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&CFDMYY_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CTDMYY_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CUSTNO_C) TYPE(*CHAR) LEN(9)
             DCL        VAR(&CFCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&CTCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&CFDMYY_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTDMYY_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             /****************************/
             /** to prompt entry screen **/
             /****************************/
             CALL       PGM(ARR583) PARM(&CUSTNO_D &CFCYMD_D +
                          &CTCYMD_D &CFDMYY_D &CTDMYY_D &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&CUSTNO_C) VALUE(&CUSTNO_D)
             CHGVAR     VAR(&CFCYMD_C) VALUE(&CFCYMD_D)
             CHGVAR     VAR(&CTCYMD_C) VALUE(&CTCYMD_D)
             CHGVAR     VAR(&CFDMYY_C) VALUE(&CFDMYY_D)
             CHGVAR     VAR(&CTDMYY_C) VALUE(&CTDMYY_D)

             /************************************/
             /** to submit job to print listing **/
             /************************************/
             SBMJOB     CMD(CALL PGM(ARR584JQ) PARM(&CUSTNO_C +
                          &CFCYMD_C &CTCYMD_C &CFDMYY_C &CTDMYY_C)) +
                          JOB(CCINV_LIST)

             CALL       PGM(MSGJOBQ) PARM('CCINV_LIST')

END:         ENDPGM
