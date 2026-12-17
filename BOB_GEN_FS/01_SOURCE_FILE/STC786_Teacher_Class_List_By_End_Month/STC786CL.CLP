     /************************************************************* +
        PROGRAM NAME: STC786CL                                      +
        WRITTEN ON  : 28 Dec 2015                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for STC786                                 +
                                                                    +
        Date    Name    Description                                 +
     /**************************************************************/
             PGM
             DCL        VAR(&CANCOD)  TYPE(*CHAR) LEN(2)
             DCL        VAR(&MBR1)    TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT)  TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM)  TYPE(*CHAR) LEN(6)

             DCL        VAR(&MTRNUM)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&MCRSCD)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&WLVL)    TYPE(*DEC) LEN(2 0)
             DCL        VAR(&WLVLC)   TYPE(*CHAR) LEN(2)
             DCL        VAR(&REPYM)   TYPE(*DEC) LEN(6 0)
             DCL        VAR(&REPYMC)  TYPE(*CHAR) LEN(6)

             DCL        VAR(&RUNQ)    TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS)   TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS)  TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV)  TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL)  TYPE(*CHAR) LEN(10)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)

             CALL       PGM(STC786) PARM(&MTRNUM &MCRSCD &WLVL +
                          &REPYM &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'NK') THEN(DO)
             GOTO       END1
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ)   VALUE(&CTLQAL)
             CHGVAR     VAR(&REPYMC) VALUE(&REPYM)
             CHGVAR     VAR(&WLVLC)  VALUE(&WLVL)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(STC787JQ) PARM(&MTRNUM &MCRSCD +
                          &WLVLC &REPYMC &MBR1)) JOB(STC787JQ) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'STC787JQ  '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(STC787JQ) PARM(&MTRNUM &MCRSCD +
                          &WLVLC &REPYMC &MBR1)) JOB(STC787JQ) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('STC787JQ  ')
             GOTO  END

 END1:       CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
 END:        DLTOVR     FILE(*ALL)
             ENDPGM
