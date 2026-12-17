     /************************************************************* +
        PROGRAM NAME: STC587CL                                      +
        WRITTEN ON  : 14 Oct 2002                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for STC587                                 +
     /**************************************************************+
        Amended On  : 27 Apr 2005                                   +
        Amended By  : Janice Tay                                    +
      **************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        &REP1   *CHAR 1
             DCL        &REP2   *CHAR 1
             DCL        &REP3   *CHAR 1
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&ASYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&ASYMC) TYPE(*CHAR) LEN(6)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDPT'  &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC'  &MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)

             CALL       PGM(STC587) PARM(&ASYM &REP1 &REP2 &REP3 +
                          &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             GOTO       END1
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             DLTOVR     FILE(*ALL)
             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)


             CHGVAR     VAR(&ASYMC)  VALUE(&ASYM)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(STC588JQ) PARM(&ASYMC &REP1 +
                          &REP2 &REP3 &MBR1)) JOB(TCH_SUM) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'TCH_SUM'

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(STC588JQ) PARM(&ASYMC &REP1 +
                          &REP2 &REP3 &MBR1)) JOB(TCH_SUM) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('TCH_SUM   ')
             GOTO       CMDLBL(END)

END1:        CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
END:         ENDPGM
