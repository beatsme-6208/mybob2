             PGM        PARM(&MBR &TERMID)

             DCL        &MBR *CHAR 8
             DCL        &TERMID *CHAR 10
             DCL        &RTNCDE *CHAR 1

             OVRDBF     LIMITS MBR(&MBR)

             CALL       CHKOBJ (&TERMID '*OUTQ      ' &RTNCDE)
             IF         (&RTNCDE *EQ 'Y') THEN(DO)
             OVRPRTF    FILE(REPORT) RPLUNPRT(*NO) OUTQ(&TERMID)
             ENDDO

             CALL       TRF504

             CALL       ZAPMBR ('LIMITS' &MBR)

             ENDPGM
