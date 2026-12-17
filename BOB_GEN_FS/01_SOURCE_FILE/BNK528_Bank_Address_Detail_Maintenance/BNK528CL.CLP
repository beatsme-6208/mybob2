/*********************************************************************/
/** Program Name : BNK528CL                                         **/
/** Created On   : 04/06/2004                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Bank Address Detail Maintenance CLP              **/
/*********************************************************************/
             PGM        PARM(&FLAG) /** &flag = A-AFD, E-EDU **/

             /**************************/
             /** to declare variables **/
             /**************************/
             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&LVL) TYPE(*CHAR) LEN(1) VALUE(' ')
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&RPTTYP) TYPE(*CHAR) LEN(1) VALUE(' ')
             DCL        VAR(&SCHCD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&USR400) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOB) TYPE(*CHAR) LEN(10)

             /*************************************************/
             /** to check if user is registered as bank user **/
             /*************************************************/
             RTVJOBA    USER(&USR400)
             RTVJOBA    JOB(&JOB)

             CALL       PGM(BNK500) PARM(&LVL &USR400 &CMD &SCHCD +
                          &RPTTYP)
             IF         COND(&CMD *NE '7') THEN(GOTO CMDLBL(END))

             /*****************************************************/
             /** to call bank address detail maintenance program **/
             /*****************************************************/
             CALL       PGM(BNK528) PARM(&FLAG)

 END:        ENDPGM
