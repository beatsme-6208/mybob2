/*===================================================================*/
             PGM

             DCL        VAR(&BATCH#) TYPE(*DEC) LEN(8 0) VALUE(0)
             DCL        VAR(&YM)     TYPE(*DEC) LEN(6 0) VALUE(0)

             DCL        VAR(&DATE06) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&DATE6)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CEN)    TYPE(*DEC) LEN(1 0)
             DCL        VAR(&DATE8)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&DATE08) TYPE(*DEC) LEN(8 0)

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('STC544')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
    /**/
             CALL       PGM(GETDAT) PARM(&DATE06)
             CALL       PGM(DATCHG) PARM(&DATE06 'DMY' 'DMY' &DATE6 +
                          &CEN)
             CALL       PGM(DAT505) PARM(&CEN &DATE6 &DATE8)
             CALL       PGM(DAT507) PARM(&DATE8 'DMY' 'YMD' &DATE08)
             CHGVAR     VAR(&YM) VALUE(&DATE08 / 100)

             CALL       PGM(STC544) PARM(&BATCH# &YM &INNBR)

 END:        ENDPGM
