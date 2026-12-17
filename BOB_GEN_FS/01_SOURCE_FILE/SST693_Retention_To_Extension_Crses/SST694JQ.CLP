     /**************************************************************+
        Date     Name     Description                               +
        130906   TAYLH    Add paramters when call program           +
     /**************************************************************/
 START:      PGM        PARM(&MTRNUM &MCRSEU &FRYMC &ENYMC &TCHNC +
                          &REP1 &REP2 &REP3 &REP4 &MBR1)

             DCL        VAR(&MTRNUM) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MCRSEU) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FRYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&ENYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&ENYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&FRDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ENDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&ENDATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TCHN)  TYPE(*DEC) LEN(5 0)
             DCL        VAR(&TCHNC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(100)

             DCL        VAR(&REP1)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP2)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP3)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP4)  TYPE(*CHAR) LEN(1)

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

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDBA' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSSN' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKPST' &MBR1)
             OVRDBF     FILE(WRKDBT) MBR(&MBR1)
             OVRDBF     FILE(WRKDBA) MBR(&MBR1)
             OVRDBF     FILE(WRKDLC)   MBR(&MBR1)
             OVRDBF     FILE(WRKDPT)   MBR(&MBR1)
             OVRDBF     FILE(WRKPST) MBR(&MBR1)
             OVRDBF     FILE(WRKSSN) MBR(&MBR1) SHARE(*YES)
/*                                                                   */

             CHGVAR     VAR(&FRYM) VALUE(&FRYMC)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&ENYM) VALUE(&ENYMC)
             CHGVAR     VAR(&TCHN) VALUE(&TCHNC)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&FRDATE) VALUE((&FRYM * 100) + 01)
             CHGVAR     VAR(&ENDATE) VALUE((&FRYM * 100) + 31)
             CHGVAR     VAR(&FRDATC) VALUE(&FRDATE)
             CHGVAR     VAR(&ENDATC) VALUE(&ENDATE)

    /**/
             CHGVAR     VAR(&SELCON) VALUE('(SCLASD *GE (' || +
                          &FRDATC || ')) *AND (SCLASD *LE (' || +
                          &ENDATC || '))')
 /*                                                                 */
             OVRDBF     FILE(SGMCLS) SHARE(*YES)
             OPNQRYF    FILE((SGMCLS)) QRYSLT(&SELCON) +
                          MAPFLD((SCLASD 'SGMCLS/SCLASD'))

 /*                                                                 */
 /* Extract Class master recs into WRKDBT (Read WRKDLC,WRKDPT)       */
             CLRPFM     FILE(WRKDBT) MBR(&MBR1)
             CLRPFM     FILE(WRKDBA) MBR(&MBR1)
             CLRPFM     FILE(WRKSSN) MBR(&MBR1)
             CALL       PGM(SST627) PARM(&MTRNUM &MCRSEU)
             DLTOVR     FILE(SGMCLS)
             CLOF       OPNID(SGMCLS)
             CALL       PGM(SST694) PARM(&ENYM &TCHN)

     /*                                                            */
     /*  Report 1 : Detail Rpt-Sort by School/Course Unit/Comm.Mth */

             IF         COND(&REP1 = 'X') THEN(DO)

             OPNQRYF    FILE((WRKSSN)) KEYFLD((SSNSTR) (SSNUSM) +
                          (SSNCMM) (SSNTCH)  (SSNCLN)) +
                          OPNID(WRKSSN1)

             CALL       PGM(SST695) PARM(&ENYM)
             CLOF       OPNID(WRKSSN1)
             ENDDO
     /*                                                            */
     /*  Report 2 : Summary - Sort by Sch/CrseUnit/CommMth/Tch/Class*/
     /*                                                            */
     /*  Report 3 : Summary - Sort by CrseUnit/CommMth/Tch/Sch/Class*/
     /*                                                            */
     /*  Report 4 : Summary - Sort by CrseUnit/CommMth/CrseUnit To  */

             IF         COND((&REP2 = 'X') *OR (&REP3 = 'X') *OR +
                          (&REP4 = 'X')) THEN(DO)
             CLRPFM     FILE(WRKDBT) MBR(&MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKDBTL3' 'WRKDBT' &MBR1)
             OVRDBF     FILE(WRKDBTL3) MBR(&MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKPSTL1' 'WRKPST' &MBR1)
             OVRDBF     FILE(WRKPSTL1) MBR(&MBR1)
             OPNQRYF    FILE((WRKSSN)) KEYFLD((SSNSTR) (SSNUSM) +
                          (SSNCMM) (SSNTCH) (SSNCLN) (SSNUNM)) +
                          OPNID(WRKSSN2)
             CALL       PGM(SST697)
             CLOF       OPNID(WRKSSN2)

             OVRDBF     FILE(WRKDBT) MBR(&MBR1) SHARE(*YES)

             IF         COND(&REP2 = 'X') THEN(DO)
             OPNQRYF    FILE((WRKDBT)) KEYFLD((WTRNUM) (WITEMN) +
                          (WFYYMM) (WCJTCH) (WCLNUM) (WSNUMB)) +
                          OPNID(WRKDBT2)
             CALL       PGM(SST696) PARM(&ENYM)
             CLOF       OPNID(WRKDBT2)
             ENDDO

             IF         COND(&REP3 = 'X') THEN(DO)
             OPNQRYF    FILE((WRKDBT)) KEYFLD((WITEMN) (WFYYMM) +
                          (WCJTCH) (WTRNUM) (WCLNUM) (WSNUMB)) +
                          OPNID(WRKDBT3)
             CALL       PGM(SST698) PARM(&ENYM)
             CLOF       OPNID(WRKDBT3)
             ENDDO

             IF         COND(&REP4 = 'X') THEN(DO)
             OPNQRYF    FILE((WRKDBT)) KEYFLD((WITEMN) (WFYYMM) +
                        (WTRNUM)(WSNUMB)) +
                          OPNID(WRKDBT4)
             CALL       PGM(SST699) PARM(&ENYM)
             CLOF       OPNID(WRKDBT4)
             ENDDO
             ENDDO

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKSSN' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDBTL3' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKPSTL1' &MBR1)
             CALL       ZAPMBR ('WRKPST' &MBR1)
             CALL       ZAPMBR ('WRKDBA' &MBR1)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)

             ENDPGM
