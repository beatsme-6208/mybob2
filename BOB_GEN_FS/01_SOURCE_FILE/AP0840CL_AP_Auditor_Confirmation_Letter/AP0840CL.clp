    /******************************************************************/
    /*  YAMAHA MUSIC (ASIA) PTE LTD, INFORMATION TECHNOLOGY DIVISION  */
    /*----------------------------------------------------------------*/
    /*  Program Name : AP0840CL                                       */
    /*  Description  : Audit Confirmation Letter Selection - CLP      */
    /*  Written On   : 12 June 1996                                   */
    /*  Written By   : Lee Lay Eng                                    */
    /******************************************************************/
             PGM

             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8) +
                          VALUE('        ')
             DCL        VAR(&SEL1) TYPE(*CHAR) LEN(1) VALUE(' ')
             DCL        VAR(&SEL2) TYPE(*CHAR) LEN(1) VALUE(' ')
             DCL        VAR(&SEL3) TYPE(*CHAR) LEN(1) VALUE(' ')
             DCL        VAR(&XMBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&FRVDR) TYPE(*CHAR) LEN(9)
             DCL        VAR(&TOVDR) TYPE(*CHAR) LEN(9)
             DCL        VAR(&TYPVDR) TYPE(*CHAR) LEN(3) VALUE('   ')
             DCL        VAR(&RPTTYP) TYPE(*CHAR) LEN(2) VALUE('  ')

             DCL        VAR(&PGMNAM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&QUE) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBD) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&WRKMBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&LMTMBR) TYPE(*CHAR) LEN(8)

 /*==================================================================*/
 /*  Make use of Limit file to store the Outdatnding Amount          */
 /*==================================================================*/
             CALL       PGM(MBRGET) PARM(&LMTMBR)
             CALL       PGM(ADDMBR) PARM('LIMITS' &LMTMBR)

             OVRDBF     FILE(LIMITS) MBR(&LMTMBR)

 /*==================================================================*/
 /*  Prompt The user for report selections                           */
 /*==================================================================*/
             CALL       PGM(MBRGET) PARM(&WRKMBR)
             CALL       PGM(ADDMBR) PARM('WRKCUS' &WRKMBR)
             OVRDBF     FILE(WRKCUS) MBR(&WRKMBR)

             CALL       PGM(AP0840) PARM(&CANCOD &SEL1 &SEL2 &SEL3 +
                            &XMBR &FRVDR &TOVDR &TYPVDR)

             IF         COND(&CANCOD *EQ 'CANCEL  ') THEN(DO)
             DLTOVR     FILE(LIMITS)
             DLTOVR     FILE(WRKCUS)
             CALL       PGM(ZAPMBR) PARM('WRKCUS' &WRKMBR)
             CALL       PGM(ZAPMBR) PARM('LIMITS' &LMTMBR)
             GOTO       END
             ENDDO

             CALL       PGM(GETQJ) PARM(&QUE &JOBD &JOBQ &PGMNAM)

 /*==================================================================*/
 /*  Submit The Batch Job to write the selected records to APCLET    */
 /*==================================================================*/
 /*  Select Confirmation Letter By Customer */
             IF         COND(&SEL1 *EQ 'X') THEN(CHGVAR +
                          VAR(&RPTTYP) VALUE('VT')) /* Vendor Type */

             IF         COND(&SEL2 *EQ 'X') THEN(CHGVAR +
                          VAR(&RPTTYP) VALUE('VR')) /* Vendor Range */

             IF         COND(&SEL3 *EQ 'X') THEN(CHGVAR +
                          VAR(&RPTTYP) VALUE('ME')) /* Manual Entry */

             SBMJOB     CMD(CALL PGM(AP0840JQ) PARM(&XMBR &WRKMBR +
                         &LMTMBR &RPTTYP &FRVDR &TOVDR &TYPVDR)) +
                          JOB(AP_CNM_LTR) JOBD(&JOBD) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('AP_CNM_LTR')

             DLTOVR     FILE(LIMITS)
             DLTOVR     FILE(WRKCUS)

END:         ENDPGM
