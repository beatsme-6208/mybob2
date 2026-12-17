 START:      PGM        PARM(&YYMMC)

             DCL        VAR(&YYMM)   TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YYMMC)  TYPE(*CHAR) LEN(6)
             DCL        VAR(&SYSYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CINVDT_DMY) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CINVDT_YMD) TYPE(*DEC) LEN(8 0)

             DCL        VAR(&INFO) TYPE(*CHAR) LEN(200)
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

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

             CHGVAR     VAR(&YYMM) VALUE(&YYMMC)

             /*******************************/
             /** to override database file **/
             /*******************************/
             OVRDBF     FILE(SENENR) SHARE(*YES)

             /***********************************/
             /** to set the selection criteria **/
             /***********************************/

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)

             CHGVAR     VAR(&INFO) VALUE('(SFEYMN *EQ (' || &YYMMC +
                          || ')) & (SFESTS *EQ "ACT") & (SFEAGC *EQ +
                          " " ) & (SFESCN *GE 0) & (SFECCN *GE 0)')

             OPNQRYF    FILE((SENENR *FIRST *ONLY)) QRYSLT(&INFO) +
                          KEYFLD((SFEBSE *ASCEND *N) (SFECSN +
                          *ASCEND *N) (SFELVL *ASCEND *N) (SFETYP +
                          *ASCEND *N) (SFELID *ASCEND *N)) +
                          OPNID(SENENR1)

             CALL       PGM(SST914)
             CLOF       OPNID(SENENR1)

             /************************************************/
             /** to print Enrolment Active Counts           **/
             /************************************************/
             OPNQRYF    FILE((SENENR *FIRST *ONLY)) QRYSLT(&INFO) +
                          KEYFLD((SFEBSE *ASCEND *N) (SFECSN +
                          *ASCEND *N) (SFELVL *ASCEND *N) (SFETYP +
                          *ASCEND *N) (SFELID *ASCEND *N)) +
                          OPNID(SENENR2)

 /** 3/2/12  OVRPRTF    FILE(SST913RP) PAGESIZE(*N 210) CPI(13.3) */
             OVRPRTF    FILE(SST913RP) PAGESIZE(*N 240) CPI(15)
             OVRPRTF    FILE(SST913R2) PAGESIZE(*N 240) CPI(15)
             CALL       PGM(SST913) PARM(&YYMM)

             CLOF       OPNID(SENENR2)

 END:        DLTOVR     FILE(WRKDLC)
END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)


             ENDPGM
