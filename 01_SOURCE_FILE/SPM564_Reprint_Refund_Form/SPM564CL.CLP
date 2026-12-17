/*===================================================================*/
             PGM

             DCL        VAR(&REFTXN) TYPE(*CHAR) LEN(1) VALUE('Q')
             DCL        VAR(&RSTS) TYPE(*CHAR) LEN(1) VALUE('R')
             DCL        VAR(&CANCO2) TYPE(*CHAR) LEN(2)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)

             DCL        VAR(&KEY) TYPE(*CHAR) LEN(2)

             DCL        VAR(&PRT01) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRT02) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNAM) TYPE(*CHAR) LEN(8) VALUE('SPM589')

             DCL        VAR(&INNUMB) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&REF#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&REFSTR) TYPE(*DEC) LEN(3 0)

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SPM564')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)


/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))

 SCREEN1:    CALL       PGM(SPM201) PARM(&CANCO2 &REFTXN &RSTS &REF#)

             IF         COND(&CANCO2 *NE 'OK') THEN(GOTO CMDLBL(END))

/*                                                                   */
             CALL       PGM(SPM564) PARM(&INNBR &REF# &REFSTR +
                          &KEY)

             IF         COND(&KEY *EQ 'KA') THEN(GOTO CMDLBL(END))

             CALL       PGM(SPM739) PARM(&PRT01 &PRT02 &PRGNAM)

             IF         COND(&PRT02 *NE ' ') THEN(DO)
             OVRPRTF    FILE(SPM589IP) DEV(&PRT02) DEVTYPE(*AFPDS) +
                          UOM(*INCH) OUTQ(&PRT02) COPIES(2)
             ENDDO

             IF         COND(&PRT02 *EQ ' ') THEN(DO)
             OVRPRTF    FILE(SPM589IP) DEVTYPE(*AFPDS) UOM(*INCH) +
                          COPIES(2)
             ENDDO

             CALL       PGM(SPM589) PARM(&INNUMB &REF# &REFSTR)


             GOTO       CMDLBL(SCREEN1)

 END:        ENDPGM
