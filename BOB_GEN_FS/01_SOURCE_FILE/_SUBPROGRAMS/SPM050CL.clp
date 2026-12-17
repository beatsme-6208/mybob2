     /************************************************************* +
        PROGRAM NAME: SPM050CL                                      +
        WRITTEN ON  : 20 Nov 2009                                   +
        PROGRAMMER  : Tee Chong Hong                                +
        Description : Registration Confirmation for On Demand Course+
        Note1       : To be printed when student register.          +
     /**************************************************************/
             PGM        PARM(&STD# &CLS#)

             DCL        VAR(&STD#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CLS#) TYPE(*DEC) LEN(8 0)

             DCL        VAR(&REC#) TYPE(*DEC) LEN(8 0)
             DCL        &CANCOD *CHAR 2
             DCL        VAR(&PRT01) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRT02) TYPE(*CHAR) LEN(10)
             DCL        VAR(&TYPE) TYPE(*CHAR) LEN(2)

             CALL       PGM(SST735) PARM(&PRT01 &PRT02)

             IF         COND(&PRT01 *NE ' ') THEN(DO)
             OVRPRTF    FILE(SPM050IP) DEV(&PRT01) DEVTYPE(*AFPDS) +
                          PAGESIZE(66 132 *ROWCOL) LPI(6) CPI(10) +
                          FRONTMGN(0 0) OVRFLW(66) DUPLEX(*YES) +
                          UOM(*INCH) BACKOVL(*NONE) OUTQ(&PRT01)
             ENDDO

             IF         COND(&PRT01 *EQ ' ') THEN(DO)
             OVRPRTF    FILE(SPM050IP) DEVTYPE(*AFPDS) PAGESIZE(66 +
                          132 *ROWCOL) LPI(6) CPI(10) FRONTMGN(0 0) +
                          OVRFLW(66) DUPLEX(*YES) UOM(*INCH) +
                          BACKOVL(*NONE)
             ENDDO

             CALL       PGM(SPM050) PARM(&STD# &CLS#)

END:         ENDPGM
