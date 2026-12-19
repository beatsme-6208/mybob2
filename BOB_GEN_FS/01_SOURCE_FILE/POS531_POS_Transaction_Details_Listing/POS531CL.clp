/*********************************************************************/
/** Program Name : POS531CL                                         **/
/** Created On   : 14/09/2011                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print POS Transaction Details Listing CLP        **/
/*********************************************************************/
/** Modified On  : 24/07/2014                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to add download in csv format                    **/
/*********************************************************************/
             PGM

             /*************************************/
             /** to initialise program variables **/
             /*************************************/
             DCL        VAR(&SELSTR) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SELDPT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&PFCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&PTCYMD_D) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40)
             DCL        VAR(&RUNDTE_D) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&RUNTIM_D) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CSVYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&PFCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&PTCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&RUNDTE_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&RUNTIM_C) TYPE(*CHAR) LEN(6)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             /*******************************/
             /** to add work files members **/
             /*******************************/
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR)
             OVRDBF     FILE(WRKDLC) MBR(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKDP' &MBR)
             OVRDBF     FILE(WRKDP) MBR(&MBR)

             /***************************/
             /** to call prompt screen **/
             /***************************/
/**          CALL       PGM(POS531) PARM(&SELSTR &SELDPT &PFCYMD_D +
                       &PTCYMD_D &RUNDTE_D &RUNTIM_D &COMCOD &TITLE)**/
             CALL       PGM(POS531) PARM(&SELSTR &SELDPT &PFCYMD_D +
                          &PTCYMD_D &RUNDTE_D &RUNTIM_D &CSVYN +
                          &COMCOD &TITLE)

             /********************************************************/
             /** to delete members if user chooses to quit printing **/
             /********************************************************/
             IF         COND(&COMCOD *EQ 'KA') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDLC' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKDP' &MBR)
             GOTO       CMDLBL(END)
             ENDDO      /** &comcod = 'ka' **/

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&PFCYMD_C) VALUE(&PFCYMD_D)
             CHGVAR     VAR(&PTCYMD_C) VALUE(&PTCYMD_D)
             CHGVAR     VAR(&RUNDTE_C) VALUE(&RUNDTE_D)
             CHGVAR     VAR(&RUNTIM_C) VALUE(&RUNTIM_D)

             /********************************/
             /** to submit to print listing **/
             /********************************/
/***         IF         COND((&RUNDTE_D *NE 0) *AND (&RUNTIM_D *NE +
                          0)) THEN(SBMJOB CMD(CALL PGM(POS532JQ) +
                          PARM(&SELSTR &SELDPT &PFCYMD_C &PTCYMD_C +
                          &MBR &TITLE)) JOB(POSTXN_DTL) +
                          SCDDATE(&RUNDTE_C) SCDTIME(&RUNTIM_C)) +
             ELSE       CMD(SBMJOB CMD(CALL PGM(POS532JQ) +
                          PARM(&SELSTR &SELDPT &PFCYMD_C &PTCYMD_C +
                          &MBR &TITLE)) JOB(POSTXN_DTL))       ***/
             IF         COND((&RUNDTE_D *NE 0) *AND (&RUNTIM_D *NE +
                          0)) THEN(SBMJOB CMD(CALL PGM(POS532JQ) +
                          PARM(&SELSTR &SELDPT &PFCYMD_C &PTCYMD_C +
                          &CSVYN &MBR &TITLE)) JOB(POSTXN_DTL) +
                          SCDDATE(&RUNDTE_C) SCDTIME(&RUNTIM_C))
             ELSE       CMD(SBMJOB CMD(CALL PGM(POS532JQ) +
                          PARM(&SELSTR &SELDPT &PFCYMD_C &PTCYMD_C +
                          &CSVYN &MBR &TITLE)) JOB(POSTXN_DTL))

             CALL       PGM(MSGJOBQ) PARM('POSTXN_DTL')

 END:        ENDPGM
