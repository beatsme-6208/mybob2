/* @#$* Copyright Statement ********* Do not remove *********/
/************************************************************/
     /************************************************************* +
        PROGRAM NAME: SST787CL                                      +
        WRITTEN ON  : 13 Feb 2006                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SST787                                 +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        &REP1   *CHAR 1
             DCL        &REP2   *CHAR 1
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&FRYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TOYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TOYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TCHNC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&TCHN)  TYPE(*DEC)  LEN(5) VALUE(0)
             DCL        VAR(&INACT) TYPE(*CHAR) LEN(1)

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

             CALL       PGM(SST787) PARM( +
                          &FRYM &TOYM &INACT &TCHN &REP1 +
                          &REP2 &XRUNDT &XRUNTM +
                          &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             GOTO       END1
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)


             CHGVAR     VAR(&FRYMC)  VALUE(&FRYM)
             CHGVAR     VAR(&TOYMC)  VALUE(&TOYM)
             CHGVAR     VAR(&TCHNC)  VALUE(&TCHN)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SST788JQ) PARM(&FRYMC &TOYMC +
                          &INACT &TCHNC &REP1 &REP2 &MBR1)) +
                          JOB(SST788JQ) JOBQ(&RUNQ) SCDDATE(&XSCHDT) +
                          SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'SST788JQ '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SST788JQ) PARM(&FRYMC &TOYMC +
                          &INACT &TCHNC &REP1 &REP2 &MBR1)) +
                          JOB(SST788JQ) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SST788JQ  ')
             GOTO  END

END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
