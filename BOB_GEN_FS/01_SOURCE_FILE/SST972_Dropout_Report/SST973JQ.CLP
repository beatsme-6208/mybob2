     /************************************************************* +
        PROGRAM NAME: SST973JQ                                      +
        WRITTEN ON  : 12 Apr 2017                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : JQ for SST973                                 +
     /**************************************************************/
     /*  Date   Name   Description                                  +
     /**************************************************************/
 START:      PGM        PARM(&FRYMC &TOYMC &MSTR &MCRSEU &REP1 &REP2 +
                        &REP3 &REP4 &MBR1)

             DCL        VAR(&MCRSEU) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MSTR) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FRYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TOYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TOYMC) TYPE(*CHAR) LEN(6)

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

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSCN' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKSCNL1' 'WRKSCN' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKSCNL2' 'WRKSCN' &MBR1)
             OVRDBF     FILE(WRKDBT) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKSCN) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDPT)   MBR(&MBR1)
/*                                                                   */
             CHGVAR     VAR(&FRYM) VALUE(&FRYMC)
             MONMSG     MSGID(CPF0818)
             CHGVAR     VAR(&TOYM) VALUE(&TOYMC)
             MONMSG     MSGID(CPF0818)

 /*                                                                 */
 /***     IF         COND((&REP1 = 'X') *OR (&REP2 = 'X')) THEN(DO) **/
 /*                                                                 */
 /*                                                                 */
 /* Extract Class master recs into WRKDBT (Read WRKDLC,WRKDPT)       */
             CLRPFM     FILE(WRKDBT) MBR(&MBR1)
             CALL       PGM(SST973) PARM(&MSTR &MCRSEU)
 /*                                                                 */
 /* Extract student class recs (Trm) into WRKSCN                     */
             CLRPFM     FILE(WRKSCN) MBR(&MBR1)
             CALL       PGM(SST974) PARM(&FRYM &TOYM)
             OVRDBF     FILE(WRKSCN) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKSCNL1) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKSCNL2) MBR(&MBR1)
 /**         ENDDO                                                 **/

 /*                                                                 */
 /* Print dropout report by Course unit, Comm. mth, School          */
             IF         COND(&REP1 = 'X') THEN(DO)
             CALL       PGM(SST975) PARM(&FRYM &TOYM)
 /*                                                                 */
 /* Print dropout summary report by Course unit                     */
             OPNQRYF    FILE((WRKSCN)) KEYFLD((SCNBNM) (SCNCSM) +
                          (SCNUSM) (SCNRSN)) OPNID(WRKSCN1)
             CALL       PGM(SST976) PARM(&FRYM &TOYM)
             CLOF       OPNID(WRKSCN1)
             ENDDO

 /*                                                                 */
 /* Print dropout report by Teacher#, Course Unit,School,Comm.Mth,  */
 /*                         Class#                                  */
             IF         COND(&REP2 = 'X') THEN(DO)
             CALL       PGM(SST977) PARM(&FRYM &TOYM)
             ENDDO
 /*                                                                 */
 /* Print dropout report by Teacher# - Page break by Teacher#       */
 /*                                                                 */
             IF         COND(&REP3 = 'X') THEN(DO)
             CALL       PGM(SST978) PARM(&FRYM &TOYM)
             ENDDO
 /*                                                                 */
 /* Print dropout report by Reason Code -Added 20/7/2017            */
             IF         COND(&REP4 = 'X') THEN(DO)
             OPNQRYF    FILE((WRKSCN)) KEYFLD((SCNRSN) (SCNBNM) +
                          (SCNCSM) (SCNUSM)) OPNID(WRKSCN2)
             CALL       PGM(SST981) PARM(&FRYM &TOYM)
             CLOF       OPNID(WRKSCN2)
             ENDDO

 END:        DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKSCNL1' &MBR1)
             CALL       ZAPMBR ('WRKSCNL2' &MBR1)
             CALL       ZAPMBR ('WRKSCN' &MBR1)
             CALL       ZAPMBR ('WRKDBT' &MBR1)
             CALL       ZAPMBR ('WRKDLC' &MBR1)
             CALL       ZAPMBR ('WRKDPT' &MBR1)

             ENDPGM
