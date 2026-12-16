     /************************************************************* +
        PROGRAM NAME: SST844JQ                                      +
        WRITTEN ON  : 02 Dec 2008                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : JQ for SST844                                 +
     /**************************************************************/
     /*  Date   Name   Description                                  +
     /**************************************************************/
 START:      PGM        PARM(&RPYMC &STTMC &ENTMC &MSTR &MCRSEU  +
                        &MDAY &MBR1)

             DCL        VAR(&MCRSEU) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MSTR) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MDAY) TYPE(*CHAR) LEN(1)
             DCL        VAR(&RPYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&STTM)  TYPE(*DEC) LEN(4 0)
             DCL        VAR(&ENTM)  TYPE(*DEC) LEN(4 0)
             DCL        VAR(&RPYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&STTMC) TYPE(*CHAR) LEN(4)
             DCL        VAR(&ENTMC) TYPE(*CHAR) LEN(4)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(100)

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
/*                                                                   */
             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR1)
             OVRDBF     FILE(WRKDBT) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDLC)   MBR(&MBR1)
             OVRDBF     FILE(WRKDPT)   MBR(&MBR1)
             OVRDBF     FILE(WRKMPY)   MBR(&MBR1)

             CHGVAR     VAR(&RPYM) VALUE(&RPYMC)
             CHGVAR     VAR(&STTM) VALUE(&STTMC)
             CHGVAR     VAR(&ENTM) VALUE(&ENTMC)
 /*                                                                 */
             CALL       PGM(SST844) PARM(&MSTR &MCRSEU &MDAY &RPYM +
                        &STTM &ENTM)

             OPNQRYF    FILE((WRKDBT)) KEYFLD((WTRNUM) (WSTELH) +
                          (WFYYMM) (WTYYMM)  (WCJTCH)) +
                          OPNID(WRKDBT1)
             CALL       PGM(SST845) PARM(&RPYM &STTM &ENTM)
             CLOF       OPNID(WRKDBT1)

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)
             CALL       ZAPMBR ('WRKMPY' &MBR1)

             ENDPGM
