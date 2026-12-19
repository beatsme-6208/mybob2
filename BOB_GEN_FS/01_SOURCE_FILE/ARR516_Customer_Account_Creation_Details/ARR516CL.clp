/*********************************************************************/
/** Program Name : ARR516CL                                         **/
/** Created On   : 21/11/2007                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : to print customer account creation details CLP   **/
/*********************************************************************/
             PGM

             /**************************/
             /** to declare variables **/
             /**************************/
             DCL        VAR(&FCRDTE_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&TCRDTE_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&FRCRDT_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TOCRDT_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FCRDTE_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&TCRDTE_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&FRCRDT_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TOCRDT_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CUSTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             /***************************/
             /** to call screen prompt **/
             /***************************/
             CALL       PGM(ARR516) PARM(&FCRDTE_D &TCRDTE_D +
                          &FRCRDT_D &TOCRDT_D &CUSTYP &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&FCRDTE_C) VALUE(&FCRDTE_D)
             CHGVAR     VAR(&TCRDTE_C) VALUE(&TCRDTE_D)
             CHGVAR     VAR(&FRCRDT_C) VALUE(&FRCRDT_D)
             CHGVAR     VAR(&TOCRDT_C) VALUE(&TOCRDT_D)

             /********************************/
             /** to submit job to job queue **/
             /********************************/
             SBMJOB     CMD(CALL PGM(ARR517JQ) PARM(&FCRDTE_C +
                          &TCRDTE_C &FRCRDT_C &TOCRDT_C &CUSTYP))

 END:        ENDPGM
