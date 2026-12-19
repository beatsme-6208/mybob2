/*********************************************************************/
/** Program Name : ARR796CL                                         **/
/** Created On   : 13/05/2024                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : AR Journal Transaction Listing in CSV CLP        **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&FRCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&TOCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&FRCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&TOCYMD_C) TYPE(*CHAR) LEN(7)

             /***************************/
             /** to call prompt screen **/
             /***************************/
             CALL       PGM(ARR796) PARM(&FRCYMD_D &TOCYMD_D &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&FRCYMD_C) VALUE(&FRCYMD_D)
             CHGVAR     VAR(&TOCYMD_C) VALUE(&TOCYMD_D)

             /***********************/
             /** to submit listing **/
             /***********************/
             SBMJOB     CMD(CALL PGM(ARR797JQ) PARM(&FRCYMD_C +
                          &TOCYMD_C)) JOB(ARJRL_TXN)

             CALL       PGM(MSGJOBQ) PARM('ARJRL_TXN')

 END:        ENDPGM
