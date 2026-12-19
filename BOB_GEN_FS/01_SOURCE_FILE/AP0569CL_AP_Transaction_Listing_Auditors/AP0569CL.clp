/*********************************************************************/
/** Program Name : AP0569CL                                         **/
/** Created On   : 22/02/2017                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print AP Transaction Listing by Vendor CLP       **/
/**              : (for Auditors)                                   **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&SELVDR) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FRCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&TOCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40)
             DCL        VAR(&RNDMYY_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&RNTIME_D) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CSVYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SELTRD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SELEXP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SELFRT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&VDRCLS) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SORTBY) TYPE(*CHAR) LEN(1)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&FRCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&TOCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&RNDMYY_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&RNTIME_C) TYPE(*CHAR) LEN(6)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             /*******************************/
             /** to add work files members **/
             /*******************************/
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR)
             OVRDBF     FILE(WRKDPT) MBR(&MBR)

             /***************************/
             /** to call prompt screen **/
             /***************************/
             CALL       PGM(AP0569) PARM(&SELVDR &FRCYMD_D &TOCYMD_D +
                          &RNDMYY_D &RNTIME_D &CSVYN &SELTRD +
                          &SELEXP &SELFRT &VDRCLS &SORTBY &COMCOD +
                          &TITLE)

             /********************************************************/
             /** to delete members if user chooses to quit printing **/
             /********************************************************/
             IF         COND(&COMCOD *EQ 'KA') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDPT' &MBR)
             GOTO       CMDLBL(END)
             ENDDO      /** &comcod = 'ka' **/

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&FRCYMD_C) VALUE(&FRCYMD_D)
             CHGVAR     VAR(&TOCYMD_C) VALUE(&TOCYMD_D)
             CHGVAR     VAR(&RNDMYY_C) VALUE(&RNDMYY_D)
             CHGVAR     VAR(&RNTIME_C) VALUE(&RNTIME_D)

             /********************************/
             /** to submit to print listing **/
             /********************************/
             IF         COND((&RNDMYY_D *NE 0) *AND (&RNTIME_D *NE +
                          0)) THEN(SBMJOB CMD(CALL PGM(AP0570JQ) +
                          PARM(&SELVDR &FRCYMD_C &TOCYMD_C &CSVYN +
                          &SELTRD &SELEXP &SELFRT &VDRCLS &SORTBY +
                          &MBR &TITLE)) JOB(APTXN_VDR) +
                          SCDDATE(&RNDMYY_C) SCDTIME(&RNTIME_C))
             ELSE       CMD(SBMJOB CMD(CALL PGM(AP0570JQ) +
                          PARM(&SELVDR &FRCYMD_C &TOCYMD_C &CSVYN +
                          &SELTRD &SELEXP &SELFRT &VDRCLS &SORTBY +
                          &MBR &TITLE)) JOB(APTXN_VDR))

             CALL       PGM(MSGJOBQ) PARM('APTXN_VDR')

 END:        ENDPGM
