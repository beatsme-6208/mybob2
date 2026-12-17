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


 SCREEN1:    CALL       PGM(SPM851) PARM(&INNBR &STD# &CLS# &SDATE +
                          &KEY)

             IF         COND(&KEY *EQ 'KA') THEN(GOTO CMDLBL(END))

             CALL       PGM(SST819CL) PARM(&STD# &CLS# &SDATE &INNBR)

             GOTO       CMDLBL(SCREEN1)

 END:        ENDPGM
