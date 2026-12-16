 START:      PGM        PARM(&FRYMC &TOYMC &REP1 &REP2 +
                        &MBR1)

             DCL        VAR(&FRYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TOYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TOYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&FRDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(150)

             DCL        VAR(&REP1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP2) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBR1)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&RUNQ)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS)  TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

/* FINALLY SUBMIT THE AUDIT FILE CREATION PROCESS */
    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CALL       PGM(ADDMBR) PARM('WRKSSN' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSST' &MBR1)
             OVRDBF     FILE(WRKSSN) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKSST) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDLC)   MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDPT)   MBR(&MBR1) SHARE(*YES)
/*                                                                   */

             CHGVAR     VAR(&FRYM) VALUE(&FRYMC)
             CHGVAR     VAR(&TOYM) VALUE(&TOYMC)
             CHGVAR     VAR(&FRDATE) VALUE((&FRYM * 100) + 01)
             CHGVAR     VAR(&TODATE) VALUE((&TOYM * 100) + 31)
             CHGVAR     VAR(&FRDATC) VALUE(&FRDATE)
             CHGVAR     VAR(&TODATC) VALUE(&TODATE)

    /**/
    /**/
             CHGVAR     VAR(&SELCON) VALUE('(SCLASD *GE (' || +
                          &FRDATC || ')) *AND (SCLASD *LE (' || +
                          &TODATC || '))')
 /*                                                                 */
             OVRDBF     FILE(SGMCLS) SHARE(*YES)
             OPNQRYF    FILE((SGMCLS)) QRYSLT(&SELCON) +
                          MAPFLD((SCLASD 'SGMCLS/SCLASD'))
 /*                                                                 */

 /* Extract Student recs into WRKSST (Read WRKDLC,WRKDPT)       */
             CLRPFM     FILE(WRKSST) MBR(&MBR1)
             CALL       PGM(SST966)
             DLTOVR     FILE(SGMCLS)
             CLOF       OPNID(SGMCLS)

             CLRPFM     FILE(WRKSSN) MBR(&MBR1)
             CALL       PGM(SST968)
 /*                                                                 */
             OPNQRYF    FILE((WRKSSN)) KEYFLD((SSNSTR) (SSNBNM) +
                          (SSNCMM) (SSNCSM) (SSNUSM) (SSNCLN) +
                          (SSNSNM)) OPNID(WRKSSN1)

 /*                                                                 */
             IF         COND(&REP1 = 'X') THEN(DO)
             OVRPRTF    FILE(SST967RP) PAGESIZE(*N 180) CPI(12) +
                          DUPLEX(*YES)
             ENDDO
 /*                                                                 */
             IF         COND(&REP2 = 'X') THEN(DO)
             OVRPRTF    FILE(SST967R2) PAGESIZE(*N 132) CPI(10) +
                          DUPLEX(*YES)
             ENDDO

             CALL       PGM(SST967) PARM(&FRYM &TOYM &REP1 &REP2)
             CLOF       OPNID(WRKSSN1)

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)
             CALL       ZAPMBR ('WRKSST' &MBR1)
             CALL       ZAPMBR ('WRKSSN' &MBR1)

             ENDPGM
