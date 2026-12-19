/* @#$* Copyright Statement ********* Do not remove *********/
/************************************************************/
/************************************************************/
/******                                                 *****/
/******  Copyright JDA Software Services Inc. All       *****/
/******  rights reserved. This program is protected     *****/
/******  by the copyright Act of 1976, as amended, as   *****/
/******  an unpublished work and the foregoing notice   *****/
/******  and legend shall not be deemed to constitute   *****/
/******  publication or an intent to publish thereunder.*****/
/******  This program is proprietary and confidential   *****/
/******  information of JDA Software Services Inc., and *****/
/******  may be disclosed and used only as authorized   *****/
/******  in the license Agreement controlling such      *****/
/******  disclosure and use.                            *****/
/******                                                 *****/
/************************************************************/
/************************************************************/
             /* CL TO RUN AP TRIAL BALANCE */
             PGM

             DCL        VAR(&SELCMP) TYPE(*DEC) LEN(3) VALUE(0)
             DCL        VAR(&SELTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SELDAT) TYPE(*DEC) LEN(6) VALUE(0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(6)

             CALL       PGM(AP0146) PARM(&SELCMP &SELTYP &SELDAT +
                          &CANCOD)
             IF         COND(&CANCOD = 'CANCEL') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO

             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('AP_TRL_BAL')
             CALL       PGM(SBM003) PARM('AP0146JQ' &SELCMP &SELTYP +
                          &SELDAT)
             CALL       PGM(MSGJOBQ) PARM('AP_TRL_BAL')

 END:        ENDPGM
