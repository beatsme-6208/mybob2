             PGM
             DCL        VAR(&CASHIR) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&FRMDAT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TODAT)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)

             CALL       PGM(ARR334) PARM(&CASHIR &FRMDAT &TODAT +
                          &CANCOD)

             IF         COND(&CANCOD *EQ 'CANCEL') THEN(GOTO +
                          CMDLBL(END))

             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('OVRSHT_RPT')
             CALL       PGM(SBM003) PARM('ARR334JQ' &CASHIR &FRMDAT +
                          &TODAT)
             CALL       PGM(MSGJOBQ) PARM('OVRSHT_RPT')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

END:         ENDPGM
