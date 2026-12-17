/*===================================================================*/
             PGM
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&ANS) TYPE(*CHAR) LEN(1)
             DCL        VAR(&REQDTE) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&REQDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)

             DCL        VAR(&INNUMB) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&INNUMC) TYPE(*CHAR) LEN(5)

             DCL        VAR(&SCHNO) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SCHNOC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST805')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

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

             CALL       PGM(SST805) PARM(&REQDTE &SCHNO &INNUMB &KEY1)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))

             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&REQDTC) VALUE(&REQDTE)
             CHGVAR     VAR(&SCHNOC) VALUE(&SCHNO)
             CHGVAR     VAR(&INNUMC) VALUE(&INNUMB)

             SBMJOB     CMD(CALL PGM(SST806JQ) PARM(&REQDTC &SCHNOC +
                          &INNUMC)) JOB(SST806JQ) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SST806JQ')

 END:        ENDPGM
