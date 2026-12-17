/*===================================================================*/
             PGM
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SGM653')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&BATCH) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&RTIME) TYPE(*DEC) LEN(2 0)
             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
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

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKCUS' &MBR1)
             OVRDBF     FILE(WRKCUS) MBR(&MBR1)

             CALL       PGM(SGM653) PARM(&INNBR &RTIME &STRNUM)

             IF         COND(&RTIME *EQ 0) THEN(GOTO CMDLBL(DONE))

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)
             SBMJOB     CMD(CALL PGM(SGM653JQ) PARM(&MBR1 &INNBR)) +
                          JOB(SGM653JQ) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SGM653JQ  ')

 DONE:       CALL       PGM(ZAPMBR) PARM('WRKCUS  ' &MBR1)
             DLTOVR     FILE(*ALL)

 END:        ENDPGM
