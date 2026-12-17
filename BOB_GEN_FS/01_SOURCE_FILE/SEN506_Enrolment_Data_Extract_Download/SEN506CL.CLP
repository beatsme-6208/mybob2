     /************************************************************* +
        PROGRAM NAME: SEN506CL                                      +
        WRITTEN ON  : 15 Feb 2005                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SEN506                                 +
     /**************************************************************/
     /* Date    Name    Description                                */
     /* 061205 TAYLH  Amend program to submit one job for all      */
     /*               extraction instead of one for each extract   */
     /* 250711 TAYLH  Add extract enrolment data from student cls  */
     /*               by School, Course, Day (add OPT4)            */
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 2
             DCL        &OPT1   *CHAR 1
             DCL        &OPT2   *CHAR 1
             DCL        &OPT3   *CHAR 1
             DCL        &OPT4   *CHAR 1
             DCL        VAR(&REPYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&REPYMC)  TYPE(*CHAR) LEN(6)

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

             CALL       PGM(SEN506) PARM(&REPYM &OPT1 &OPT2 &OPT3 +
                        &OPT4  &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'KA') THEN(DO)
             GOTO       END
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&REPYMC)   VALUE(&REPYM)

             IF         COND(&XRUNDT *NE 0) THEN(DO)
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

             SBMJOB     CMD(CALL PGM(SEN506JQ) PARM(&OPT1 &OPT2 +
                          &OPT3 &OPT4 &REPYMC)) JOB(SEN506JQ) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             ENDDO

             IF         COND(&XRUNDT *EQ 0) THEN(DO)
             SBMJOB     CMD(CALL PGM(SEN506JQ) PARM(&OPT1 &OPT2 +
                          &OPT3 &OPT4 &REPYMC)) JOB(SEN506JQ) +
                          JOBQ(&RUNQ)
             ENDDO
             CALL       PGM(MSGJOBQ) PARM('SEN506    ')

 END:        ENDPGM
