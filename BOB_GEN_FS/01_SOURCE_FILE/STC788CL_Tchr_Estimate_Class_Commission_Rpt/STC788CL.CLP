     /************************************************************* +
        PROGRAM NAME: STC788CL                                      +
        WRITTEN ON  : 04 Mar 2016                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for STC788                                 +
                                                                    +
      Date    Name   Description                                    +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)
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

             CALL       PGM(STC788) PARM( +
                        &REPFR &REPTO  +
                          &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             GOTO       END
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&REPFRC)  VALUE(&REPFR)
             CHGVAR     VAR(&REPTOC)  VALUE(&REPTO)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

             SBMJOB     CMD(CALL PGM(STC789JQ) PARM( +
                          &REPFRC &REPTOC)) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'STC789JQ '

             GOTO       CMDLBL(END)


 SCREEN1:    SBMJOB     CMD(CALL PGM(STC789JQ) PARM( +
                          &REPFRC &REPTOC)) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('STC789JQ  ')
             GOTO  END

             DLTOVR     FILE(*ALL)
 END:        ENDPGM
