     /************************************************************* +
        PROGRAM NAME: SST100CL                                      +
        WRITTEN ON  : 1 Feb 2023                                    +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SST100                                 +
     /**************************************************************/
     /*  Date     Name       Description                            +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        &MCSE   *CHAR 1
             DCL        &MSTR   *CHAR 1
             DCL        &MRSN   *CHAR 1
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&FRYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TOYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TOYMC) TYPE(*CHAR) LEN(6)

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
             CALL       PGM(ADDMBR) PARM('WRKDBS' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)
             OVRDBF     FILE(WRKDBS) MBR(&MBR1)

             CALL       PGM(SST100) PARM(&MSTR &MCSE &MRSN  +
                          &FRYM &TOYM  +
                          &XRUNDT &XRUNTM +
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

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SST101JQ) PARM(&FRYMC &TOYMC +
                          &MSTR &MCSE  &MRSN  +
                          &MBR1)) JOB(SST101JQ) JOBQ(&RUNQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'SST101JQ'

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SST101JQ) PARM(&FRYMC &TOYMC +
                          &MSTR &MCSE &MRSN +
                          &MBR1)) JOB(SST101JQ) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SST101JQ')
             GOTO  END

END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDBS  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
