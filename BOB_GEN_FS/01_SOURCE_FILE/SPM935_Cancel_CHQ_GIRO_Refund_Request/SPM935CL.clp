/*===================================================================*/
             PGM

             DCL        VAR(&REFTXN) TYPE(*CHAR) LEN(1) VALUE('Q')
             DCL        VAR(&RSTS) TYPE(*CHAR) LEN(1) VALUE('R')
             DCL        VAR(&BCH#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SPM935')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&CANCO2) TYPE(*CHAR) LEN(2)

/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/

 SCREEN1:    CALL       PGM(SPM201) PARM(&CANCO2 &REFTXN &RSTS &BCH#)

             IF         COND(&CANCO2 *NE 'OK') THEN(GOTO CMDLBL(END))

             CALL       PGM(SPM935) PARM(&INNBR &BCH#)
             GOTO CMDLBL(SCREEN1)

 END:        ENDPGM
