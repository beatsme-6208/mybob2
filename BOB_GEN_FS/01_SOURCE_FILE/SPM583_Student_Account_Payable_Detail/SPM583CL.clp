     /************************************************************* +
     *  PROGRAM NAME: SPM583CL                                      +
     *  WRITTEN ON  : 23 Apr 2009                                   +
     *  PROGRAMMER  : TEECH                                         +
     *  Description : To print Student AP detail report with users  +
     *                allowed to input conditions.                  +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 2
             DCL        VAR(&WTRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&WTRNUC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&APDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&APDATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&RECSTS) TYPE(*CHAR) LEN(1)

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

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SPM583')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)

/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Business Table                                                  */
/*===================================================================*/

             CALL       PGM(SPM583) PARM(&WTRNUM &RECSTS &APDATE +
                          &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'KA') THEN(DO)
             GOTO       END
             ENDDO

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&WTRNUC) VALUE(&WTRNUM)
             CHGVAR     VAR(&APDATC) VALUE(&APDATE)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SPM584) PARM(&WTRNUC &RECSTS +
                          &APDATC)) JOB(AP_RPT) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'AP_Rpt   '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SPM584) PARM(&WTRNUC &RECSTS +
                          &APDATC)) JOB(AP_RPT) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('Student AP')
             GOTO  END

END:         ENDPGM
