     /************************************************************* +
        PROGRAM NAME: SPM051CL                                      +
        WRITTEN ON  : 23 Nov 2009                                   +
        PROGRAMMER  : Tee Chong Hong                                +
        Description : Print Lesson Plan for On Demand Course.       +
     /**************************************************************/
             PGM

             DCL        VAR(&STD#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CLS#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&KEY) TYPE(*CHAR) LEN(2)
             DCL        &CANCOD *CHAR 2
             DCL        VAR(&PRT01) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRT02) TYPE(*CHAR) LEN(10)
             DCL        VAR(&SDATE) TYPE(*DEC) LEN(8 0)

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SPM051')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SPM051')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))

 SCREEN1:    CALL       PGM(SPM051) PARM(&INNBR &STD# &CLS# &KEY)

             IF         COND(&KEY *EQ 'KA') THEN(GOTO CMDLBL(END))

             CALL       PGM(SST735) PARM(&PRT01 &PRT02)

             IF         COND(&PRT01 *NE ' ') THEN(DO)
             OVRPRTF    FILE(SPM053IP) DEVTYPE(*AFPDS) PAGESIZE(85 +
                          66 *ROWCOL) LPI(6) CPI(10) FRONTMGN(0 0) +
                          OVRFLW(60) FOLD(*NO) OUTBIN(*DEVD) +
                          PAGRTT(90) DUPLEX(*YES) UOM(*INCH) +
                          BACKOVL(SPM052T 0 0 *CONSTANT) OUTQ(&PRT01)
             ENDDO

             IF         COND(&PRT01 *EQ ' ') THEN(DO)
             OVRPRTF    FILE(SPM053IP) DEVTYPE(*AFPDS) PAGESIZE(85 +
                          66 *ROWCOL) LPI(6) CPI(10) FRONTMGN(0 0) +
                          OVRFLW(60) FOLD(*NO) OUTBIN(*DEVD) +
                          PAGRTT(90) DUPLEX(*YES) UOM(*INCH) +
                          BACKOVL(SPM052T 0 0 *CONSTANT)
             ENDDO

             CALL       PGM(SPM053) PARM(&STD# &CLS#)

             GOTO       CMDLBL(SCREEN1)

END:         ENDPGM
