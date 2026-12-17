/*===================================================================*/
             PGM        PARM(&YYMMC &OPT)

             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&OPT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FID) TYPE(*DEC) LEN(3 0)

             CHGVAR     VAR(&YYMM) VALUE(&YYMMC)

             IF         COND(&OPT *EQ '1') THEN(DO)
             CHGVAR     VAR(&FID) VALUE(0)
             ENDDO
             IF         COND(&OPT *EQ '2') THEN(DO)
             CHGVAR     VAR(&FID) VALUE(100)
             ENDDO
             IF         COND(&OPT *EQ '3') THEN(DO)
             CHGVAR     VAR(&FID) VALUE(999)
             ENDDO

             CALL       PGM(SXM667) PARM(&YYMM &FID)
             CALL       PGM(SXM688CL) PARM(&YYMMC &OPT)

 END:        ENDPGM
