     /************************************************************* +
        PROGRAM NAME: STC671CL                                      +
        WRITTEN ON  : 28 NOV 2011                                   +
        PROGRAMMER  : TeeCH                                         +
        NOTES       : CL for STC671                                 +
     /**************************************************************/
             PGM
             DCL        VAR(&CMDKEY) TYPE(*CHAR) LEN(2)

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SPM610')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&CRSCDE) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CDATEC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CRSTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STS) TYPE(*CHAR) LEN(1)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)

/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)

             CALL       PGM(STC671) PARM(&INNBR &CRSCDE &CRSTYP +
                          &CDATE &STS &XRUNDT &XRUNTM &CMDKEY)

             IF         COND(&CMDKEY = 'KA') THEN(DO)
             GOTO       END1
             ENDDO

/*                                                                   */
    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&CDATEC)  VALUE(&CDATE)
             CHGVAR     VAR(&INNBRC)  VALUE(&INNBR)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

             SBMJOB     CMD(CALL PGM(STC538JQ) PARM(&INNBRC &CRSCDE +
                          &CRSTYP &CDATEC &STS &MBR1)) JOB(TCH_FEE) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       PGM(MSGJOBQ) PARM('TCH_FEE')

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(STC538JQ) PARM(&INNBRC &CRSCDE +
                          &CRSTYP &CDATEC &STS &MBR1)) JOB(TCH_FEE) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('TCH_FEE')
             GOTO  END

 END1:       CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
             DLTOVR     FILE(*ALL)
 END:        ENDPGM
