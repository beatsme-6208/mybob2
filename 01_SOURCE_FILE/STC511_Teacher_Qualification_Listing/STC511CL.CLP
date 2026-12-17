     /************************************************************* +
        PROGRAM NAME: STC511CL                                      +
        WRITTEN ON  : 5 Aug  2003                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for STC511                                 +
      Amendment     :                                               +
      Date    Name   Description                                    +
      260705  TAYLH  Add exm bord, chg course base to course code   +
      240407  TAYLH  Add teacher#                                   +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        &MCSCSE *CHAR 1
             DCL        &MSTR   *CHAR 1
             DCL        &TCHN   *DEC  5 0
             DCL        &TCHNC  *CHAR 5
             DCL        &MEXBRD *CHAR 8
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&TCHTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TCHSTS) TYPE(*CHAR) LEN(1)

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
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)

             CALL       PGM(STC511) PARM(&MSTR &MCSCSE &TCHTYP +
                        &TCHSTS &TCHN &MEXBRD &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
             GOTO       END
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&TCHNC) VALUE(&TCHN)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(STC510JQ) PARM(&TCHTYP &TCHSTS +
                          &MSTR &TCHNC &MEXBRD &MBR1)) JOB(QUAL_LST) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'QUAL_LST  '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(STC510JQ) PARM(&TCHTYP &TCHSTS +
                          &MSTR &TCHNC &MEXBRD &MBR1)) +
                          JOB(QUAL_LST) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('QUAL_LST  ')

END:         DLTOVR     FILE(*ALL)
             ENDPGM
