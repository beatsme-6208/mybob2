             PGM
             DCL        &CSNUMB *DEC 8 0
             DCL        &ALLOW *CHAR 1
             CHGVAR     &CSNUMB 000000000
             CHGVAR     &ALLOW 'Y'
             CALL       ARR001 (&CSNUMB &ALLOW)
             ENDPGM
