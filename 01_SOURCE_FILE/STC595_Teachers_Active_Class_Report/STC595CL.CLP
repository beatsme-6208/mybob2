     /************************************************************* +
        PROGRAM NAME: STC595CL                                      +
        WRITTEN ON  : 30 Oct 2002                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for STC595                                 +
                                                                    +
        Date    Name    Description                                 +
        250309  TAYLH   Add working file WRKDPT for multi course &  +
                        WRKMPY for multi day                        +
     /**************************************************************/
             PGM
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MTCHN)  TYPE(*DEC)  LEN(5)
             DCL        VAR(&MTCHNC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&OPTION)   TYPE(*CHAR) LEN(1)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&REPYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&REPYMC) TYPE(*CHAR) LEN(6)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDP ' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKMPY' &MBR1)
             OVRDBF     FILE(WRKDP)  MBR(&MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)
             OVRDBF     FILE(WRKMPY) MBR(&MBR1)

             CALL       PGM(STC595) PARM(&MTCHN &REPYM &XRUNDT +
                          &XRUNTM &CANCOD &OPTION)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             GOTO       END1
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)


             CHGVAR     VAR(&REPYMC)  VALUE(&REPYM)
             CHGVAR     VAR(&MTCHNC)  VALUE(&MTCHN)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(STC518JQ) PARM(&REPYMC &MTCHNC +
                          &MBR1 &OPTION)) JOB(TCH_CLS) JOBQ(&RUNQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'TCH_CLS  '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(STC518JQ) PARM(&REPYMC &MTCHNC +
                          &MBR1 &OPTION)) JOB(TCH_CLS) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('TCH_CLS   ')
             GOTO  END

 END1:       CALL       PGM(ZAPMBR) PARM('WRKDP   ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKMPY  ' &MBR1)
 END:        DLTOVR     FILE(*ALL)
             ENDPGM
