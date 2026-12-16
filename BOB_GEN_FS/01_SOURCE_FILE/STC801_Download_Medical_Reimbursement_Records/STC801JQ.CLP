     /************************************************************* +
        PROGRAM NAME: STC801JQ                                      +
        WRITTEN ON  : 28 Oct 2016                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : JQ for STC801                                 +
     /**************************************************************/
     /* Date    Name    Description                                */
     /**************************************************************/
             PGM        PARM(&OPT1 &OPT2 &OPT3 &OPT4 &REPYMC)
             DCL        &OPT1   *CHAR 1
             DCL        &OPT2   *CHAR 1
             DCL        &OPT3   *CHAR 1
             DCL        &OPT4   *CHAR 1
             DCL        &XOPT   *CHAR 1
             DCL        VAR(&REPYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&REPYMC)  TYPE(*CHAR) LEN(6)

             IF         COND(&OPT1 *EQ 'X') THEN(DO)
             CALL       PGM(STC811JQ) PARM(&REPYMC)
             ENDDO
             IF         COND(&OPT2 *EQ 'X') THEN(DO)
             CALL       PGM(STC814JQ) PARM(&REPYMC)
             ENDDO
             IF         COND(&OPT3 *EQ 'X') THEN(DO)
             CALL       PGM(STC815JQ) PARM(&REPYMC)
             ENDDO
             IF         COND(&OPT4 *EQ 'X') THEN(DO)
             CALL       PGM(STC816JQ) PARM(&REPYMC)
             ENDDO


 END:        ENDPGM
