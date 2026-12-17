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
             PGM        &NAME
             DCL        &NAME *CHAR 10
             DCL        &QUE *CHAR 10
             DCL        &JOBD *CHAR 10
             DCL        &JOBQ *CHAR 10
             DCL        &RQSDTA *CHAR 256
             DCL        &LDAD *CHAR 10
             DCL        &OVRJOBQ *CHAR 10  /* OVERRIDE JOBQ */

             RTVDTAARA  DTAARA(*LDA (501 10)) RTNVAR(&LDAD)
             RTVDTAARA  DTAARA(*LDA (511 10)) RTNVAR(&OVRJOBQ)

             IF         COND(&LDAD = ' ') THEN(CHGVAR VAR(&LDAD) +
                          VALUE(&NAME))
             CALL       PGM(GETQJ) PARM(&QUE &JOBD &JOBQ &NAME)
             IF         COND(&OVRJOBQ *NE ' ') THEN(CHGVAR +
                          VAR(&JOBQ) VALUE(&OVRJOBQ))

 /*===============================================================*/
 /* If the override JOBD is "INTERACT" then just call the program */
 /*===============================================================*/
             IF         COND(&JOBD *EQ 'INTERACT') THEN(DO)
             CALL       PGM(&NAME)
             GOTO       CMDLBL(END)
             ENDDO


 NEXT:       CHGVAR     VAR(&RQSDTA) VALUE(' ')
             CHGVAR     VAR(&RQSDTA) VALUE('CALL ' ||&NAME)
             SBMJOB     JOB(&LDAD) JOBD(&JOBD) JOBQ(&JOBQ) OUTQ(&QUE) +
                          RQSDTA(&RQSDTA) INLLIBL(*JOBD) MSGQ(*WRKSTN)
             CALL       PGM(MSGJOBQ) PARM(&LDAD)

 END:        ENDPGM
