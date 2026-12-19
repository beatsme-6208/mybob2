     /****************************************************************/
     /* YAMAHA MUSIC (ASIA) PTE LTD, INFORMATION TECHNOLOGY DIVISION */
     /*--------------------------------------------------------------*/
     /*  Program Name : AP0834CL                                     */
     /*  Description  : Check Cheque Run whether in progress or not  */
     /*  Written On   : 10 Nov 95                                    */
     /*  Written By   : Lee Lay Eng                                  */
     /*--------------------------------------------------------------*/
              PGM        PARM(&VENTYP)

              DCL        VAR(&CHKMBR) TYPE(*CHAR) LEN(8)
              DCL        VAR(&ERRYN) TYPE(*CHAR) LEN(1) VALUE('Y')
              DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)

              CHGVAR     &CHKMBR 'CHEQUES'
              CALL       PGM(ADDMBR) PARM('WORKFILE' &CHKMBR)
              OVRDBF     FILE(WORKFILE) MBR(&CHKMBR)

              CALL       PGM(AP0834) PARM(&ERRYN)
              IF         COND(&ERRYN = 'Y') THEN(GOTO CMDLBL(END))
              CALL       PGM(AP0028) PARM(&VENTYP)

 END:         DLTOVR     FILE(WORKFILE)

              ENDPGM
