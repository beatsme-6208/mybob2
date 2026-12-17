     /************************************************************* +
        PROGRAM NAME: SPM735CL                                      +
        WRITTEN ON  : 11 Dec 2003                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       :                                               +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        VAR(&MSTR) TYPE(*CHAR) LEN(1)
             DCL        VAR(&PGSTS) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&RECSTS) TYPE(*CHAR) LEN(1)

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

             CALL       PGM(SPM735) PARM(&MSTR &PGSTS  +
                        &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             GOTO       END
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SPM736JQ) PARM(&PGSTS +
                        &MBR1)) JOB(SPM736) JOBQ(&RUNQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       PGM(MSGJOBQ) PARM('SPM736JQ')

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SPM736JQ) PARM(&PGSTS  +
                        &MBR1)) JOB(SPM736) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SPM736JQ  ')

END:         DLTOVR     FILE(*ALL)
             ENDPGM
