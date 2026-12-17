     /**************************************************************/
     /* PROGRAM NAME: SCH523CL                                     */
     /* WRITTEN ON  : 08 March 2004                                */
     /* PROGRAMMER  : LIM SWEE ANN                                 */
     /**************************************************************/
             PGM
             DCL        VAR(&COMP#) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&COMP1) TYPE(*CHAR) LEN(3)
             DCL        VAR(&BGTNAM) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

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

             CALL       PGM(SCH523) PARM(&COMP# &BGTNAM &CANCOD)

             IF         COND(&CANCOD = 'KA') THEN(GOTO CMDLBL(END))

             CHGVAR     &COMP1 &COMP#

             CALL       PGM(DAT502) PARM(&EFFDAT &EFFTIM &EFFKEY)
             IF         COND(&EFFKEY *NE 'KG') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)


             IF         COND(&EFFDAT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))

             CHGVAR     VAR(&CHRDAT) VALUE(&EFFDAT)
             CHGVAR     VAR(&CHRTIM) VALUE(&EFFTIM)

             SBMJOB     CMD(CALL PGM(SCH523JQ) PARM(&COMP1 &BGTNAM +
                          &RUNQ)) JOB(SCH523JQ) JOBQ(&RUNQ) +
                          SCDDATE(&CHRDAT) SCDTIME(&CHRTIM)
             CALL       MSGJOBQ 'SCH_Budget'
             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SCH523JQ) PARM(&COMP1 &BGTNAM +
                     &RUNQ)) JOB(SCH523JQ) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SCH_Budget')

END:         ENDPGM
