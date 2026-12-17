 START:      PGM        PARM(&YYMMC &MBR1)

             DCL        VAR(&YYMM)   TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YYMMC)  TYPE(*CHAR) LEN(6)
             DCL        VAR(&SYSYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CINVDT_DMY) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CINVDT_YMD) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             OVRDBF     FILE(WRKDLC) MBR(&MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)

             /*******************************/
             /** to get next inventory day **/
             /*******************************/

             CALL       PGM(DAT508) PARM(&CINVDT_DMY)  /** ddmmyyyy **/
             CALL       PGM(DAT507) PARM(&CINVDT_DMY 'DMY' 'YMD' +
                          &CINVDT_YMD)
             CHGVAR     VAR(&SYSYM)  VALUE(&CINVDT_YMD / 100)

             IF         COND((&YYMMC *EQ '  ')) +
                        THEN(DO)
             CHGVAR     VAR(&YYMM)  VALUE(&SYSYM)
             CHGVAR     VAR(&YYMMC) VALUE(&SYSYM)
             ENDDO
             IF         COND((&YYMMC *NE '  ')) +
                        THEN(DO)

             CHGVAR     VAR(&YYMM) VALUE(&YYMMC)
             ENDDO
             CALL       PGM(SST762) PARM(&YYMM)

/* Clear work file and return to START */
             CALL       ZAPMBR ('WRKDPT' &MBR1)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             ENDPGM
