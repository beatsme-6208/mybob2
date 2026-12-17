 START:      PGM        PARM(&FRYMC &TOYMC &INACT &TCHNC &REP1 &REP2  +
                        &MBR1)

             DCL        VAR(&FRYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TOYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TOYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&FRDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TCHN)  TYPE(*DEC) LEN(5 0)
             DCL        VAR(&TCHNC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(100)
             DCL        VAR(&INACT) TYPE(*CHAR) LEN(1)

             DCL        VAR(&REP1)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP2)  TYPE(*CHAR) LEN(1)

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

             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSSN' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKSSNL2' 'WRKSSN' &MBR1)
             OVRDBF     FILE(WRKDBT) MBR(&MBR1)
             OVRDBF     FILE(WRKSSN) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKSSNL2) MBR(&MBR1)
             OVRDBF     FILE(WRKDLC)   MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDPT)   MBR(&MBR1)
/*                                                                   */

             CHGVAR     VAR(&FRYM) VALUE(&FRYMC)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&TOYM) VALUE(&TOYMC)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&TCHN) VALUE(&TCHNC)
             MONMSG     MSGID(CPF0818)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&FRDATE) VALUE((&FRYM * 100) + 01)
             CHGVAR     VAR(&TODATE) VALUE((&TOYM * 100) + 31)
             CHGVAR     VAR(&FRDATC) VALUE(&FRDATE)
             CHGVAR     VAR(&TODATC) VALUE(&TODATE)

    /**/
             CHGVAR     VAR(&SELCON) VALUE('(SCLASD *LE (' || +
                          &TODATC || ')) *AND (SCLAED *GE (' || +
                          &FRDATC || '))')
 /*                                                                 */
             OVRDBF     FILE(SGMCLS) SHARE(*YES)
             OPNQRYF    FILE((SGMCLS)) QRYSLT(&SELCON) +
                          MAPFLD((SCLASD 'SGMCLS/SCLASD'))

 /* Extract Class master recs into WRKDBT (Read WRKDLC,WRKDPT)       */
             CLRPFM     FILE(WRKDBT) MBR(&MBR1)
             CALL       PGM(SST791) PARM(&TCHN)
             DLTOVR     FILE(SGMCLS)
             CLOF       OPNID(SGMCLS)

             CLRPFM     FILE(WRKSSN) MBR(&MBR1)
             CALL       PGM(SST788) PARM(&FRYM &TOYM &TCHN &INACT)
 /*                                                                 */
             IF         COND(&REP1 = 'X') THEN(DO)

             OPNQRYF    FILE((WRKSSN)) KEYFLD((SSNSCT) (SSNTCH) +
                          (SSNCMM) (SSNCSM) (SSNUSM) (SSNSTR) +
                          (SSNCLN)) OPNID(WRKSSN1)
             OVRPRTF    FILE(SST789RP) PAGESIZE(*N 180) CPI(12)
             OVRPRTF    FILE(SST789R2) PAGESIZE(*N 180) CPI(12)
             CALL       PGM(SST789) PARM(&FRYM &TOYM)
             CLOF       OPNID(WRKSSN1)
             ENDDO
 /*                                                             */
 /* Print Dropout Summary Report By Teacher#, Course Code       */
             IF         COND(&REP2 = 'X') THEN(DO)
             OPNQRYF    FILE((WRKSSN)) KEYFLD((SSNSCT) (SSNTCH) +
                          (SSNBNM)(SSNCSM)(SSNCSM)  +
                          ) OPNID(WRKSSN2)
             OVRPRTF    FILE(SST790RP) PAGESIZE(*N 180) CPI(12)
             CALL       PGM(SST790) PARM(&FRYM &TOYM)
             CLOF       OPNID(WRKSSN2)
             ENDDO

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKSSNL2' &MBR1)
             CALL       ZAPMBR ('WRKSSN' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)

             ENDPGM
