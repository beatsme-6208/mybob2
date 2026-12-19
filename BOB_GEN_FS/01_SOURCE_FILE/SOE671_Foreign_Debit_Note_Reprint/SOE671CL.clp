/************************************************************/
/******                                                 *****/
/****** Program Name : SOE672CL                         *****/
/****** Written By   : Tee Chong Hong                   *****/
/****** Date Written : 22 June 2005                     *****/
/******                Foreign Debit Note Printing      *****/
/************************************************************/
             PGM
             DCL        &CANCOD *CHAR 2
             DCL        &SP     *DEC (8 0)
             DCL        VAR(&PRTID) TYPE(*CHAR) LEN(10)

             CALL       PGM(SOE671) PARM(&CANCOD &SP &PRTID)


             IF         (&CANCOD *EQ 'KA') THEN(GOTO END)

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */


             IF         COND(&PRTID *NE ' ') THEN(DO)
             OVRPRTF    FILE(SOE672IP) DEV(&PRTID) DEVTYPE(*AFPDS) +
                          PAGESIZE(66 132 *ROWCOL) LPI(6) CPI(10) +
                          FRONTMGN(0 0) OVRFLW(66) UOM(*INCH) +
                          OUTQ(&PRTID)
             ENDDO

             IF         COND(&PRTID *EQ ' ') THEN(DO)
             OVRPRTF    FILE(SOE672IP) DEVTYPE(*AFPDS) PAGESIZE(66 +
                          132 *ROWCOL) LPI(6) CPI(10) FRONTMGN(0 0) +
                          OVRFLW(66) UOM(*INCH)
             ENDDO

             CALL       PGM(SOE672) PARM(&SP)


   END:     ENDPGM
