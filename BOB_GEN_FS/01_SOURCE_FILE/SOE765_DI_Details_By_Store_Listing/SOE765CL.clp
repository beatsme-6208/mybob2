/*********************************************************************/
/** Program Name : SOE765CL                                         **/
/** Created On   : 12/05/2015                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print DI Details by Store Listing CLP            **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&SELSTR) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DFCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&DTCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40)
             DCL        VAR(&RNDMYY_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&RNTIME_D) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&DFCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&DTCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&RNDMYY_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&RNTIME_C) TYPE(*CHAR) LEN(6)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             /*****************************/
             /** to add work file member **/
             /*****************************/
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR)
             OVRDBF     FILE(WRKDLC) MBR(&MBR)

             /***************************/
             /** to call prompt screen **/
             /***************************/
             CALL       PGM(SOE765) PARM(&SELSTR &DFCYMD_D &DTCYMD_D +
                          &RNDMYY_D &RNTIME_D &COMCOD &TITLE)

             /*******************************************************/
             /** to delete member if user chooses to quit printing **/
             /*******************************************************/
             IF         COND(&COMCOD *EQ 'KA') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDLC' &MBR)
             GOTO       CMDLBL(END)
             ENDDO      /** &comcod = 'ka' **/

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&DFCYMD_C) VALUE(&DFCYMD_D)
             CHGVAR     VAR(&DTCYMD_C) VALUE(&DTCYMD_D)
             CHGVAR     VAR(&RNDMYY_C) VALUE(&RNDMYY_D)
             CHGVAR     VAR(&RNTIME_C) VALUE(&RNTIME_D)

             /********************************/
             /** to submit to print listing **/
             /********************************/
             IF         COND((&RNDMYY_D *NE 0) *AND (&RNTIME_D *NE +
                          0)) THEN(SBMJOB CMD(CALL PGM(SOE766JQ) +
                          PARM(&SELSTR &DFCYMD_C &DTCYMD_C &MBR +
                          &TITLE)) JOB(DI_STR) SCDDATE(&RNDMYY_C) +
                          SCDTIME(&RNTIME_C))
             ELSE       CMD(SBMJOB CMD(CALL PGM(SOE766JQ) +
                          PARM(&SELSTR &DFCYMD_C &DTCYMD_C &MBR +
                          &TITLE)) JOB(DI_STR))

             CALL       PGM(MSGJOBQ) PARM('DI_STR')

 END:        ENDPGM
