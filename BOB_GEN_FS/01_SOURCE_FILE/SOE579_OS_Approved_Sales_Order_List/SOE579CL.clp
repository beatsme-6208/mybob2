             PGM

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&EFFDAT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EFFTIM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EFFKEY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&CHRDAT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&CHRTIM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&CNT1#) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CNT2#) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&DAT1#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&DAT2#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&PAGEBK) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INVTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&STR#) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&STRC) TYPE(*CHAR) LEN(3)

             DCL        VAR(&CNT1) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CNT2) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DAT1) TYPE(*CHAR) LEN(6)
             DCL        VAR(&DAT2) TYPE(*CHAR) LEN(6)

             CHGVAR     VAR(&CANCOD) VALUE('  ')

/** selection screen **/

             CALL       PGM(SOE579) PARM(&CNT1# &DAT1# &CNT2# &DAT2# +
                          &STR# &CANCOD)

             IF         COND(&CANCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             CHGVAR     VAR(&CNT1) VALUE(&CNT1#)
             CHGVAR     VAR(&CNT2) VALUE(&CNT2#)
             CHGVAR     VAR(&DAT1) VALUE(&DAT1#)
             CHGVAR     VAR(&DAT2) VALUE(&DAT2#)
             CHGVAR     VAR(&STRC) VALUE(&STR#)

             CALL       PGM(DAT502) PARM(&EFFDAT &EFFTIM &EFFKEY)
             IF         COND(&EFFKEY *NE 'KG') THEN(GOTO CMDLBL(END))

/* call JQ for report */

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             IF         COND(&EFFDAT *NE 0) THEN(DO)

             CHGVAR     VAR(&CHRDAT) VALUE(&EFFDAT)
             CHGVAR     VAR(&CHRTIM) VALUE(&EFFTIM)

             SBMJOB     CMD(CALL PGM(SOE579JQ) PARM(&CNT1 &DAT1 +
                          &CNT2 &DAT2 &STRC)) JOB(OS_BAL) +
                          JOBQ(&RUNQ) SCDDATE(&CHRDAT) SCDTIME(&CHRTIM)

             ENDDO      /* &EFFDAT <> 0 */
             ELSE       CMD(DO)

             SBMJOB     CMD(CALL PGM(SOE579JQ) PARM(&CNT1 &DAT1 +
                          &CNT2 &DAT2 &STRC)) JOB(OS_BAL) JOBQ(&RUNQ)

             ENDDO      /* &EFFDAT = 0 */

             CALL       PGM(MSGJOBQ) PARM('SOE579JQ')

 END:        ENDPGM
