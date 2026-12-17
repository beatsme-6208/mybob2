     /************************************************************* +
        PROGRAM NAME: SPM836CL                                      +
        WRITTEN ON  : 14 Oct 2004                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM836                                 +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 2

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&CDE)  TYPE(*DEC) LEN(2 0)
             DCL        VAR(&CDEC)  TYPE(*CHAR) LEN(2)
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

             CALL       PGM(SPM836) PARM(&CDE &FRDT &TODT &XRUNDT +
                          &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'KA') THEN(DO)
             GOTO       END1
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&CDEC)   VALUE(&CDE)
             CHGVAR     VAR(&FRDTC)  VALUE(&FRDT)
             CHGVAR     VAR(&TODTC)  VALUE(&TODT)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SPM837JQ) PARM(&CDEC &FRDTC +
                          &TODTC)) JOB(CHKGST) JOBQ(&RUNQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'SPM837JQ '

             GOTO       CMDLBL(END1)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SPM837JQ) PARM(&CDEC &FRDTC +
                          &TODTC)) JOB(CHKGST) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SPM837JQ ')

 END1:       ENDPGM
