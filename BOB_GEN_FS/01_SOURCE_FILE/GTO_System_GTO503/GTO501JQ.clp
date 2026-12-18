 /*--------------------------------------------------------------*/
             PGM        PARM(&STRDA1 &ENDDA1)

             DCL        &STRDA1 *CHAR 6
             DCL        &ENDDA1 *CHAR 6
             DCL        VAR(&STRDAT) TYPE(*DEC) LEN(6) VALUE(0)
             DCL        VAR(&ENDDAT) TYPE(*DEC) LEN(6) VALUE(0)

             CHGVAR &STRDAT &STRDA1

             CHGVAR &ENDDAT &ENDDA1

             CALL       PGM(GTO502) PARM(&STRDAT &ENDDAT)

             ENDPGM
