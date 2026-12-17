/*===================================================================*/
             PGM

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&OPT1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&OPT2) TYPE(*CHAR) LEN(1)
             DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&STR) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&STRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&MSTR) TYPE(*CHAR) LEN(1)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
             DCL        VAR(&KEY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST551')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)

/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */

      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)


         /*   To request screen                        **/

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR)
             OVRDBF     FILE(WRKDLC) MBR(&MBR)
             OVRDBF     FILE(WRKDPT) MBR(&MBR)


             CALL       PGM(SST551) PARM(&MSTR &INNBR &KEY &YYMM +
                          &OPT1 &OPT2)

             IF         COND(&KEY *EQ 'KA') THEN(GOTO CMDLBL(END1))

             CHGVAR     VAR(&YYMMC) VALUE(&YYMM)
             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)

             SBMJOB     CMD(CALL PGM(SST552JQ) PARM(&INNBRC &YYMMC +
                          &MBR &OPT1 &OPT2)) JOB(SST552JQ) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SST552')

                        GOTO END


END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR)
             DLTOVR     FILE(*ALL)

 END:        ENDPGM
