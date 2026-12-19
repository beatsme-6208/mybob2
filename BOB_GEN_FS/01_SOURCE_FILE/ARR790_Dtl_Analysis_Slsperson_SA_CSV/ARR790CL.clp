/*********************************************************************/
/** Program Name : ARR790CL                                         **/
/** Created On   : 17/09/2018                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print Detail Analysis by Salesperson in CSV      **/
/**              : format (SA in status 5 & 6 only)                 **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&SLPNO) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&SLPNO_C) TYPE(*CHAR) LEN(5)

             /***************************/
             /** to call prompt screen **/
             /***************************/
             CALL       PGM(ARR790) PARM(&SLPNO &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&SLPNO_C) VALUE(&SLPNO)

             /*******************************/
             /** to submit to print report **/
             /*******************************/
             SBMJOB     CMD(CALL PGM(ARR791JQ) PARM(&SLPNO_C)) +
                          JOB(DTL_ANAL)

             CALL       PGM(MSGJOBQ) PARM('DTL_ANAL')

 END:        ENDPGM
