/*********************************************************************/
/** Program Name : ARR769CL                                         **/
/** Created On   : 06/01/2010                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : A/R Voucher Details Maintenance CLP (used in AFD **/
/**              : menu)                                            **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&CASHER) TYPE(*DEC) LEN(5 0) VALUE(0)
             DCL        VAR(&DRAWNO) TYPE(*DEC) LEN(3 0) VALUE(0)
             DCL        VAR(&STORNO) TYPE(*DEC) LEN(3 0) VALUE(0)
             DCL        VAR(&TXNCEN) TYPE(*DEC) LEN(1 0) VALUE(0)
             DCL        VAR(&TXNYMD) TYPE(*DEC) LEN(6 0) VALUE(0)

             /********************************/
             /** to call maintenance screen **/
             /********************************/
             CALL       PGM(ARR769) PARM(&CASHER &DRAWNO &STORNO +
                          &TXNCEN &TXNYMD)

             ENDPGM
