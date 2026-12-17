/*===================================================================*/
             PGM

             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)

             DCL        VAR(&KEY) TYPE(*CHAR) LEN(2)

             DCL        VAR(&PRT01) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRT02) TYPE(*CHAR) LEN(10)

             DCL        VAR(&STD#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CLS#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&SDATE) TYPE(*DEC) LEN(8 0)

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST500')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)


/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */

        /*   To request screen                        **/


 SCREEN1:    CALL       PGM(SST742) PARM(&INNBR &STD# &CLS# &SDATE +
                          &KEY)

             IF         COND(&KEY *EQ 'KA') THEN(GOTO CMDLBL(END))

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


             GOTO       CMDLBL(SCREEN1)

 END:        ENDPGM
