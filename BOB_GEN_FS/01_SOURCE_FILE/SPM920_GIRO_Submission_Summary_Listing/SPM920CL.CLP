/*===================================================================*/
             PGM

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SPM920')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&SDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&SDATEC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&BTCH#) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&BTCH#C) TYPE(*CHAR) LEN(5)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)


/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/

             CALL       PGM(SPM920) PARM(&BTCH# &SDATE &KEY1)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&SDATEC) VALUE(&SDATE)
             CHGVAR     VAR(&BTCH#C) VALUE(&BTCH#)

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKDBA' &MBR)

             OVRDBF     FILE(WRKDBA) MBR(&MBR)
             CALL       PGM(ADDLFMBR) PARM('WRKDBAL1' 'WRKDBA' &MBR)

             SBMJOB     CMD(CALL PGM(SPM921CL) PARM(&BTCH#C &SDATEC +
                          &MBR)) JOB(SPM921CL) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SPM921CL')

                        GOTO END

 END1:       DLTOVR     FILE(WRKDBA)
             CALL       PGM(ZAPMBR) PARM('WRKDBAL1' &MBR)
 END:        ENDPGM
