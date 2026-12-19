             PGM
             DCL        &INNBR *DEC 8 0
             DCL        &INCST *DEC 9 0
             DCL        VAR(&ALLOW) TYPE(*CHAR)
             CHGVAR     &ALLOW 'N'
             CALL       SOE602 (&INNBR &INCST &ALLOW)
             ENDPGM
