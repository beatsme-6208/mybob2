     /************************************************************* +
        PROGRAM NAME: SRM515CL                                      +
        WRITTEN ON  : 7 Apr 2003                                    +
        PROGRAMMER  : Janice Tay                                    +
        Date    Name    Description                                 +
     04/10/11   TAYLH   Add parameter in SRM515 to indicate request +
                        data download                               +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        &DAY    *CHAR 1
             DCL        &REP1   *CHAR 1
             DCL        &REP2   *CHAR 1
             DCL        &REP3   *CHAR 1
             DCL        &DWNYN  *CHAR 1
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&RPYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&RPYMC) TYPE(*CHAR) LEN(6)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)

             CALL       PGM(SRM515) PARM(&RPYM &DAY &REP1 &REP2 +
                          &REP3 &DWNYN &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             GOTO       END1
             ENDDO

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&RPYMC)  VALUE(&RPYM)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SRM516JQ) PARM(&RPYMC  &DAY +
                          &REP1 &REP2 &REP3 &DWNYN &MBR1)) +
                          JOB(STUDIO_LST) JOBQ(&RUNQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'Studio_Lst'

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SRM516JQ) PARM(&RPYMC &DAY +
                          &REP1 &REP2 &REP3 &DWNYN &MBR1))      +
                          JOB(Studio_Lst) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('Studio_Lst')
             GOTO  END

END1:        DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
END:         ENDPGM
