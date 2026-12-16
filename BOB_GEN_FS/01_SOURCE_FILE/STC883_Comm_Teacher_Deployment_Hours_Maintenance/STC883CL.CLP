             PGM

             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('STC883')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCD2) TYPE(*CHAR) LEN(2)

             DCL        VAR(&TCHR#) TYPE(*DEC)  LEN(5 0)
             DCL        VAR(&TYP)  TYPE(*CHAR) LEN(1) VALUE('1')
             DCL        VAR(&MTH) TYPE(*DEC)  LEN(6 0)
             DCL        VAR(&FID) TYPE(*DEC) LEN(3 0) VALUE(0)
             DCL        VAR(&LID) TYPE(*DEC) LEN(3 0) VALUE(0)

/*===================================================================*/
/*  Check user program access authority                              */
/*===================================================================*/

             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCD2 &STRNUM &SPELVL)
             IF         COND(&CANCD2 *NE 'OK') THEN(GOTO +
                          CMDLBL(END))

/*===================================================================*/
             CALL       PGM(STC883)

 END:        ENDPGM
