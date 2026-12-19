             PGM        PARM(&CNT1 &DAT1 &CNT2 &DAT2 &STRC)

             DCL        VAR(&STR#) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&STRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&CNT1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CNT2) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DAT1) TYPE(*CHAR) LEN(6)
             DCL        VAR(&DAT2) TYPE(*CHAR) LEN(6)
             DCL        VAR(&INFO) TYPE(*CHAR) LEN(1000)
             DCL        VAR(&QUOTE) TYPE(*CHAR) LEN(1) VALUE('''')
             DCL        VAR(&DAT1#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&DAT2#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&PAGEBK) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INVTYP) TYPE(*CHAR) LEN(1)

             DCL        VAR(&XDATE1) TYPE(*CHAR) LEN(7)
             DCL        VAR(&XDATE2) TYPE(*CHAR) LEN(7)

             CHGVAR     VAR(&STR#) VALUE(&STRC)
             CHGVAR     VAR(&XDATE1) VALUE(&CNT1 || &DAT1)
             CHGVAR     VAR(&XDATE2) VALUE(&CNT2 || &DAT2)

/* All stores selected */
             IF         COND(&STR# *EQ 0) THEN(DO)
             CHGVAR     VAR(&INFO) VALUE(&INFO |< ' ((CTEDCN * +
                          1000000 + CTEDAT) *EQ %RANGE(' || &XDATE1 +
                          || ' ' || &XDATE2 || '))' || ' *AND +
                          (CTSTAT *EQ ' || &QUOTE || '4' || &QUOTE +
                          || ' *OR CTSTAT *EQ ' || &QUOTE || '6' || +
                          &QUOTE || ' *OR CTSTAT *EQ ' || &QUOTE +
                          || '5' || &QUOTE ||')')
             ENDDO

/* Store no. entered */
             IF         COND(&STR# *NE 0) THEN(DO)

             CHGVAR     VAR(&INFO) VALUE('CTSTR#= ' || &STRC || ' +
                             *AND  ((CTEDCN * +
                          1000000 + CTEDAT) *EQ %RANGE(' || &XDATE1 +
                          || ' ' || &XDATE2 || '))' || ' *AND +
                          (CTSTAT *EQ ' || &QUOTE || '4' || &QUOTE +
                          || ' *OR CTSTAT *EQ ' || &QUOTE || '6' || +
                          &QUOTE || ' *OR CTSTAT *EQ ' || &QUOTE +
                          || '5' || &QUOTE ||')')
             ENDDO

             CHGVAR     VAR(&DAT1#) VALUE(&DAT1)
             CHGVAR     VAR(&DAT2#) VALUE(&DAT2)


             OVRDBF     FILE(ARCNTR) SHARE(*YES)

             OPNQRYF    FILE(ARCNTR) QRYSLT(&INFO) KEYFLD((CTSTR#) +
                        (CTNUMB))

             CALL       PGM(SOE580) PARM(&DAT1# &DAT2# &STR#)

             CLOF       OPNID(ARCNTR)
             DLTOVR     FILE(*ALL)

 END:        ENDPGM
