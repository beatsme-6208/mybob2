 START:      PGM        PARM(&FRDTC &TODTC &SFRDTC &STODTC &REP1 +
                          &REP2 &NEW &NWI &RJN &COV &ADV &TFR &MBR1)

             DCL        VAR(&FRDT)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODT)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SFRDT)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STODT)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&SFRDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&STODTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(200)

             DCL        VAR(&REP1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP2) TYPE(*CHAR) LEN(1)
             DCL        VAR(&NEW) TYPE(*CHAR) LEN(1)
             DCL        VAR(&NWI) TYPE(*CHAR) LEN(1)
             DCL        VAR(&RJN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&COV) TYPE(*CHAR) LEN(1)
             DCL        VAR(&ADV) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TFR) TYPE(*CHAR) LEN(1)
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
             OVRDBF     FILE(WRKDPT)   MBR(&MBR1)
/*                                                                   */

             CHGVAR     VAR(&FRDT) VALUE(&FRDTC)
             CHGVAR     VAR(&TODT) VALUE(&TODTC)
             CHGVAR     VAR(&SFRDT) VALUE(&SFRDTC)
             CHGVAR     VAR(&STODT) VALUE(&STODTC)

    /**/
    /**      CHGVAR     VAR(&SELCON) VALUE('(SMTCDT *GE (' || &FRDTC+*/
    /**                   || ')) *AND (SMTCDT *LE (' || &TODTC || +  */
    /**                   ')) *AND (SSMCSD *GE (' || &SFRDTC || ')) +*/
    /**                   *AND (SSMCSD *LE (' || &STODTC || ')) +    */
    /**                   *AND (SSMCSD *NE SSMCED)')                 */
    /**                                                              */
    /**      OVRDBF     FILE(SSTMTM) SHARE(*YES)                     */
    /**      OPNQRYF    FILE((SSTMTM)) QRYSLT(&SELCON) +             */
    /**                   MAPFLD((SSMCSD 'SSTMTM/SSMCSD') (SMTCDT +  */
    /**                   'SSTMTM/SMTCDT'))                          */

    /* Extract Student recs into WRKSST (Read WRKDLC,WRKDPT)       */
             CLRPFM     FILE(WRKSST) MBR(&MBR1)
             CALL       PGM(SST568) PARM(&FRDT &TODT &SFRDT &STODT +
                        &NEW &NWI &RJN &COV &ADV &TFR)
    /**      DLTOVR     FILE(SSTMTM)                                 */
    /**      CLOF       OPNID(SSTMTM)                                */

             CLRPFM     FILE(WRKSSN) MBR(&MBR1)
             CALL       PGM(SST569) PARM(&NEW &NWI &RJN &COV &ADV &TFR)
 /*                                                                 */
             OPNQRYF    FILE((WRKSSN)) KEYFLD((SSNSTR) (SSNBNM) +
                          (SSNCMM) (SSNCSM) (SSNUSM) (SSNCLN) +
                          (SSNSNM)) OPNID(WRKSSN1)
 /*                                                                 */
             IF         COND(&REP1 = 'X') THEN(DO)
             OVRPRTF    FILE(SST570RP) PAGESIZE(*N 180) CPI(12) +
                          DUPLEX(*YES)
             ENDDO
 /*                                                                 */
             IF         COND(&REP2 = 'X') THEN(DO)
             OVRPRTF    FILE(SST570R2) DUPLEX(*YES)
             ENDDO

             CALL       PGM(SST570) PARM(&FRDT &TODT &SFRDT &STODT +
                        &NEW &NWI &RJN &COV &ADV &TFR &REP1 &REP2)
             CLOF       OPNID(WRKSSN1)

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)
             CALL       ZAPMBR ('WRKSST' &MBR1)
             CALL       ZAPMBR ('WRKSSN' &MBR1)

             ENDPGM
