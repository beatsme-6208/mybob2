     /************************************************************* +
        PROGRAM NAME: SEN506JQ                                      +
        WRITTEN ON  : 06 Dec 2005                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : JQ for SEN506                                 +
     /**************************************************************/
     /* Date    Name    Description                                */
     /* 250711 TAYLH  Add extract enrolment data from student cls  */
     /*               by School, Course, Day (add OPT4)            */
     /**************************************************************/
             PGM        PARM(&OPT1 &OPT2 &OPT3 &OPT4 &REPYMC)
             DCL        &OPT1   *CHAR 1
             DCL        &OPT2   *CHAR 1
             DCL        &OPT3   *CHAR 1
             DCL        &OPT4   *CHAR 1
             DCL        &XOPT   *CHAR 1
             DCL        VAR(&REPYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&REPYMC)  TYPE(*CHAR) LEN(6)

             OVRDBF     FILE(SENENR) SHARE(*YES)
             OVRDBF     FILE(SFEENR) SHARE(*YES)

             IF         COND(&OPT1 *EQ 'X') THEN(DO)
             CHGVAR     VAR(&XOPT) VALUE('1')
             CALL       PGM(SEN507C1) PARM(&XOPT &REPYMC)
             ENDDO
             IF         COND(&OPT2 *EQ 'X') THEN(DO)
             CHGVAR     VAR(&XOPT) VALUE('2')
             CALL       PGM(SEN507C2) PARM(&XOPT &REPYMC)
             ENDDO
             IF         COND(&OPT3 *EQ 'X') THEN(DO)
             CHGVAR     VAR(&XOPT) VALUE('3')
             CALL       PGM(SEN507C3) PARM(&XOPT &REPYMC)
             CHGVAR     VAR(&XOPT) VALUE('4')
             CALL       PGM(SEN507C4) PARM(&XOPT &REPYMC)
             ENDDO
     /*                                                            */
     /*  Extract data from Student Class -By Sch, Course, Day      */
             IF         COND(&OPT4 *EQ 'X') THEN(DO)
             CALL       PGM(SST910JQ) PARM(&REPYMC)
             ENDDO

             DLTOVR     FILE(*ALL)
 END:        ENDPGM
