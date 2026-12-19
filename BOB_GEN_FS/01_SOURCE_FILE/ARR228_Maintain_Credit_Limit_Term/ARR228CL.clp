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
             PGM
             DCL        VAR(&USER) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&CUST) TYPE(*DEC) LEN(9 0)
             DCL        &LVL   *CHAR 1    VALUE('I')
             DCL        &NAME  *CHAR 30
             DCL        &CMD   *CHAR 1
             DCL        &VAL   *CHAR 1

             /*    GET USER NUMBER          */
             CALL      ARR015 (&LVL &NAME &USER &CMD &VAL)

             IF         (&CMD *NE '7')  THEN(GOTO END)
             IF         (&VAL *NE 'Y')  THEN(GOTO END)

             CALL       ARR228 (&USER &CUST)

 END:        ENDPGM
