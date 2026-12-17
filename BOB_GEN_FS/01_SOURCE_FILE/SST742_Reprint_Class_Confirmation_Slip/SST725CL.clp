     /************************************************************* +
        PROGRAM NAME: SST725CL                                      +
        WRITTEN ON  : 17 Mar 2005                                   +
        PROGRAMMER  : Tee Chong Hong                                +
        Description : Class Confirmation Slip Printing and Student  +
                      Label for Student Card printing               +
        Note1       : Student Card label to be printed only for     +
                      'N'ormal Course.                              +
     /**************************************************************/
             PGM        PARM(&STD# &CLS# &SDATE &TYPE)

             DCL        VAR(&STD#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CLS#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&SDATE) TYPE(*DEC) LEN(8 0)
             DCL        &CANCOD *CHAR 2
             DCL        VAR(&PRT01) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRT02) TYPE(*CHAR) LEN(10)
             DCL        VAR(&TYPE) TYPE(*CHAR) LEN(2)

             CALL       PGM(SST735) PARM(&PRT01 &PRT02)


             IF         COND(&PRT01 *NE ' ') THEN(DO)
             OVRPRTF    FILE(SST725IP) DEV(&PRT01) DEVTYPE(*AFPDS) +
                          PAGESIZE(66 132 *ROWCOL) LPI(6) CPI(10) +
                          FRONTMGN(0 0) OVRFLW(66) UOM(*INCH) +
                          OUTQ(&PRT01)
             ENDDO

             IF         COND(&PRT01 *EQ ' ') THEN(DO)
             OVRPRTF    FILE(SST725IP) DEVTYPE(*AFPDS) PAGESIZE(66 +
                          132 *ROWCOL) LPI(6) CPI(10) FRONTMGN(0 0) +
                          OVRFLW(66) UOM(*INCH)
             ENDDO

             CALL       PGM(SST725) PARM(&STD# &CLS# &SDATE)

 /*To execute only if type='N'  */

             IF         COND(&TYPE *NE 'N ') THEN(GOTO CMDLBL(END))

             IF         COND(&PRT02 *NE ' ') THEN(DO)
             OVRPRTF    FILE(REPORT3) DEV(&PRT02) OUTQ(&PRT02)
             ENDDO

             IF         COND(&PRT02 *EQ ' ') THEN(DO)
             ENDDO

             CALL       PGM(SST737) PARM(&STD# &CLS# &SDATE)
             CALL       PGM(SST726) PARM(&STD#)


 END:        ENDPGM
