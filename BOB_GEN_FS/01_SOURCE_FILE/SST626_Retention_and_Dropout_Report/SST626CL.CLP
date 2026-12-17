     /************************************************************* +
        PROGRAM NAME: SST626CL                                      +
        WRITTEN ON  : 14 May 2002                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SST626                                 +
     /**************************************************************/
     /*  Date   Name   Description                                  +
     /* 010606  TAYLH  Add MTRNUM, MCRSEU for SST627JQ              +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        &MCRSEU *CHAR 1
             DCL        &MSTR   *CHAR 1
             DCL        &REP1   *CHAR 1
             DCL        &REP2   *CHAR 1
             DCL        &REP3   *CHAR 1
             DCL        &REP4   *CHAR 1
             DCL        &REP5   *CHAR 1
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&FRYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&ASYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&ASYMC) TYPE(*CHAR) LEN(6)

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

             CALL       PGM(SST626) PARM(&MSTR &MCRSEU  +
                          &FRYM &ASYM  &REP1 +
                          &REP2 &REP3  &REP4 &REP5 &XRUNDT &XRUNTM +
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
             CHGVAR     VAR(&ASYMC)  VALUE(&ASYM)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SST627JQ) PARM(&FRYMC &ASYMC +
                          &MSTR &MCRSEU &REP1 &REP2 &REP3 &REP4 +
                          &REP5 &MBR1)) JOB(RET_RPT) JOBQ(&RUNQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'Ret_Rpt  '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SST627JQ) PARM(&FRYMC &ASYMC +
                          &MSTR &MCRSEU &REP1 &REP2 &REP3 &REP4 +
                          &REP5 &MBR1)) JOB(RET_RPT) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('Ret_Rpt   ')
             GOTO  END

END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
