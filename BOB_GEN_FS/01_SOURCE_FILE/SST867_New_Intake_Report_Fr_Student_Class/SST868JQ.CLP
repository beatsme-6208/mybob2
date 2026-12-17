 START:      PGM        PARM(&FRYMC &TOYMC +
                        &MBR1)

             DCL        VAR(&FRYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TOYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TOYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&FRDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ASDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&ASDATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(150)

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

             CHGVAR     VAR(&FRYM) VALUE(&FRYMC)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&TOYM) VALUE(&TOYMC)
             MONMSG     MSGID(CPF0818)
             MONMSG     MSGID(CPF0818)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&FRDATE) VALUE((&FRYM * 100) + 01)
             CHGVAR     VAR(&TODATE) VALUE((&TOYM * 100) + 31)
             CHGVAR     VAR(&FRDATC) VALUE(&FRDATE)
             CHGVAR     VAR(&TODATC) VALUE(&TODATE)
             CHGVAR     VAR(&ASDATC) VALUE(&ASDATE)

    /**/
             CHGVAR     VAR(&SELCON) VALUE('(SSMCSD *GE (' || +
                          &FRDATC || ')) *AND (SSMCSD *LE (' || +
                          &TODATC || ')) *AND (SSMCSD *NE SSMCED)')
 /*                                                                 */
             OVRDBF     FILE(SSTMTM) SHARE(*YES)
             OPNQRYF    FILE((SSTMTM)) QRYSLT(&SELCON) +
                          MAPFLD((SSMCSD 'SSTMTM/SSMCSD'))

 /* Extract Student recs into WRKSST (Read WRKDLC,WRKDPT)       */
             CLRPFM     FILE(WRKSST) MBR(&MBR1)
             CALL       PGM(SST872)
             DLTOVR     FILE(SSTMTM)
             CLOF       OPNID(SSTMTM)

             CLRPFM     FILE(WRKSSN) MBR(&MBR1)
             CALL       PGM(SST868)
 /*                                                                 */
             CALL       PGM(ADDMBR) PARM('WRKSCN' &MBR1)
             OVRDBF     FILE(WRKSCN) MBR(&MBR1) SHARE(*YES)
             CALL       PGM(SST869)

             OPNQRYF     FILE((WRKSCN)) KEYFLD((SCNSTR) (SCNBNM) +
                          (SCNCSM) (SCNCMM))  OPNID(WRKSCN1)
             CALL       PGM(SST871) PARM(&FRYM &TOYM)
             CLOF       OPNID(WRKSCN1)

             OPNQRYF    FILE((WRKSSN)) KEYFLD((SSNSTR) (SSNBNM) +
                          (SSNCMM) (SSNCSM) (SSNUSM) (SSNCLN) +
                          (SSNSNM)) OPNID(WRKSSN1)
             CALL       PGM(SST870) PARM(&FRYM &TOYM)
             CLOF       OPNID(WRKSSN1)

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)
             CALL       ZAPMBR ('WRKSST' &MBR1)
             CALL       ZAPMBR ('WRKSSN' &MBR1)
             CALL       ZAPMBR ('WRKSCN' &MBR1)

             ENDPGM
