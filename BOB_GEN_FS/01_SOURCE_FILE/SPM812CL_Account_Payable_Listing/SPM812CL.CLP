     /************************************************************* +
        PROGRAM NAME: SPM812CL                                      +
        WRITTEN ON  : 27 Aug 2004                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM812                                 +
                                                                    +
      Date    Name   Description                                    +
      060406  TAYLH  Add Flg MTRNUM to indicate multi sch selected  +
                     or blank for all schools (N-All, Y-multi sel)  +
      110825  TAYLH  Add Flg DWNLDD to download details to excel    +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 2
             DCL        &REP1   *CHAR 1
             DCL        &REP2   *CHAR 1
             DCL        &DETR   *CHAR 1
             DCL        &MTRNUM *CHAR 1
             DCL        &DWNLDD *CHAR 1
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&RECAMT) TYPE(*DEC) LEN(7 2)
             DCL        VAR(&RECAMC) TYPE(*CHAR) LEN(7)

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

             CALL       PGM(SPM812) PARM(&REP1 &REP2 &DETR &MTRNUM +
                          &XRUNDT &XRUNTM &CANCOD &RECAMT &DWNLDD)

             IF         COND(&CANCOD = 'KA') THEN(DO)
             GOTO       END1
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&RECAMC) VALUE(&RECAMT)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SPM813JQ) PARM(&REP1 &REP2 +
                          &DETR &MTRNUM &MBR1 &RECAMC &DWNLDD)) +
                          JOB(AP_RPT) JOBQ(&RUNQ) SCDDATE(&XSCHDT) +
                          SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'AP_Rpt   '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SPM813JQ) PARM(&REP1 &REP2 +
                          &DETR &MTRNUM &MBR1 &RECAMC &DWNLDD)) +
                          JOB(AP_RPT) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('AP_Rpt    ')
             GOTO  END

END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
