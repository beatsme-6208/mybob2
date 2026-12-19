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
             PGM
             DCL        &CMP    *DEC  3
             DCL        &FACT   *DEC  6
             DCL        &VDR    *DEC  6
             DCL        &TYP    *CHAR 1
             DCL        &HLDRLS *CHAR 4
             DCL        &CNL *CHAR 8

             CALL       AP0517 (&CMP &FACT &VDR &TYP &HLDRLS &CNL)

             IF         (&CNL *EQ 'CANCEL  ') THEN(GOTO END)

             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('HLDRLS_INV')
             CALL       SBM005 ('AP0517JQ' &CMP &FACT &VDR &TYP &HLDRLS)
             CALL       MSGJOBQ 'HLDRLS_INV'
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

END:         ENDPGM
