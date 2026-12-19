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
             /* INQUIRE INTO APHIST - PROMPT FOR DATE & VENDOR */
             PGM
             DCL        VAR(&SEL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('LIMITS' &MBR)

 AGN:        OVRDBF     FILE(LIMITS) MBR(&MBR)
             CHGVAR     VAR(&SEL) VALUE(N)

             CALL       PGM(AP0047) PARM(&SEL)
             DLTOVR     FILE(LIMITS)

             IF         COND(&SEL *EQ 'N') THEN(DO)
             CALL       ZAPMBR ('LIMITS' &MBR)
             GOTO       END
             ENDDO

             IF         COND(&SEL *EQ 'R') THEN(DO)
             CLRPFM     FILE(LIMITS) MBR(&MBR)
             GOTO       CMDLBL(AGN)
             ENDDO

             CALL       PGM(SBM001) PARM('AP0048JQ' &MBR)
             CALL       PGM(MSGJOBQ) PARM('AP0048JQ')

 END:        ENDPGM
