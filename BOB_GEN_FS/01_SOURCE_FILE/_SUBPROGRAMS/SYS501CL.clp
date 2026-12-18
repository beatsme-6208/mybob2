/*********************************************************************/
/** Program Name : SYS501CL                                         **/
/** Created On   : 17/11/2022                                       **/
/** Created By   : TAYLH                                            **/
/** Description  : Employee Master Search                           **/
/*********************************************************************/
             PGM

             /**********************************/
             /** to declare program variables **/
             /**********************************/
             DCL        VAR(&STAFF) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&MODE) TYPE(*CHAR) LEN(2) VALUE('IQ')
             DCL        VAR(&TYPE) TYPE(*CHAR) LEN(3) VALUE('NUM')

             /*******************************************************/
             CALL       PGM(SYS501) PARM(&STAFF &MODE &TYPE)

             ENDPGM
