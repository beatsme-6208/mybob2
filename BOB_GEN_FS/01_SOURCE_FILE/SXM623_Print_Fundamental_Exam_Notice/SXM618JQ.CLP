 /*  */
             PGM        PARM(&INNBRC &CSTRNO &CPERIO &CEXMDT &CEXMNO +
                          &CGRDNO &CRPTIM &MBR)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(80)

             DCL        VAR(&TOUTQ) TYPE(*CHAR) LEN(10)

             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&STRNO) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&PERIOD) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EXMDTE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&EXMNO) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&GRDNO) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&RPTIME) TYPE(*DEC) LEN(2 0)

             DCL        VAR(&CSTRNO) TYPE(*CHAR) LEN(3)
             DCL        VAR(&CPERIO) TYPE(*CHAR) LEN(6)
             DCL        VAR(&CEXMDT) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CEXMNO) TYPE(*CHAR) LEN(6)
             DCL        VAR(&CGRDNO) TYPE(*CHAR) LEN(6)
             DCL        VAR(&CRPTIM) TYPE(*CHAR) LEN(2)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&EMAIL) TYPE(*CHAR) LEN(80)
             DCL        VAR(&MSGTX1) TYPE(*CHAR) LEN(250)
             DCL        VAR(&MSGTX2) TYPE(*CHAR) LEN(250)

/*to print by email or report */
             CHGVAR     VAR(&CTLQS) VALUE(8278)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&TOUTQ) VALUE(&CTLQAL)

/*CHOICE = 1 FOR Higher Grade Exam  */

  /*         CALL       PGM(ADDMBR) PARM('WRKEXM' &MBR) */
             OVRDBF     FILE(WRKEXM) MBR(&MBR)

             OVRPRTF    FILE(SXM618IP) DEVTYPE(*AFPDS) DUPLEX(*YES) +
                          BACKOVL(SXM596A 0 0 *CONSTANT) +
                          OUTQ(&TOUTQ) MAXRCDS(*NOMAX) SAVE(*YES)

             CHGVAR     VAR(&INNBR) VALUE(&INNBRC)
             CHGVAR     VAR(&STRNO) VALUE(&CSTRNO)
             CHGVAR     VAR(&PERIOD) VALUE(&CPERIO)
             CHGVAR     VAR(&EXMDTE) VALUE(&CEXMDT)
             CHGVAR     VAR(&EXMNO) VALUE(&CEXMNO)
             CHGVAR     VAR(&GRDNO) VALUE(&CGRDNO)
             CHGVAR     VAR(&RPTIME) VALUE(&CRPTIM)

             CALL       PGM(SXM618) PARM(&STRNO &PERIOD &EXMDTE +
                          &EXMNO &GRDNO &RPTIME)

             DLYJOB     DLY(15)
/***         CALL       PGM(DEV566CL) PARM(&TOUTQ)   ***/
             CALL       PGM(DEV583CL) PARM(&TOUTQ &EMAIL &MSGTX1 +
                          &MSGTX2)

             DLTOVR     FILE(WRKEXM)
             CALL       PGM(ZAPMBR) PARM('WRKEXM' &MBR)
             ENDPGM
