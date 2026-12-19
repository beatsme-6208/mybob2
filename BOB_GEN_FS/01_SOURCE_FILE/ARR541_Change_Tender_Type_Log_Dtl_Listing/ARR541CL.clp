/*********************************************************************/
/** Program Name : ARR541CL                                         **/
/** Created On   : 14/09/2009                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print Change Tender Type Log Details Listing CLP **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&SELSTR) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DCHGFM_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&DCHGTO_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&DCHGFM_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&DCHGTO_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             /*******************************************************/
             /** to add wrkdlc member for multiple store selection **/
             /*******************************************************/
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR)
             OVRDBF     FILE(WRKDLC) MBR(&MBR)

             /***************************/
             /** to call prompt screen **/
             /***************************/
             CALL       PGM(ARR541) PARM(&SELSTR &DCHGFM_D &DCHGTO_D +
                          &COMCOD)

             /*******************************************************/
             /** to delete wrkdlc if user chooses to quit printing **/
             /*******************************************************/
             IF         COND(&COMCOD *EQ 'KA') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDLC' &MBR)
             GOTO       CMDLBL(END)
             ENDDO      /** &comcod = 'ka' **/

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&DCHGFM_C) VALUE(&DCHGFM_D)
             CHGVAR     VAR(&DCHGTO_C) VALUE(&DCHGTO_D)

             /********************************/
             /** to submit to print listing **/
             /********************************/
             SBMJOB     CMD(CALL PGM(ARR544JQ) PARM(&SELSTR +
                          &DCHGFM_C &DCHGTO_C &MBR)) JOB(CHG_TENDER)

             CALL       PGM(MSGJOBQ) PARM('CHG_TENDER')

 END:        ENDPGM
