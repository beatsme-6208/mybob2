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
             /* CL TO START PROMPT FOR CASH OVER/SHORTAGE REPORT */
             PGM

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8) VALUE('D0000001')
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(6)

             CALL       PGM(ARR908) PARM(&CANCOD) /* SELECTION */

             IF         COND(&CANCOD = 'CANCEL') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO

             CALL       PGM(SBM001) PARM('ARR909JQ' &MBR)
             CALL       PGM(MSGJOBQ) PARM('ARR909JQ')

 END:        ENDPGM
