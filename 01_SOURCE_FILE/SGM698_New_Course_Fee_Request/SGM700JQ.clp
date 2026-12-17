 START:

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
 /*                                                                 */
             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKDBTL5' 'WRKDBT' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKDBTL7' 'WRKDBT' &MBR1)
             OVRDBF     FILE(WRKDBT) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDBTL5) MBR(&MBR1)
             OVRDBF     FILE(WRKDBTL7) MBR(&MBR1) SHARE(*YES)
             CALL       PGM(SGM700)
             CALL       PGM(SGM702)
             CALL       PGM(SGM701)

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKDBTL5' &MBR1)
             CALL       ZAPMBR ('WRKDBTL7' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             ENDPGM