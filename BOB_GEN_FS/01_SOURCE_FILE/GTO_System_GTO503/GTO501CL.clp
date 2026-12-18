/************************************************************/
/****** Program Name : GTO501CL                         *****/
/****** Written By   : LIM SWEE ANN                     *****/
/****** Date Written : 17/07/2008                       *****/
/************************************************************/
             PGM
             DCL        &FLAG   *CHAR 1
             DCL        &STRDAT *DEC 6
             DCL        &ENDDAT *DEC 6
             DCL        VAR(&EFFDAT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EFFTIM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EFFKEY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&CHRDAT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&CHRTIM) TYPE(*CHAR) LEN(6)
             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
             DCL        VAR(&STRDA1) TYPE(*CHAR) LEN(6)
             DCL        VAR(&ENDDA1) TYPE(*CHAR) LEN(6)

             CALL       PGM(GTO501) PARM(&STRDAT &ENDDAT &FLAG)
             IF         COND(&FLAG *EQ 'N') THEN(GOTO CMDLBL(END))

             CHGVAR     VAR(&STRDA1) VALUE(&STRDAT)
             CHGVAR     VAR(&ENDDA1) VALUE(&ENDDAT)

             SBMJOB     CMD(CALL PGM(GTO501JQ) PARM(&STRDA1 +
                          &ENDDA1)) JOB(GTO501JQ)

   END:     ENDPGM
