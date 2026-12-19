             PGM        PARM(&CASHIR &FRMDAT &TODAT)
             DCL        VAR(&CASHIR) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&FRMDAT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TODAT) TYPE(*DEC) LEN(6 0)

             IF         COND(&CASHIR *EQ 0) THEN(GOTO CMDLBL(ALL))

             /* PRINT REPORT FOR A SINGLE CASHIER */
             CALL       PGM(ARR335) PARM(&CASHIR &FRMDAT &TODAT)
             GOTO       CMDLBL(END)

             /* PRINT REPORT FOR ALL CASHIERS */
 ALL:        CALL       PGM(ARR336) PARM(&CASHIR &FRMDAT &TODAT)

END:         ENDPGM
