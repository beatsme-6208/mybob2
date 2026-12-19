/*********************************************************************/
/** Program Name : SOE770CL                                         **/
/** Created On   : 29/07/2015                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print SA with DI & Payment Listing CLP           **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&SELLOC) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SELCTP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SFCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&STCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&SFDMYY_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STDMYY_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&SFCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&STCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&SFDMYY_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&STDMYY_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40)
             DCL        VAR(&RNDMYY_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&RUNTIM_D) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&RNDMYY_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&RUNTIM_C) TYPE(*CHAR) LEN(6)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             /*******************************/
             /** to add work files members **/
             /*******************************/
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR)
             OVRDBF     FILE(WRKDLC) MBR(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKBYR' &MBR)
             OVRDBF     FILE(WRKBYR) MBR(&MBR)

             /***************************/
             /** to call prompt screen **/
             /***************************/
             CALL       PGM(SOE770) PARM(&SELLOC &SELCTP &SFCYMD_D +
                          &STCYMD_D &SFDMYY_D &STDMYY_D &RNDMYY_D +
                          &RUNTIM_D &COMCOD &TITLE)

             /********************************************************/
             /** to delete members if user chooses to quit printing **/
             /********************************************************/
             IF         COND(&COMCOD *EQ 'KA') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDLC' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKBYR' &MBR)
             GOTO       CMDLBL(END)
             ENDDO      /** &comcod = 'ka' **/

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&SFCYMD_C) VALUE(&SFCYMD_D)
             CHGVAR     VAR(&STCYMD_C) VALUE(&STCYMD_D)
             CHGVAR     VAR(&SFDMYY_C) VALUE(&SFDMYY_D)
             CHGVAR     VAR(&STDMYY_C) VALUE(&STDMYY_D)
             CHGVAR     VAR(&RNDMYY_C) VALUE(&RNDMYY_D)
             CHGVAR     VAR(&RUNTIM_C) VALUE(&RUNTIM_D)

             /********************************/
             /** to submit to print listing **/
             /********************************/
             IF         COND((&RNDMYY_D *NE 0) *AND (&RUNTIM_D *NE +
                          0)) THEN(SBMJOB CMD(CALL PGM(SOE771JQ) +
                          PARM(&SELLOC &SELCTP &SFCYMD_C &STCYMD_C +
                          &SFDMYY_C &STDMYY_C &MBR &TITLE)) +
                          JOB(SADIPYM) SCDDATE(&RNDMYY_C) +
                          SCDTIME(&RUNTIM_C))
             ELSE       CMD(SBMJOB CMD(CALL PGM(SOE771JQ) +
                          PARM(&SELLOC &SELCTP &SFCYMD_C &STCYMD_C +
                          &SFDMYY_C &STDMYY_C &MBR &TITLE)) +
                          JOB(SADIPYM))

             CALL       PGM(MSGJOBQ) PARM('SADIPYM')

 END:        ENDPGM
