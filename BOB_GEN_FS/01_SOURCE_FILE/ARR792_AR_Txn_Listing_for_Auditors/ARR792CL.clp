/*********************************************************************/
/** Program Name : ARR792CL                                         **/
/** Created On   : 24/02/2022                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print AR Transaction Listing (for Auditors) CLP  **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&INVTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SELCTP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TFCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&TTCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&RPTLVL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40)
             DCL        VAR(&RUNDTE_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&RUNTIM_D) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CSVYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&TFCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&TTCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&RUNDTE_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&RUNTIM_C) TYPE(*CHAR) LEN(6)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             /*****************************/
             /** to add work file member **/
             /*****************************/
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKBYR' &MBR)
             OVRDBF     FILE(WRKBYR) MBR(&MBR)

             /***************************/
             /** to call prompt screen **/
             /***************************/
             CALL       PGM(ARR792) PARM(&INVTYP &SELCTP &TFCYMD_D +
                          &TTCYMD_D &RPTLVL &RUNDTE_D &RUNTIM_D +
                          &CSVYN &COMCOD &TITLE)

             /********************************************************/
             /** to delete members if user chooses to quit printing **/
             /********************************************************/
             IF         COND(&COMCOD *EQ 'KA') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKBYR' &MBR)
             GOTO       CMDLBL(END)
             ENDDO      /** &comcod = 'ka' **/

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&TFCYMD_C) VALUE(&TFCYMD_D)
             CHGVAR     VAR(&TTCYMD_C) VALUE(&TTCYMD_D)
             CHGVAR     VAR(&RUNDTE_C) VALUE(&RUNDTE_D)
             CHGVAR     VAR(&RUNTIM_C) VALUE(&RUNTIM_D)

             /********************************/
             /** to submit to print listing **/
             /********************************/
             IF         COND((&RUNDTE_D *NE 0) *AND (&RUNTIM_D *NE +
                          0)) THEN(SBMJOB CMD(CALL PGM(ARR793JQ) +
                          PARM(&INVTYP &SELCTP &TFCYMD_C &TTCYMD_C +
                          &RPTLVL &CSVYN &MBR &TITLE)) +
                          JOB(ARTXN_LIST) SCDDATE(&RUNDTE_C) +
                          SCDTIME(&RUNTIM_C))
             ELSE       CMD(SBMJOB CMD(CALL PGM(ARR793JQ) +
                          PARM(&INVTYP &SELCTP &TFCYMD_C &TTCYMD_C +
                          &RPTLVL &CSVYN &MBR &TITLE)) JOB(ARTXN_LIST))

             CALL       PGM(MSGJOBQ) PARM('ARTXN_LIST')

 END:        ENDPGM
