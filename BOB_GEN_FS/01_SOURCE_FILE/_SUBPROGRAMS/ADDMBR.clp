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
             PGM        (&FILE &MEMBER)
             DCL        &FILE   *CHAR 8
             DCL        &MEMBER *CHAR 8
             DCL        &JOB    *CHAR 10
             DCL        &USR    *CHAR 10
             DCL        &NBR    *CHAR 6
             DCL        &TEXT   *CHAR 28
             DCL        &CTR    *DEC (2 0) VALUE(0)

             RTVJOBA    JOB(&JOB) USER(&USR) NBR(&NBR)
             CHGVAR     %SST(&TEXT 1 10) &JOB
             CHGVAR     %SST(&TEXT 12 10) &USR
             CHGVAR     %SST(&TEXT 23 6) &NBR

/*  TRY AND ADD THE MEMBER, IF IT ALREADY EXISTS, THEN BYPASS    */
/*  STEP.  IF IT CANNOT ADD BECAUSE THE FILE IS IN USE OR BUSY   */
/*  THEN TRY AGAIN, BUT ONLY TRY 8  TIMES, NOTE THAT THE TIME-   */
/*  OUT PERIOD IS 30 SECONDS                                     */

                        /* CPF7306  NOT ADDED     */
                        /* CPF9815  NOT FOUND     */
                        /* CPF9899  ERROR ON CMD  */

 AGN:        ADDPFM     FILE(&FILE) MBR(&MEMBER) TEXT(&TEXT)
             MONMSG     CPF7306 EXEC(DO)
                CHKOBJ     OBJ(&FILE) OBJTYPE(*FILE) MBR(&MEMBER)
                MONMSG     (CPF9815 CPF9899) EXEC(GOTO TRYAGN)
                ENDDO
             GOTO       END

TRYAGN:      CHGVAR     &CTR (&CTR + 1)
             IF        (&CTR *LT 7) THEN(GOTO AGN)

/*  MAKE ONE LAST TRY, BUT DO NOT MONITOR ANY MESSAGES, IF IT    */
/*  IS UNSUCCESSFUL, MAKE THE OPERATOR RESPOND                   */

             ADDPFM     &FILE MBR(&MEMBER) TEXT(&TEXT)

END:         ENDPGM
