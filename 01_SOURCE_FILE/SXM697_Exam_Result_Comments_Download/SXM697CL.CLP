     /************************************************************* +
        PROGRAM NAME: SXM697CL                                      +
        WRITTEN ON  : 29 Jun 2022                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SXM697                                 +
                                                                    +
      Date    Name   Description                                    +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        &MEXMCD *CHAR 1
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&EXMYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EXMYMC) TYPE(*CHAR) LEN(6)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)
             DCL        VAR(&EXAMC) TYPE(*CHAR) LEN(6)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1) SHARE(*YES)

             CALL       PGM(SXM697) PARM(&EXMYM &MEXMCD &XRUNDT +
                          &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
             GOTO       END
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&EXMYMC)  VALUE(&EXMYM)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)


             SBMJOB     CMD(CALL PGM(SXM698JQ) PARM(&MEXMCD &EXMYMC +
                          &MBR1)) JOBQ(&RUNQ) SCDDATE(&XSCHDT) +
                          SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'SXM698JQ '

             GOTO       CMDLBL(END)


 SCREEN1:    SBMJOB     CMD(CALL PGM(SXM698JQ) PARM(&MEXMCD &EXMYMC +
                          &MBR1)) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SXM698JQ  ')
             GOTO  END

             DLTOVR     FILE(*ALL)
 END:        ENDPGM
