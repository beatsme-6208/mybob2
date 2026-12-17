/*===================================================================*/
/* Date      Name     Descriptio                                     */
/* 080812    TAYLH    Add paramer to date month when call SST555JQ   */
/*                    Remove zip SCGIRX                              */
/*===================================================================*/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST555')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CMDKEY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&OPT1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&OPT2) TYPE(*CHAR) LEN(1)
             DCL        VAR(&OPT3) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INSTR) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&RECSTS) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INYMFR) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&INYMTO) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&INYMTC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&SEL1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&SEL2) TYPE(*CHAR) LEN(1)
/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Business Table                                                  */
/*===================================================================*/

             CALL       PGM(MBRGET) PARM(&MBR1)
/*For Base*/
             CALL       PGM(ADDMBR) PARM('WRKBSE' &MBR1)
/*For Course*/
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR1)
/*For CourseUnit*/
             CALL       PGM(ADDMBR) PARM('WRKTER' &MBR1)
/*For Store*/
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
/*For Store Postal Code */
             CALL       PGM(ADDMBR) PARM('WRKIMG' &MBR1)

/*For Store student Recs*/
             CALL       PGM(ADDMBR) PARM('WRKDEM' &MBR1)
             CALL       PGM(ADDMBR) PARM('SCGIRX' &MBR1)

             OVRDBF     FILE(WRKBSE) MBR(&MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)
             OVRDBF     FILE(WRKTER) MBR(&MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)
             OVRDBF     FILE(WRKIMG) MBR(&MBR1)
             OVRDBF     FILE(WRKDEM) MBR(&MBR1)
             OVRDBF     FILE(SCGIRX) MBR(&MBR1)

             CALL       PGM(SST555) PARM(&INNBR &OPT1 &OPT2 &OPT3 +
                          &INSTR &RECSTS &INYMFR &INYMTO &SEL1 +
                          &SEL2 &CMDKEY)

             IF         COND(&CMDKEY = 'KA') THEN(DO)
             GOTO       END1
             ENDDO

             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

 /* 8/8/12   SBMJOB     CMD(CALL PGM(SST555JQ) PARM(&MBR1)) +       */
 /*                       JOB(SST555JQ) JOBQ(&JOBQ)                 */

 /* 8/8/12                                                          */
             CHGVAR     VAR(&INYMTC) VALUE(&INYMTO)
             SBMJOB     CMD(CALL PGM(SST555JQ) PARM(&MBR1 &INYMTC)) +
                          JOB(SST555JQ) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SST555JQ')

END1:        DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKBSE  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKTER  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKIMG  ' &MBR1)
 /*          CALL       PGM(ZAPMBR) PARM('WRKDEM  ' &MBR1) */
 /* 8/8/12   CALL       PGM(ZAPMBR) PARM('SCGIRX  ' &MBR1) */

END:         DLTOVR     FILE(*ALL)
             ENDPGM

