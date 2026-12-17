     /************************************************************* +
        PROGRAM NAME: SPM170CL                                      +
        WRITTEN ON  : 27 Nov 2018                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM170                                 +
                                                                    +
      Date    Name   Description                                    +
     /**************************************************************/
             PGM
             DCL        VAR(&FRDT)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODT)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MTRNUM) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)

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

START:       CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)

             CALL       PGM(SPM170) PARM(&FRDT &TODT &MTRNUM &XRUNDT +
                          &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             GOTO       END1
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ)   VALUE(&CTLQAL)
             CHGVAR     VAR(&FRDTC)  VALUE(&FRDT)
             CHGVAR     VAR(&TODTC)  VALUE(&TODT)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(IMMED1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SPM171JQ) PARM(&FRDTC +
                          &TODTC &MTRNUM &MBR1)) +
                          JOB(SPM171JQ) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'SPM171JQ '

             GOTO       CMDLBL(END)

 IMMED1:     SBMJOB     CMD(CALL PGM(SPM171JQ) PARM(&FRDTC +
                          &TODTC &MTRNUM &MBR1))      +
                          JOB(SPM171JQ) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SPM171JQ  ')
             DLTOVR     FILE(*ALL)
             GOTO       CMDLBL(START)

END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
