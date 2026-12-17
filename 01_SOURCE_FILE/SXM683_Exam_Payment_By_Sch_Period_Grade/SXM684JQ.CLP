     /************************************************************* +
      Date    Name   Description                                    +
      240616  TAYLH  Add multi Exam Code                            +
     /**************************************************************/

 START:      PGM        PARM(&REP1 &REP2 &FRDTC &TODTC &MTRNUM +
                          &MEXMCD &EXMYMC &MBR)

             DCL        VAR(&MBR)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&RUNQ)  TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS)  TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
             DCL        VAR(&REP1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP2) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FRDT)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODT)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MTRNUM) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MEXMCD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&EXMYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EXMYMC) TYPE(*CHAR) LEN(6)
  /**        DCL        VAR(&EXAM#)  TYPE(*DEC) LEN(6 0)  **/
  /**        DCL        VAR(&EXAMC) TYPE(*CHAR) LEN(6)    **/

/* FINALLY SUBMIT THE AUDIT FILE CREATION PROCESS */
    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CALL       PGM(ADDMBR) PARM('WRKSRY' &MBR)
             CALL       PGM(ADDMBR) PARM('WRKSRS' &MBR)
             OVRDBF     FILE(WRKSRY) MBR(&MBR) SHARE(*YES)
             OVRDBF     FILE(WRKSRS) MBR(&MBR) SHARE(*YES)
             OVRDBF     FILE(WRKDLC) MBR(&MBR) SHARE(*YES)
             OVRDBF     FILE(WRKDPT) MBR(&MBR) SHARE(*YES)

             CHGVAR     VAR(&FRDT)  VALUE(&FRDTC)
             CHGVAR     VAR(&TODT)  VALUE(&TODTC)
             CHGVAR     VAR(&EXMYM) VALUE(&EXMYMC)

/*                                                                   */
             OVRPRTF    FILE(SXM684R2) PAGESIZE(*N 180) CPI(12)
/*                                                                   */
             CALL       PGM(SXM684) PARM(&REP1 &REP2 &MTRNUM &MEXMCD +
                          &FRDT &TODT &EXMYM)

 END:        DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKSRY  ' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKSRS  ' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR)

             ENDPGM
