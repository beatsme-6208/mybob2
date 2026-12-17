     /************************************************************* +
        PROGRAM NAME: SEN522CL                                      +
        WRITTEN ON  : 21 Apr 2022                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       :                                               +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 2
             DCL        VAR(&REPYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&REPYMC)  TYPE(*CHAR) LEN(6)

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

             CALL       PGM(SEN522) PARM(&REPYM &XRUNDT +
                          &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'KA') THEN(DO)
             GOTO       END
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&REPYMC)   VALUE(&REPYM)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SEN523JQ) PARM(&REPYMC +
                        )) JOB(SEN523JQ) JOBQ(&RUNQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'SEN523JQ '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SEN523JQ) PARM(&REPYMC  +
                        ))      +
                          JOB(SEN523JQ)   +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SEN523JQ  ')
             GOTO  END

 END:        ENDPGM
