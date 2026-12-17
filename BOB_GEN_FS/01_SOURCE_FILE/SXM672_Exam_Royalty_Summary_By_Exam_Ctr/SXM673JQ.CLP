/*===================================================================*/
             PGM        PARM(&YYMMC &OPT)

             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&OPT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FIDC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(100)

             CHGVAR     VAR(&YYMM) VALUE(&YYMMC)

             IF         COND(&OPT *EQ '1') THEN(DO)
             CHGVAR     VAR(&FIDC) VALUE('000')

             CHGVAR     VAR(&SELCON) VALUE('(SXPPER *EQ (' || +
                          &YYMMC  || ')) *AND (SXPFID *EQ (' || +
                          &FIDC   || ')) *AND (SXPYSC *NE 0)')
             ENDDO

             IF         COND(&OPT *EQ '2') THEN(DO)
             CHGVAR     VAR(&FIDC) VALUE('100')

             CHGVAR     VAR(&SELCON) VALUE('(SXPPER *EQ (' || +
                          &YYMMC  || ')) *AND (SXPFID *GE (' || +
                          &FIDC   || ')) *AND (SXPYSC *NE 0)')
             ENDDO

             IF         COND(&OPT *EQ '3') THEN(DO)

             CHGVAR     VAR(&SELCON) VALUE('(SXPPER *EQ (' || +
                          &YYMMC  || ')) *AND (SXPYSC *NE 0)')
             ENDDO

    /**/
             OVRDBF     FILE(SXMEPR) SHARE(*YES)
             OPNQRYF    FILE((SXMEPR)) QRYSLT(&SELCON) +
                          KEYFLD((SXPFID) (SXPSTR) (SXPEXC) +
                          (SXPELV)) OPNID(SXMEPR1)

             CALL       PGM(SXM673) PARM(&YYMM)

 END:        ENDPGM
