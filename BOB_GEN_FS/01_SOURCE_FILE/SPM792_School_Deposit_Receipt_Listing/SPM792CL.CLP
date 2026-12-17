     /************************************************************* +
        PROGRAM NAME: SPM792CL                                      +
        WRITTEN ON  : 07 July 2004                                  +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM792                                 +
                                                                    +
      Date    Name   Description                                    +
      070406  TAYLH  Add Flg MTRNUM to indicate multi sch selected  +
                     or blank for all schools (N-All, Y-multi sel)  +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        &REP1   *CHAR 1
             DCL        &REP2   *CHAR 1
             DCL        &MTRNUM *CHAR 1
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&ASDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ASDTC) TYPE(*CHAR) LEN(8)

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

             CALL       PGM(SPM792) PARM(&ASDT +
                          &REP1 &REP2 &MTRNUM &XRUNDT &XRUNTM +
                          &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             GOTO       END1
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&ASDTC)  VALUE(&ASDT)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SPM793JQ) PARM(&ASDTC +
                          &REP1 &REP2 &MTRNUM &MBR1)) +
                          JOB(SPM793JQ) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'SPM793JQ '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SPM793JQ) PARM(&ASDTC +
                          &REP1 &REP2 &MTRNUM &MBR1))      +
                          JOB(SPM793JQ) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SPM793JQ  ')
             GOTO  END

END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
