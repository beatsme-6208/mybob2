/*********************************************************************/
/** Program Name : ARR781CL                                         **/
/** Created On   : 25/08/2015                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print Cashiering Txn (Cash/Chq/TT/GIRO) List CLP **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&CSHRNO_D) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&DRAWST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DRAWNO_D) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&STORNO_D) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&TXDMYY_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TXCENT_D) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&TXYMD_D) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&CSHRNO_C) TYPE(*CHAR) LEN(5)
             DCL        VAR(&DRAWNO_C) TYPE(*CHAR) LEN(3)
             DCL        VAR(&STORNO_C) TYPE(*CHAR) LEN(3)
             DCL        VAR(&TXDMYY_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TXCENT_C) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TXYMD_C) TYPE(*CHAR) LEN(6)

             /***************************/
             /** to call prompt screen **/
             /***************************/
             CALL       PGM(ARR781) PARM(&CSHRNO_D &DRAWST &DRAWNO_D +
                          &STORNO_D &TXDMYY_D &TXCENT_D &TXYMD_D +
                          &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&CSHRNO_C) VALUE(&CSHRNO_D)
             CHGVAR     VAR(&DRAWNO_C) VALUE(&DRAWNO_D)
             CHGVAR     VAR(&STORNO_C) VALUE(&STORNO_D)
             CHGVAR     VAR(&TXDMYY_C) VALUE(&TXDMYY_D)
             CHGVAR     VAR(&TXCENT_C) VALUE(&TXCENT_D)
             CHGVAR     VAR(&TXYMD_C) VALUE(&TXYMD_D)

             /********************************/
             /** to submit to print listing **/
             /********************************/
             SBMJOB     CMD(CALL PGM(ARR782JQ) PARM(&CSHRNO_C +
                          &DRAWST &DRAWNO_C &STORNO_C &TXDMYY_C +
                          &TXCENT_C &TXYMD_C))

 END:        ENDPGM
