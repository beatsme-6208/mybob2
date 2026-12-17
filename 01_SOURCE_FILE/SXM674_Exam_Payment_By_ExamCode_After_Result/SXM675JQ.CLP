/*===================================================================*/
             PGM        PARM(&YYMMC &OPT)

             DCL        VAR(&MBR1)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&OPT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FID) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(100)

             CHGVAR     VAR(&YYMM) VALUE(&YYMMC)
             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKPAY' &MBR1)
             OVRDBF     FILE(WRKPAY) MBR(&MBR1) SHARE(*YES)

             IF         COND(&OPT *EQ '1') THEN(DO)
             CHGVAR     VAR(&FID) VALUE(0)
    /**/
             CHGVAR     VAR(&SELCON) VALUE('(SXPFID *EQ 0) *AND +
                          (SXPESC *GT 0) *AND +
                          (SXPPER *EQ (' || &YYMMC || ')) *AND +
                          (SXPSTS *NE  "V")')
             ENDDO
             IF         COND(&OPT *EQ '2') THEN(DO)
             CHGVAR     VAR(&FID) VALUE(100)
    /**/
             CHGVAR     VAR(&SELCON) VALUE('(SXPFID *GE 100) *AND +
                          (SXPESC *GT 0) *AND +
                          (SXPPER *EQ (' || &YYMMC || ')) *AND +
                          (SXPSTS *NE  "V")')
             ENDDO
             IF         COND(&OPT *EQ '3') THEN(DO)
             CHGVAR     VAR(&FID) VALUE(999)
    /**/
             CHGVAR     VAR(&SELCON) VALUE(' (SXPESC *GT 0) *AND +
                          (SXPPER *EQ (' || &YYMMC || ')) *AND +
                          (SXPSTS *NE  "V")')
             ENDDO

             OVRDBF     FILE(SXMEPR) SHARE(*YES)
             OPNQRYF    FILE((SXMEPR)) QRYSLT(&SELCON) +
                          MAPFLD((SXPPER 'SXMEPR/SXPPER') (SXPEXC +
                          'SXMEPR/SXPEXC')(SXPSTR 'SXMEPR/SXPSTR'))

             CALL       PGM(SXM675) PARM(&YYMM &FID)
             DLTOVR     FILE(SXMEPR)

             OPNQRYF    FILE((WRKPAY)) KEYFLD((KPAIYM) (KTRNUM) +
                          (KPAQTY)(KPAINM)) OPNID(WRKPAY1)

             CALL       PGM(SXM676) PARM(&YYMM)
             CLOF       OPNID(WRKPAY1)

             OPNQRYF    FILE((WRKPAY)) KEYFLD((KPAIYM) (KPARAT) +
                          (KPAQTY) (KTRNUM) (KPAINM)) OPNID(WRKPAY2)

             CALL       PGM(SXM677) PARM(&YYMM)
             CLOF       OPNID(WRKPAY2)

             CALL       PGM(ZAPMBR) PARM('WRKPAY  ' &MBR1)

 END:        DLTOVR     FILE(*ALL)
             ENDPGM
