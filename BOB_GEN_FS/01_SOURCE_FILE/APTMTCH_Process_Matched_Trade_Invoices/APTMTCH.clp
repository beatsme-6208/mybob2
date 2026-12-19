/*==================================================================*/
/* APTMTCH - POST FROM APUMCH TO APOPEN AND CREATE GLJENT BATCH     */
/*==================================================================*/
/************************************************************/
/******                                                 *****/
/****** MODIFIED ON : 01/04/93                          *****/
/****** PROGRAMMER  : CATHEIRNE KONG CK                 *****/
/****** YAMAHA REQ  : GST                               *****/
/****** NOTES       : CHECK IF RECORD DUPLICATE IN      *****/
/******               APOPEN/APHIST                     *****/
/******                                                 *****/
/*********************************************************************/
/*  Modified On  :  14/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to cater foreign amounts for foreign vendors     */
/*********************************************************************/
             PGM
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&NUMBER) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&DESC) TYPE(*CHAR) LEN(35)
             DCL        VAR(&OKAY) TYPE(*CHAR) LEN(1)

             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             CHGVAR     VAR(&NUMBER) VALUE(00001)

/*==================================================================*/
/* CHECK OKAY FILE TO MAKE SURE THE LISTING PROGRAM HAS BEEN RUN.   */
/*==================================================================*/
             CALL       PGM(OKAY01) PARM(&NUMBER &DESC &OKAY)

             IF         COND(&OKAY *NE 'Y') THEN(DO)
             CHGVAR     VAR(&NUMBER) VALUE(12)
             CALL       PGM(MESSAG) PARM(&NUMBER)
             GOTO       CMDLBL(END)
             ENDDO

/*==================================================================*/
/* CHECK IF THERE IS ANY DUPLICATE RECORD IN APOPEN/APHIST          */
/*==================================================================*/
             CALL       PGM(APT022) PARM(&OKAY)
             IF         COND(&OKAY *NE 'Y') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO

/*==================================================================*/
/* PROMPT THE USER FOR THE VENDOR NUMBER OR ALL VENDORS             */
/*==================================================================*/
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WORKFILE' &MBR)
             OVRDBF     FILE(WORKFILE) MBR(&MBR)
             CALL       PGM(AP0068) PARM(&CANCOD)

             IF         COND(&CANCOD = 'CANCEL') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('WORKFILE' &MBR)
             GOTO       CMDLBL(END)
             ENDDO

/*==================================================================*/
/* FINALLY SUBMIT THE BATCH JOB IF ALL IS FINE.                     */
/*==================================================================*/
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('POST_INVCE')
/*********   CALL       PGM(SBM001) PARM('APTMTCHQ' &MBR)*******/
             CALL       PGM(SBM002) PARM('APTMTCHQ' &MBR &VENTYP)
             CALL       PGM(MSGJOBQ) PARM('POST_INVCE')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

END:         ENDPGM
