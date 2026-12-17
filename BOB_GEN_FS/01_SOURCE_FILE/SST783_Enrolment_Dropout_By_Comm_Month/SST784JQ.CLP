 START:      PGM        PARM(&FRYMC &TOYMC &ASYMC &TCHNC &REP1 &REP2  +
                        &MBR1)

             DCL        VAR(&FRYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TOYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&ASYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TOYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&ASYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&FRDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ASDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&ASDATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TCHN)  TYPE(*DEC) LEN(5 0)
             DCL        VAR(&TCHNC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(100)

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
             CHGVAR     VAR(&ASYM) VALUE(&ASYMC)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&FRDATE) VALUE((&FRYM * 100) + 01)
             CHGVAR     VAR(&TODATE) VALUE((&TOYM * 100) + 31)
             CHGVAR     VAR(&ASDATE) VALUE((&ASYM * 100) + 31)
             CHGVAR     VAR(&FRDATC) VALUE(&FRDATE)
             CHGVAR     VAR(&TODATC) VALUE(&TODATE)
             CHGVAR     VAR(&ASDATC) VALUE(&ASDATE)

    /**/
             CHGVAR     VAR(&SELCON) VALUE('(SCLASD *GE (' || +
                          &FRDATC || ')) *AND (SCLASD *LE (' || +
                          &TODATC || '))')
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
             CALL       PGM(SST784) PARM(&FRYM &TOYM &ASYM &TCHN)
 /*                                                                 */
             IF         COND(&REP1 = 'X') THEN(DO)

             OPNQRYF    FILE((WRKSSN)) KEYFLD((SSNSCT) (SSNTCH) +
                          (SSNCMM) (SSNCSM) (SSNUSM) (SSNSTR) +
                          (SSNCLN)) OPNID(WRKSSN1)
             OVRPRTF    FILE(SST785RP) PAGESIZE(*N 180) CPI(12)
             OVRPRTF    FILE(SST785R2) PAGESIZE(*N 180) CPI(12)
             CALL       PGM(SST785) PARM(&FRYM &TOYM &ASYM)
             CLOF       OPNID(WRKSSN1)
             ENDDO
 /*                                                             */
 /* Print Dropout Summary Report By Teacher#, Course Code       */
             IF         COND(&REP2 = 'X') THEN(DO)
             OPNQRYF    FILE((WRKSSN)) KEYFLD((SSNSCT) (SSNTCH) +
                          (SSNBNM)(SSNCSM)(SSNCSM)  +
                          ) OPNID(WRKSSN2)
             OVRPRTF    FILE(SST786RP) PAGESIZE(*N 180) CPI(12)
             CALL       PGM(SST786) PARM(&FRYM &TOYM &ASYM)
             CLOF       OPNID(WRKSSN2)
             ENDDO

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKSSNL2' &MBR1)
             CALL       ZAPMBR ('WRKSSN' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)

             ENDPGM
