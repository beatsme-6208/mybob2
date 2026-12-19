             PGM        PARM(&CNT1 &DAT1 &CNT2 &DAT2 &PAGEBK &INVTYP)

             DCL        VAR(&CNT1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CNT2) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DAT1) TYPE(*CHAR) LEN(6)
             DCL        VAR(&DAT2) TYPE(*CHAR) LEN(6)
             DCL        VAR(&INFO) TYPE(*CHAR) LEN(700)
             DCL        VAR(&QUOTE) TYPE(*CHAR) LEN(1) VALUE('''')
             DCL        VAR(&DAT1#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&DAT2#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&PAGEBK) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INVTYP) TYPE(*CHAR) LEN(1)

             DCL        VAR(&XDATE1) TYPE(*CHAR) LEN(7)
             DCL        VAR(&XDATE2) TYPE(*CHAR) LEN(7)

             CHGVAR     VAR(&XDATE1) VALUE(&CNT1 || &DAT1)
             CHGVAR     VAR(&XDATE2) VALUE(&CNT2 || &DAT2)

             IF         COND(&INVTYP *EQ 'B') THEN(DO)
             CHGVAR     VAR(&INFO) VALUE('(((CTEDCN * 1000000) + +
                          CTEDAT) *EQ %RANGE(' || &XDATE1 || ' ' || +
                          &XDATE2 || '))' || ' *AND (CTTYPE *EQ ' +
                          || &QUOTE || F || &QUOTE || ' *OR CTTYPE +
                          *EQ ' || &QUOTE || L || &QUOTE || ')' || +
                          ' *AND CTSTAT *NE ' || &QUOTE || V || +
                          &QUOTE || ' *AND CTAM99 *NE 0')
             ENDDO
             ELSE       CMD(DO)
             CHGVAR     VAR(&INFO) VALUE('(((CTEDCN * 1000000) + +
                          CTEDAT) *EQ %RANGE(' || &XDATE1 || ' ' || +
                          &XDATE2 || '))' || ' *AND (CTTYPE *EQ ' +
                          || &QUOTE || &INVTYP || &QUOTE || ')' || +
                          ' *AND CTSTAT *NE ' || &QUOTE || V || +
                          &QUOTE || ' *AND CTAM99 *NE 0')
             ENDDO

             CHGVAR     VAR(&DAT1#) VALUE(&DAT1)
             CHGVAR     VAR(&DAT2#) VALUE(&DAT2)

             OVRDBF     FILE(ARCNTR) SHARE(*YES)

             OPNQRYF    FILE(ARCNTR) QRYSLT(&INFO) KEYFLD((CTSTR#) +
                        (CTNUMB))

             CALL       PGM(SOE555) PARM(&DAT1# &DAT2# &PAGEBK)

             CLOF       OPNID(ARCNTR)
             DLTOVR     FILE(*ALL)

 END:        ENDPGM
