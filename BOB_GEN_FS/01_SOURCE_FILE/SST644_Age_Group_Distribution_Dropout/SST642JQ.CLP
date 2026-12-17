 START:      PGM        PARM(&YYMMC)

             DCL        VAR(&YYMM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TODAT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CINVDT_DMY) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CINVDT_YMD) TYPE(*DEC) LEN(8 0)

             DCL        VAR(&INFO) TYPE(*CHAR) LEN(250)

             /*******************************/
             /** to get next inventory day **/
             /*******************************/
             IF         COND((&YYMMC *EQ '  ')) +
                        THEN(DO)

             CALL       PGM(DAT508) PARM(&CINVDT_DMY)  /** ddmmyyyy **/
             CALL       PGM(DAT507) PARM(&CINVDT_DMY 'DMY' 'YMD' +
                          &CINVDT_YMD)
             CHGVAR     VAR(&YYMM) VALUE(&CINVDT_YMD / 100)
             CHGVAR     VAR(&YYMMC) VALUE(&YYMM)
             ENDDO


             /*******************************/
             /** to override database file **/
             /*******************************/
             OVRDBF     FILE(SENENR) SHARE(*YES)

             /***********************************/
             /** to set the selection criteria **/
             /***********************************/
             CHGVAR     VAR(&INFO) VALUE('(SFEYMN *EQ (' || &YYMMC +
                          || ')) & ((SFESTS *EQ "TRM") *OR (SFESTS +
                          *EQ "TFS") *OR (SFESTS *EQ "CMP") *OR +
                          (SFESTS *EQ "GRD") *OR (SFESTS *EQ "COV") +
                          *OR (SFESTS *EQ "TFT") *OR (SFESTS *EQ +
                          "ACT")) & (SFEAGC *NE " " )')

             OPNQRYF    FILE((SENENR)) QRYSLT(&INFO) KEYFLD((SFELID) +
                          (SFEBSE) (SFECSN) (SFELVL) (SFETYP) (SFESTS))

             /************************************************/
             /** to print Enrolment Active Counts           **/
             /************************************************/
             CHGVAR     VAR(&YYMM) VALUE(&YYMMC)
             CALL       PGM(SST642) PARM(&YYMM)

             CLOF       OPNID(SENENR)


             ENDPGM
