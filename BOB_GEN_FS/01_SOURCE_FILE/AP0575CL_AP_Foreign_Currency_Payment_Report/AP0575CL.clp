/*********************************************************************/
/** Program Name : AP0575CL                                         **/
/** Created On   : 28/07/2020                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print AP Foreign Currency Payment Report CLP     **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             /**************************/
             /** to add wrkpid member **/
             /**************************/
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKPID' &MBR)
             OVRDBF     FILE(WRKPID) MBR(&MBR)

             /***************************/
             /** to call prompt screen **/
             /***************************/
             CALL       PGM(AP0575) PARM(&COMCOD &TITLE)

             /********************************************************/
             /** to delete members if user chooses to quit printing **/
             /********************************************************/
             IF         COND(&COMCOD *EQ 'KA') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKPID' &MBR)
             GOTO       CMDLBL(END)
             ENDDO      /** &comcod = 'ka' **/

             /********************************/
             /** to submit to print listing **/
             /********************************/
             SBMJOB     CMD(CALL PGM(AP0576JQ) PARM(&MBR &TITLE))

 END:        ENDPGM
