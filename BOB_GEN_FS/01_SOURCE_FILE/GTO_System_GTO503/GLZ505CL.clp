/*********************************************************************/
/** Program Name : GLZ505CL                                         **/
/** Created On   : 16/09/2016                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print GTO Report for Auditor CLP                 **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&RPTNAM) TYPE(*CHAR) LEN(12)
             DCL        VAR(&FRYYMD_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TOYYMD_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FFSPER_D) TYPE(*DEC) LEN(2 0)
             DCL        VAR(&TFSPER_D) TYPE(*DEC) LEN(2 0)
             DCL        VAR(&TFSCEN_D) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&TFSYR_D) TYPE(*DEC) LEN(2 0)
             DCL        VAR(&RNDMYY_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&RNTIME_D) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&FRYYMD_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TOYYMD_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&FFSPER_C) TYPE(*CHAR) LEN(2)
             DCL        VAR(&TFSPER_C) TYPE(*CHAR) LEN(2)
             DCL        VAR(&TFSCEN_C) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TFSYR_C) TYPE(*CHAR) LEN(2)
             DCL        VAR(&RNDMYY_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&RNTIME_C) TYPE(*CHAR) LEN(6)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             /*******************************/
             /** to add work files members **/
             /*******************************/
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR)
             OVRDBF     FILE(WRKDLC) MBR(&MBR)

             /***************************/
             /** to call prompt screen **/
             /***************************/
             CALL       PGM(GLZ505) PARM(&RPTNAM &FRYYMD_D &TOYYMD_D +
                          &FFSPER_D &TFSPER_D &TFSCEN_D &TFSYR_D +
                          &RNDMYY_D &RNTIME_D &COMCOD)

             /********************************************************/
             /** to delete members if user chooses to quit printing **/
             /********************************************************/
             IF         COND(&COMCOD *EQ 'KA') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDLC' &MBR)
             GOTO       CMDLBL(END)
             ENDDO      /** &comcod = 'ka' **/

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&FRYYMD_C) VALUE(&FRYYMD_D)
             CHGVAR     VAR(&TOYYMD_C) VALUE(&TOYYMD_D)
             CHGVAR     VAR(&FFSPER_C) VALUE(&FFSPER_D)
             CHGVAR     VAR(&TFSPER_C) VALUE(&TFSPER_D)
             CHGVAR     VAR(&TFSCEN_C) VALUE(&TFSCEN_D)
             CHGVAR     VAR(&TFSYR_C) VALUE(&TFSYR_D)
             CHGVAR     VAR(&RNDMYY_C) VALUE(&RNDMYY_D)
             CHGVAR     VAR(&RNTIME_C) VALUE(&RNTIME_D)

             /********************************/
             /** to submit to print listing **/
             /********************************/
             IF         COND((&RNDMYY_D *NE 0) *AND (&RNTIME_D *NE +
                          0)) THEN(SBMJOB CMD(CALL PGM(GLZ506JQ) +
                          PARM(&RPTNAM &FRYYMD_C &TOYYMD_C +
                          &FFSPER_C &TFSPER_C &TFSCEN_C &TFSYR_C +
                          &MBR)) JOB(GTO_AUDIT) SCDDATE(&RNDMYY_C) +
                          SCDTIME(&RNTIME_C))
             ELSE       CMD(SBMJOB CMD(CALL PGM(GLZ506JQ) +
                          PARM(&RPTNAM &FRYYMD_C &TOYYMD_C +
                          &FFSPER_C &TFSPER_C &TFSCEN_C &TFSYR_C +
                          &MBR)) JOB(GTO_AUDIT))

             CALL       MSGJOBQ ('GTO_AUDIT')

 END:        ENDPGM
