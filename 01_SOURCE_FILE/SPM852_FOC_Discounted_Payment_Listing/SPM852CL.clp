/************************************************************/
     /************************************************************* +
        PROGRAM NAME: SPM852CL                                      +
        WRITTEN ON  : 5 Jan 2005                                    +
        PROGRAMMER  : Janice Tay                                    +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&FRYM)   TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRYMC)  TYPE(*CHAR) LEN(6)
             DCL        VAR(&TOYM)   TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TOYMC)  TYPE(*CHAR) LEN(6)
             DCL        VAR(&FOCDS)  TYPE(*DEC) LEN(1 0)
             DCL        VAR(&FOCDSC) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CDE)    TYPE(*DEC) LEN(2 0)
             DCL        VAR(&CDEC)   TYPE(*CHAR) LEN(2)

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
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)

             CALL       PGM(SPM852) PARM(&FRYM &TOYM &FOCDS &CDE +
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


             CHGVAR     VAR(&FRYMC)   VALUE(&FRYM)
             CHGVAR     VAR(&TOYMC)   VALUE(&TOYM)
             CHGVAR     VAR(&FOCDSC)  VALUE(&FOCDS)
             CHGVAR     VAR(&CDEC)    VALUE(&CDE)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SPM853JQ) PARM(&FRYMC &TOYMC +
                          &FOCDSC &CDEC &MBR1)) JOB(SPM853JQ) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'SPM853JQ '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SPM853JQ) PARM(&FRYMC &TOYMC +
                        &FOCDSC &CDEC &MBR1))      +
                          JOB(SPM853JQ) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SPM853JQ  ')
             GOTO  END

END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
