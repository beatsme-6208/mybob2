/* @#$* Copyright Statement ********* Do not remove *********/
/************************************************************/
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
/************************************************************/
/*-----------------------------------------------------------*/
/* Modified On  : 6 July 95 / 4 Sept 95                      */
/* Modified By  : Lee Lay Eng                                */
/* Modification : - To pass the 2nd parameter as 'X' instead */
/*                  of ' ' and add a new parameter when      */
/*                  calling AP0041                           */
/*                - To add an additional parameter while     */
/*                  calling AP0039.                          */
/*-----------------------------------------------------------*/
             /* CL STREAM - RUN TO THE AP CHECK REGISTER */

             PGM
             DCL        &ERROR *CHAR 3
             OVRDBF     FILE(WORKFILE) MBR(CHEQUES)
             CALL       AP0041 ('X' ' ' 'X' ' ' &ERROR )
             IF         (&ERROR = 'YES') GOTO END

             CALL       AP0039 'YYN '           /* CONTROL FLAGS */
             DLTOVR     FILE(WORKFILE)

             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('CHECK_REG')
             CALL       PGM(SBMPGM) PARM('APCHEK05')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

 END:        ENDPGM
