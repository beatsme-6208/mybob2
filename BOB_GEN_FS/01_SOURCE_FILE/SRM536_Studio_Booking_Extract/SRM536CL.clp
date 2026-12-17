     /************************************************************* +
        PROGRAM NAME: SRM536CL                                      +
        WRITTEN ON  : 30 May 2025                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SRM536                                 +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 2

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&FRDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODTC) TYPE(*CHAR) LEN(8)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CALL       PGM(SRM536) PARM( &FRDT &TODT &XRUNDT +
                          &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'KA') THEN(DO)
             GOTO       END1
             ENDDO

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&FRDTC)  VALUE(&FRDT)
             CHGVAR     VAR(&TODTC)  VALUE(&TODT)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SRM535JQ) PARM(&FRDTC &TODTC)) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'SRM535JQ '

             GOTO       CMDLBL(END1)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SRM535JQ) PARM(&FRDTC +
                          &TODTC)) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SRM535JQ  ')

 END1:       ENDPGM
