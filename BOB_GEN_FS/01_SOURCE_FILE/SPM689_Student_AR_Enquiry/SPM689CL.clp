 START:      PGM        PARM(&STNUM &STTYP)

             DCL        VAR(&MBR1)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&STNUM) TYPE(*DEC) LEN(8)
             DCL        VAR(&STTYP) TYPE(*CHAR) LEN(1)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSPM' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKSPML1' 'WRKSPM' &MBR1)

             OVRDBF     FILE(WRKDBT) MBR(&MBR1)
             OVRDBF     FILE(WRKSPM) MBR(&MBR1)
             OVRDBF     FILE(WRKSPML1) MBR(&MBR1)

             CALL       PGM(SPM689) PARM(&STNUM &STTYP)

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKSPML1' &MBR1)
             CALL       ZAPMBR ('WRKSPM' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)

             ENDPGM
