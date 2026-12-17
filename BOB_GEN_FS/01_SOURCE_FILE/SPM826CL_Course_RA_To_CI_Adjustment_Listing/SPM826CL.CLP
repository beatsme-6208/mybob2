     /************************************************************* +
        PROGRAM NAME: SPM826CL                                      +
        WRITTEN ON  : 6 Oct 2004                                    +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM826                                 +
                                                                    +
      Date    Name   Description                                    +
      060406  TAYLH  Add Flg MTRNUM to indicate multi sch selected  +
                     or blank for all schools (N-All, Y-multi sel)  +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 2
             DCL        VAR(&REPYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&REPYMC)  TYPE(*CHAR) LEN(6)
             DCL        VAR(&REP1)   TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP2)   TYPE(*CHAR) LEN(1)
             DCL        VAR(&MTRNUM) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)

             CALL       PGM(SPM826) PARM(&REPYM &REP1 &REP2 &MTRNUM +
                          &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'KA') THEN(DO)
             GOTO       END1
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&REPYMC)   VALUE(&REPYM)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SPM827JQ) PARM(&REPYMC &REP1 +
                          &REP2 &MTRNUM &MBR1)) JOB(RA_CI) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'RACI_Rpt '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SPM827JQ) PARM(&REPYMC  +
                          &REP1 &REP2 &MTRNUM &MBR1))      +
                          JOB(RACI)   +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('RACI_Rpt  ')
             GOTO  END

END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
