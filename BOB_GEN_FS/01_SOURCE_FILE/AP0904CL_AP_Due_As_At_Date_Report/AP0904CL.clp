/**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**/
/** Created On   : 17/03/2010                                       **/
/** Created By   : Janice Tay                                       **/
/*********************************************************************/
/** Modified On  : 30/09/2014                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to add new printing - foreign currency only,     **/
/**              : by vendor name, currency code                    **/
/*********************************************************************/
/** Modified On  : 22/02/2018                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to add download in csv                           **/
/*********************************************************************/

             /* CL TO START AGEING BY CYCLE LISTS */
             PGM        PARM(&TYPE)

             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TYPE) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELNAM) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CANCEL) TYPE(*CHAR) LEN(8)
             DCL        VAR(&LOCAL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCFRG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&OLYFRG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&OLYFR2) TYPE(*CHAR) LEN(1)
             DCL        VAR(&OLYFR3) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CSVYN) TYPE(*CHAR) LEN(1)

             CHGVAR     VAR(&SELNAM) VALUE('              SELECT +
                          COMPANY FOR AP DUE REPORTS             ')

             CALL       PGM(GL0026) PARM(&SELNAM &CANCEL)

             IF         COND(&CANCEL *EQ 'CANCEL') THEN(GOTO +
                          CMDLBL(END))

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WORKFILE' &MBR)
             OVRDBF     FILE(WORKFILE) MBR(&MBR)
             CALL       PGM(AP0904) PARM(&CANCOD &TYPE &LOCAL +
                          &INCFRG &OLYFRG &OLYFR2 &OLYFR3 &CSVYN)

             IF         COND(&CANCOD = 'CANCEL') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WORKFILE' &MBR)
             GOTO       CMDLBL(END)
             ENDDO

             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('AP_DUE_RPT')
/**          CALL       PGM(SBM005) PARM('AP0905JQ' &MBR &LOCAL +
                          &INCFRG &OLYFRG &OLYFR2) **/
/***         CALL       PGM(SBM006) PARM('AP0905JQ' &MBR &LOCAL +
                          &INCFRG &OLYFRG &OLYFR2 &OLYFR3) ***/
             CALL       PGM(SBM007) PARM('AP0905JQ' &MBR &LOCAL +
                          &INCFRG &OLYFRG &OLYFR2 &OLYFR3 &CSVYN)
             CALL       PGM(MSGJOBQ) PARM('AP_DUE_RPT')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

 END:        ENDPGM
