 /*==================================================================*/
 /*  ARR885CL  CUSTOMER CREDIT BALANCE REPORT                        */
 /*==================================================================*/
             PGM
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&INTYPE) TYPE(*CHAR) LEN(1)

 /*==================================================================*/
 /*  PROMPT THE USER FOR REPORT SELECTIONS                           */
 /*==================================================================*/

             CALL       PGM(ARR885) PARM(&CANCOD &INTYPE)

             IF         COND(&CANCOD *EQ 'CANCEL  ') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO

 /*==================================================================*/
 /*  SUBMIT THE BATCH JOB TO PRINT THE REPORT                        */
 /*==================================================================*/

             IF         COND(&CANCOD *EQ 'ACCEPT  ') THEN(DO)

             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('CRELIM_RPT')
             CALL       PGM(SBM001) PARM('ARR886JQ' &INTYPE)
             CALL       PGM(MSGJOBQ) PARM('CRELIM_RPT')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

             ENDDO

END:         ENDPGM
