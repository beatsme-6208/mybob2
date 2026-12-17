     /************************************************************* +
        PROGRAM NAME: SPM806CL                                      +
        WRITTEN ON  : 2 Aug 2004                                    +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM806                                 +
                                                                    +
      Date    Name   Description                                    +
      030406  TAYLH  Add Flg MTRNUM to indicate multi sch selected  +
                     or blank for all schools (N-All, Y-multi sel)  +
                     Add Flg MCRSCD to indicate multi crs selected  +
                     or blank for all course  (N-All, Y-multi sel)  +
      160811  TAYLH  Add new report 5 by course base/course/school  +
      181011  TAYLH  Change input Report YM to Report Date From/To  +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        &REP1   *CHAR 1
             DCL        &REP2   *CHAR 1
             DCL        &REP3   *CHAR 1
             DCL        &REP4   *CHAR 1
             DCL        &REP5   *CHAR 1
             DCL        &MTRNUM *CHAR 1
             DCL        &MCRSCD *CHAR 1
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&REPYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&REPYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&REPFR)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&REPFRC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&REPTO)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&REPTOC) TYPE(*CHAR) LEN(8)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDP ' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)
             OVRDBF     FILE(WRKDP)  MBR(&MBR1)

 /**         CALL       PGM(SPM806) PARM(&REPYM &REP1 &REP2 &REP3 +
                          &REP4 &REP5 &MTRNUM &MCRSCD &XRUNDT +
                          &XRUNTM &CANCOD)                        **/
             CALL       PGM(SPM806) PARM(&REP1 &REP2 &REP3 &REP4 +
                          &REP5 &REPFR &REPTO &MTRNUM &MCRSCD +
                          &XRUNDT &XRUNTM &CANCOD)


             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             GOTO       END1
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)


             CHGVAR     VAR(&REPYMC)  VALUE(&REPYM)
             CHGVAR     VAR(&REPFRC)  VALUE(&REPFR)
             CHGVAR     VAR(&REPTOC)  VALUE(&REPTO)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
 /***        SBMJOB     CMD(CALL PGM(SPM807JQ) PARM(&REPYMC &REP1 +
                          &REP2 &REP3 &REP4 &REP5 &MTRNUM &MCRSCD +
                          &MBR1)) JOB(CI_RPT) JOBQ(&RUNQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)     **/

             SBMJOB     CMD(CALL PGM(SPM807JQ) PARM(&REP1 &REP2 +
                          &REP3 &REP4 &REP5 &REPFRC &REPTOC &MTRNUM +
                          &MCRSCD &MBR1)) JOB(CI_RPT) JOBQ(&RUNQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'CI_RPT   '

             GOTO       CMDLBL(END)

 /*SCREEN1:  SBMJOB     CMD(CALL PGM(SPM807JQ) PARM(&REPYMC &REP1 +
                          &REP2 &REP3 &REP4 &REP5 &MTRNUM &MCRSCD +
                          &MBR1)) JOB(CI_RPT) JOBQ(&RUNQ)          */

 SCREEN1:    SBMJOB     CMD(CALL PGM(SPM807JQ) PARM(&REP1 &REP2 +
                          &REP3 &REP4 &REP5 &REPFRC &REPTOC &MTRNUM +
                          &MCRSCD &MBR1)) JOB(CI_RPT) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('CI_RPT    ')
             GOTO  END

END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDP   ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
