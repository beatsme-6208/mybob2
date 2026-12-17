 /* TO BE DELETED AWAY */
             PGM        PARM(&BATCHC)

             DCL        VAR(&INNBR)  TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&BATCHC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&PRT01)  TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRT02)  TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNAM) TYPE(*CHAR) LEN(8) VALUE('SPM589')

             CALL       PGM(SPM739) PARM(&PRT01 &PRT02 &PRGNAM)

             IF         COND(&PRT02 *NE ' ') THEN(DO)
             OVRPRTF    FILE(SXM556RP) DEV(&PRT02) OUTQ(&PRT02)
             ENDDO

             CALL       PGM(SXM556) PARM(&BATCHC)

             ENDPGM
