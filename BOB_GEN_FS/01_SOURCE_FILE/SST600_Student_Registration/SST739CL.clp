     /************************************************************* +
        PROGRAM NAME: SST739CL                                      +
        WRITTEN ON  : 10 Apr 2005                                   +
        PROGRAMMER  : Tee Chong Hong                                +
        Description : Student Card Label Printing                   +
     /**************************************************************/
             PGM        PARM(&STD# &CLS# &SDATE)

             DCL        VAR(&STD#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STD#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CLS#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&SDATE) TYPE(*DEC) LEN(8 0)
             DCL        &CANCOD *CHAR 2
             DCL        VAR(&PRT01) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRT02) TYPE(*CHAR) LEN(10)

             CALL       PGM(SST934) PARM(&PRT01 &PRT02)

             IF         COND(&PRT01 *NE ' ') THEN(DO)
             OVRPRTF    FILE(REPORT3) DEV(&PRT01) OUTQ(&PRT01)
             ENDDO

             IF         COND(&PRT01 *EQ ' ') THEN(DO)
             OVRPRTF    FILE(REPORT3)
             ENDDO

             CALL       PGM(SST737) PARM(&STD# &CLS# &SDATE)
             CALL       PGM(SST726) PARM(&STD#)


 END:        ENDPGM
