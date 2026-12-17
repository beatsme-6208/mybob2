/*===================================================================*/
/*  Date     Name     Description                                    */
/* 110412    TAYLH    Chg report page width from 132 to 180          */
/* 020514    TAYLH    Remove Franchisee batch program                */
/*===================================================================*/
 START:      PGM        PARM(&YYMMC &MBR1)

             DCL        VAR(&YYMM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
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
    /*  TXN QUEUE IS QBATCH */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

/*                                                                   */
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKDBTL4' 'WRKDBT' &MBR1)
             OVRDBF     FILE(WRKDBT) MBR(&MBR1)
             OVRDBF     FILE(WRKDBTL4) MBR(&MBR1)

             CHGVAR     VAR(&YYMM) VALUE(&YYMMC)
             CLRPFM     FILE(WRKDBT) MBR(&MBR1)
             OVRPRTF    FILE(SST722RP) PAGESIZE(*N 180) CPI(12)

             OVRPRTF    FILE(SST722R2) PAGESIZE(*N 180) CPI(12)

             CALL       PGM(SST721) PARM(&YYMM)
  /***       CALL       PGM(SFC627) PARM(&YYMM)  remove 2/5/14 ***/
             CALL       PGM(SFC767) PARM(&YYMM)
             CALL       PGM(SST722) PARM(&YYMM)

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKDBTL4' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)

             ENDPGM
