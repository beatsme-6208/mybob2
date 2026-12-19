/**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**/
/** Modified On  : 19/06/1998                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : pass out two more parameters from ap0822 program **/
/**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**/
/*  Modified On  :  07/09/2010                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to cater multiple vendor selection               */
/*********************************************************************/
/*  Modified On  :  03/09/2014                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to cater sort by country & currency code;        */
/*               :  & csv format                                     */
/*********************************************************************/
/*  Modified On  :  06/08/2020                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to cater breakdown by dept for summary listing   */
/*********************************************************************/

             /* CL TO START AGEING BY CYCLE LISTS */
             PGM        PARM(&TYPE)

             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TYPE) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELNAM) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CANCEL) TYPE(*CHAR) LEN(8)
             DCL        VAR(&XDATE) TYPE(*CHAR) LEN(6)
             DCL        VAR(&BACKPT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&LOCAL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCFRG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SORTBY) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CSVYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DEPTYN) TYPE(*CHAR) LEN(1)

             CHGVAR     VAR(&SELNAM) VALUE('              SELECT +
                          COMPANY FOR AGEING REPORTS             ')

             CALL       PGM(GL0026) PARM(&SELNAM &CANCEL)

             IF         COND(&CANCEL *EQ 'CANCEL') THEN(GOTO +
                          CMDLBL(END))

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WORKFILE' &MBR)
             OVRDBF     FILE(WORKFILE) MBR(&MBR)

             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR)
             OVRDBF     FILE(WRKDPT) MBR(&MBR)

             CALL       PGM(AP0822) PARM(&CANCOD &TYPE &XDATE +
                          &BACKPT &LOCAL &INCFRG &SORTBY &CSVYN +
                          &DEPTYN)

             IF         COND(&CANCOD = 'CANCEL') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('WORKFILE' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKDPT' &MBR)
             GOTO       CMDLBL(END)
             ENDDO

             IF         COND(&BACKPT = 'Y') THEN(DO)
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('AP_AGE_RPT')
/***         CALL       PGM(SBM004) PARM('AP0842JQ' &MBR &XDATE +
                          &LOCAL &INCFRG) ***/
/***         CALL       PGM(SBM006) PARM('AP0842JQ' &MBR &XDATE +
                          &LOCAL &INCFRG &SORTBY &CSVYN) ***/
             CALL       PGM(SBM007) PARM('AP0842JQ' &MBR &XDATE +
                          &LOCAL &INCFRG &SORTBY &CSVYN &DEPTYN)
             CALL       PGM(MSGJOBQ) PARM('AP_AGE_RPT')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
             GOTO       END
             ENDDO

             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('AP_AGE_RPT')
/***         CALL       PGM(SBM004) PARM('AP0823CL' &MBR &XDATE +
                          &LOCAL &INCFRG) ***/
/***         CALL       PGM(SBM006) PARM('AP0823CL' &MBR &XDATE +
                          &LOCAL &INCFRG &SORTBY &CSVYN) ***/
             CALL       PGM(SBM007) PARM('AP0823CL' &MBR &XDATE +
                          &LOCAL &INCFRG &SORTBY &CSVYN &DEPTYN)
             CALL       PGM(MSGJOBQ) PARM('AP_AGE_RPT')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

 END:        ENDPGM
