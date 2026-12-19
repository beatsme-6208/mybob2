/*********************************************************************/
/** Program Name : ARR962JQ                                         **/
/** Created On   : 15/10/2014                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Customer Ageing Report by Country Code JQ        **/
/*********************************************************************/
             PGM        PARM(&DATE &MBRX &CUSFLG)

             /**************************/
             /** to declare variables **/
             /**************************/
             DCL        VAR(&DATE) TYPE(*CHAR) LEN(6)
             DCL        VAR(&MBRX) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CUSFLG) TYPE(*CHAR) LEN(1)

             /***********************/
             /** to override files **/
             /***********************/
             OVRDBF     FILE(ARAGEF) MBR(&MBRX) SHARE(*YES)

             CHKOBJ     OBJ(ARAGEX) OBJTYPE(*FILE) MBR(&MBRX)
             MONMSG     MSGID(CPF9815) EXEC(GOTO CMDLBL(SKIP))
             OVRDBF     FILE(ARAGEX) MBR(&MBRX)

 SKIP:
             /**************************/
             /** to add arawrk member **/
             /**************************/
             CALL       PGM(ADDMBR) PARM('ARAWRK' &MBRX)
             OVRDBF     FILE(ARAWRK) MBR(&MBRX)

             /*******************************/
             /** to write aragef to arawrk **/
             /*******************************/
             CALL       PGM(ARR962A) PARM(&CUSFLG)

             /*****************************************************/
             /** to print customer ageing report by country code **/
             /*****************************************************/
             OVRPRTF    FILE(ARR962RP) DUPLEX(*YES) MAXRCDS(*NOMAX)

             CALL       PGM(ARR962) PARM(&DATE &CUSFLG)

             /*******************************************/
             /** to close files & delete arawrk member **/
             /*******************************************/
             DLTOVR     FILE(ARAGEF)
             DLTOVR     FILE(ARAWRK)

             CHKOBJ     OBJ(ARAGEX) OBJTYPE(*FILE) MBR(&MBRX)
             MONMSG     MSGID(CPF9815) EXEC(GOTO CMDLBL(SKIP1))
             DLTOVR     FILE(ARAGEX)

 SKIP1:
             CALL       PGM(ZAPMBR) PARM('ARAWRK' &MBRX)

             ENDPGM
