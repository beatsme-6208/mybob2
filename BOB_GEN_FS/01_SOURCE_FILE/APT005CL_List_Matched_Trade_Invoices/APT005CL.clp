             /* CL TO SUBMIT LIST OF MATCHED IN APUMCH */
             PGM
             DCL        &SELNAM  *CHAR 60
             DCL        &CANCOD  *CHAR 8
             DCL        &MBR     *CHAR 8
             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             CHGVAR     &SELNAM '         SELECT COMPANY FOR MATCHED +
                           INVOICE LISTING         '
             CALL       GL0026 (&SELNAM &CANCOD)
             IF         COND(&CANCOD *EQ 'CANCEL') THEN(GOTO END)
             CALL       MBRGET &MBR
             CALL       ADDMBR ('LIMITS  ' &MBR)
             OVRDBF     LIMITS MBR(&MBR) SECURE(*YES)
             CALL       AP0096               /*  WRITE LIMITS REC  */

             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('LST_APMTCH')
/******      CALL       SBM001 ('APT005JQ' &MBR)********/
             CALL       PGM(SBM002) PARM('APT005JQ' &MBR &VENTYP)
             CALL       MSGJOBQ 'LST_APMTCH'
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
END:         ENDPGM
