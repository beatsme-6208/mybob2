     /************************************************************* +
        PROGRAM NAME: SST627JQ                                      +
        WRITTEN ON  : 17 May 2002                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : JQ for SST627                                 +
     /**************************************************************/
     /*  Date   Name   Description                                  +
     /* 010606  TAYLH  Add MTRNUM, MCRSEU for SST627JQ              +
     /* 110608  TEECH  Recompile, added new filed in WRKDBT         +
     /**************************************************************/
 START:      PGM        PARM(&FRYMC &ASYMC &MSTR &MCRSEU &REP1 &REP2 +
                          &REP3 &REP4 &REP5 &MBR1)

             DCL        VAR(&MCRSEU) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MSTR) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FRYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&ASYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&ASYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&FRDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ASDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&ASDATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(100)

             DCL        VAR(&REP1)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP2)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP3)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP4)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP5)  TYPE(*CHAR) LEN(1)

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
             CALL       PGM(ADDMBR) PARM('WRKSCN' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKSCNL1' 'WRKSCN' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKSCNL2' 'WRKSCN' &MBR1)
             OVRDBF     FILE(WRKDBT) MBR(&MBR1)
             OVRDBF     FILE(WRKSCN) MBR(&MBR1)
             OVRDBF     FILE(WRKSCNL1) MBR(&MBR1)
             OVRDBF     FILE(WRKSCNL2) MBR(&MBR1)
             OVRDBF     FILE(WRKDLC)   MBR(&MBR1)
             OVRDBF     FILE(WRKDPT)   MBR(&MBR1)
/*                                                                   */

             CHGVAR     VAR(&FRYM) VALUE(&FRYMC)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&ASYM) VALUE(&ASYMC)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&FRDATE) VALUE((&FRYM * 100) + 01)
             CHGVAR     VAR(&ASDATE) VALUE((&ASYM * 100) + 31)
             CHGVAR     VAR(&FRDATC) VALUE(&FRDATE)
             CHGVAR     VAR(&ASDATC) VALUE(&ASDATE)

    /**/
             CHGVAR     VAR(&SELCON) VALUE('(SCLASD *GE (' || +
                          &FRDATC || ')) *AND (SCLASD *LE (' || +
                          &ASDATC || '))')
 /*                                                                 */
             OVRDBF     FILE(SGMCLS) SHARE(*YES)
             OPNQRYF    FILE((SGMCLS)) QRYSLT(&SELCON) +
                          MAPFLD((SCLASD 'SGMCLS/SCLASD'))

 /*                                                                 */
 /* Extract Class master recs into WRKDBT (Read WRKDLC,WRKDPT)       */
             CLRPFM     FILE(WRKDBT) MBR(&MBR1)
             CALL       PGM(SST627) PARM(&MSTR &MCRSEU)

 /*                                                                 */
 /* Print Retention Report by Course unit, Comm. mth, School        */
             IF         COND((&REP1 = 'X') *OR (&REP2 = 'X')) THEN(DO)
             CLRPFM     FILE(WRKSCN) MBR(&MBR1)
             CALL       PGM(SST635) PARM(&FRYM &ASYM)
             ENDDO
 /*                                                                 */
             IF         COND(&REP1 = 'X') THEN(DO)
             CALL       PGM(SST634) PARM(&FRYM &ASYM)
             ENDDO
 /*                                                                 */
 /* Print Retention Report by Course unit, Comm. mth, School(Termly)*/
             IF         COND(&REP2 = 'X') THEN(DO)
             CALL       PGM(SST748) PARM(&FRYM &ASYM)
             ENDDO
 /*                                                                 */
 /* Print Retention Report by Teacher#, Course Unit,School          */
             IF         COND(&REP3 = 'X') THEN(DO)
             CLRPFM     FILE(WRKSCN) MBR(&MBR1)
             CALL       PGM(SST637) PARM(&FRYM &ASYM)
             CALL       PGM(SST636) PARM(&FRYM &ASYM)
             ENDDO

             IF         COND((&REP4 = 'X') *OR (&REP5 = 'X')) THEN(DO)
 /*                                                                 */
 /* Extract student class recs (Trm) into WRKSCN                     */
             CLRPFM     FILE(WRKSCN) MBR(&MBR1)
             CALL       PGM(SST629) PARM(&ASYM)

 /*                                                                 */
 /* Print dropout report by Course unit, Comm. mth, School          */
             IF         COND(&REP4 = 'X') THEN(     +
             CALL       PGM(SST630) PARM(&ASYM))
 /*                                                                 */
 /* Print dropout report by Teacher#, Course Unit,School,Comm.Mth,  */
 /*                         Class#                                  */
             IF         COND(&REP5 = 'X') THEN(     +
             CALL       PGM(SST631) PARM(&ASYM))
             ENDDO

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKSCNL1' &MBR1)
             CALL       ZAPMBR ('WRKSCNL2' &MBR1)
             CALL       ZAPMBR ('WRKSCN' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)

             ENDPGM
