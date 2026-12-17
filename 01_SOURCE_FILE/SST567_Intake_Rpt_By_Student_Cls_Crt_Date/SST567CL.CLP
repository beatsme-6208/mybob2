     /************************************************************* +
        PROGRAM NAME: SST567CL                                      +
        WRITTEN ON  : 05 Aug 2014                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SST567                                 +
     /**************************************************************/
     /* Date     Name     Description                              */
     /* 281117   TAYLH    Amend program logic                      */
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        VAR(&REP1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP2) TYPE(*CHAR) LEN(1)
             DCL        VAR(&NEW) TYPE(*CHAR) LEN(1)
             DCL        VAR(&NWI) TYPE(*CHAR) LEN(1)
             DCL        VAR(&RJN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&COV) TYPE(*CHAR) LEN(1)
             DCL        VAR(&ADV) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TFR) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&FRDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODTC) TYPE(*CHAR) LEN(8)

             DCL        VAR(&SFRDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STODT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&SFRDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&STODTC) TYPE(*CHAR) LEN(8)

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

             CALL       PGM(SST567) PARM(&FRDT &TODT &SFRDT &STODT +
                          &REP1 &REP2 &NEW &NWI &RJN &COV &ADV &TFR +
                          &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             GOTO       END1
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)


             CHGVAR     VAR(&FRDTC)  VALUE(&FRDT)
             CHGVAR     VAR(&TODTC)  VALUE(&TODT)
             CHGVAR     VAR(&SFRDTC) VALUE(&SFRDT)
             CHGVAR     VAR(&STODTC) VALUE(&STODT)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SST568JQ) PARM(&FRDTC &TODTC +
                          &SFRDTC &STODTC &REP1 &REP2 &NEW &NWI +
                          &RJN &COV &ADV &TFR &MBR1)) JOBQ(&RUNQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'INTAKE_RPT'

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SST568JQ) PARM(&FRDTC &TODTC +
                          &SFRDTC &STODTC &REP1 &REP2 &NEW &NWI +
                          &RJN &COV &ADV &TFR &MBR1)) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('INTAKE_RPT')
             GOTO  END

END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
