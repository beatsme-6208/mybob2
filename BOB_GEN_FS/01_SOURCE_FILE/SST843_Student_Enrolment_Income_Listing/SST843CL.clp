     /************************************************************* +
        PROGRAM NAME: SST843CL                                      +
        WRITTEN ON  : 02 Dec 2008                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SST843                                 +
     /**************************************************************/
     /*  Date   Name   Description                                  +
     /**************************************************************/
             PGM
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MCRSEU) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MSTR) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MDAY) TYPE(*CHAR) LEN(1)
             DCL        VAR(&RPYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&STTM) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&ENTM) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&RPYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&STTMC) TYPE(*CHAR) LEN(4)
             DCL        VAR(&ENTMC) TYPE(*CHAR) LEN(4)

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
             CALL       PGM(ADDMBR) PARM('WRKMPY' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)
             OVRDBF     FILE(WRKMPY) MBR(&MBR1)

             CALL       PGM(SST843) PARM(&MSTR &MCRSEU &MDAY +
                          &RPYM &STTM &ENTM  +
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

             CHGVAR     VAR(&RPYMC)  VALUE(&RPYM)
             CHGVAR     VAR(&STTMC)  VALUE(&STTM)
             CHGVAR     VAR(&ENTMC)  VALUE(&ENTM)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SST844JQ) PARM(&RPYMC &STTMC +
                        &ENTMC &MSTR &MCRSEU &MDAY +
                        &MBR1)) JOB(SST844JQ) JOBQ(&RUNQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'SST844JQ '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SST844JQ) PARM(&RPYMC &STTMC +
                          &ENTMC &MSTR &MCRSEU &MDAY              +
                          &MBR1)) JOB(SST844JQ) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SST844JQ  ')
             GOTO  END

END1:        DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKMPY  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
