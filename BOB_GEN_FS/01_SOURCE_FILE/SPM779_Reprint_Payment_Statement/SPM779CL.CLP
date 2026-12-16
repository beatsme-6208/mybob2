     /************************************************************* +
        PROGRAM NAME: SPM779CL                                      +
        WRITTEN ON  : 11 Jun 2004                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM779                                 +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 2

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

             DCL        VAR(&WTNUM)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&WTNUMC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&WTRNM)  TYPE(*DEC) LEN(3 0)
             DCL        VAR(&WTRNMC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&WFPAG)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&WFPAGC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&WTPAG)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&WTPAGC) TYPE(*CHAR) LEN(6)

             CALL       PGM(SPM779) PARM(&WTNUM &WTRNM &WFPAG &WTPAG +
                          &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'KA') THEN(DO)
             GOTO       END1
             ENDDO

             CHGVAR     VAR(&WTNUMC) VALUE(&WTNUM)
             CHGVAR     VAR(&WTRNMC) VALUE(&WTRNM)
             CHGVAR     VAR(&WFPAGC) VALUE(&WFPAG)
             CHGVAR     VAR(&WTPAGC) VALUE(&WTPAG)

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)
             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SPM780J1) PARM(&WTNUMC &WTRNMC +
                          &WFPAGC &WTPAGC)) JOB(SPM780J1) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'PymtState'

             GOTO       CMDLBL(END1)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SPM780J1) PARM(&WTNUMC &WTRNMC +
                          &WFPAGC &WTPAGC)) JOB(SPM780J1) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('PymtState')
 END1:       ENDPGM
