/*===================================================================*/
             PGM        PARM(&EXM# &YM &FID)

             DCL        VAR(&FID) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&EXM#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EXMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&YMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&FIDC) TYPE(*CHAR) LEN(3)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&EXMC) VALUE(&EXM#)
             CHGVAR     VAR(&YMC) VALUE(&YM)
             CHGVAR     VAR(&FIDC) VALUE(&FID)
/*                                                                   */
             SBMJOB     CMD(CALL PGM(SXM651JQ) PARM(&EXMC &YMC +
                          &FIDC)) JOBQ(&RUNQ)
 END:        ENDPGM
