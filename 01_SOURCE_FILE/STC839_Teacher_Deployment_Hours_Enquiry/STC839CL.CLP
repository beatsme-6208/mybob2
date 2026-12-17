             PGM

             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('STC839')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCD2) TYPE(*CHAR) LEN(2)

             DCL        VAR(&TCHR#) TYPE(*DEC) LEN(5 0) VALUE(99999)
             DCL        VAR(&TYPE) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MTH) TYPE(*DEC)  LEN(6 0)
             DCL        VAR(&DAY) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FID) TYPE(*DEC)  LEN(3 0)
             DCL        VAR(&LID) TYPE(*DEC)  LEN(3 0)
             DCL        VAR(&STI) TYPE(*DEC)  LEN(4 0)


/*===================================================================*/
/*  Check user program access authority                              */
/*===================================================================*/

             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCD2 &STRNUM &SPELVL)
             IF         COND(&CANCD2 *NE 'OK') THEN(GOTO +
                          CMDLBL(END))

/*===================================================================*/
             CALL       PGM(STC839) PARM(&TCHR# &MTH &DAY &FID &LID +
                          &STI)

 END:        ENDPGM
