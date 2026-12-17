     /************************************************************* +
        PROGRAM NAME: SXM683CL                                      +
        WRITTEN ON  : 18 Feb 2016                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SXM683                                 +
                                                                    +
      Date    Name   Description                                    +
      240616  TAYLH  Add multi Exam Code                            +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        &REP1   *CHAR 1
             DCL        &REP2   *CHAR 1
             DCL        &MTRNUM *CHAR 1
             DCL        &MEXMCD *CHAR 1
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&EXMYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EXMYMC) TYPE(*CHAR) LEN(6)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)
             DCL        VAR(&REPFR)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&REPFRC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&REPTO)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&REPTOC) TYPE(*CHAR) LEN(8)
     /***    DCL        VAR(&EXAM#)  TYPE(*DEC) LEN(6 0)   ***/
             DCL        VAR(&EXAMC) TYPE(*CHAR) LEN(6)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)

             CALL       PGM(SXM683) PARM(&REP1 &REP2 &REPFR &REPTO +
                        &EXMYM &MTRNUM &MEXMCD &XRUNDT &XRUNTM +
                          &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
             GOTO       END
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&REPFRC)  VALUE(&REPFR)
             CHGVAR     VAR(&REPTOC)  VALUE(&REPTO)
       /**   CHGVAR     VAR(&EXAMC)   VALUE(&EXAM#)   **/
             CHGVAR     VAR(&EXMYMC)  VALUE(&EXMYM)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)


             SBMJOB     CMD(CALL PGM(SXM684JQ) PARM(&REP1 &REP2 +
                          &REPFRC &REPTOC &MTRNUM &MEXMCD &EXMYMC +
                          &MBR1)) JOBQ(&RUNQ) SCDDATE(&XSCHDT) +
                          SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'SXM684JQ '

             GOTO       CMDLBL(END)


 SCREEN1:    SBMJOB     CMD(CALL PGM(SXM684JQ) PARM(&REP1 &REP2 +
                          &REPFRC &REPTOC &MTRNUM &MEXMCD &EXMYMC +
                          &MBR1)) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SXM684JQ  ')
             GOTO  END

             DLTOVR     FILE(*ALL)
 END:        ENDPGM
