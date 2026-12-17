/*===================================================================*/
             PGM
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SGM585')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

/*                                                                   */
             DCL        VAR(&YRMTH) TYPE(*DEC) LEN(6 0) VALUE(0)
             DCL        VAR(&TPDTE) TYPE(*DEC) LEN(8 0) VALUE(0)
             DCL        VAR(&RYDTE) TYPE(*DEC) LEN(8 0) VALUE(0)
/*                                                                   */
             DCL        VAR(&DATE06) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&DATE6)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CEN)    TYPE(*DEC) LEN(1 0)
             DCL        VAR(&DATE8)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&DATE08) TYPE(*DEC) LEN(8 0)
/*===================================================================*/
/*  Retrieve School User ID                                         */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Call program                                                    */
/*===================================================================*/

             CALL       PGM(GETDAT) PARM(&DATE06)
             CALL       PGM(DATCHG) PARM(&DATE06 'DMY' 'DMY' &DATE6 +
                          &CEN)
             CALL       PGM(DAT505) PARM(&CEN &DATE6 &DATE8)
             CALL       PGM(DAT507) PARM(&DATE8 'DMY' 'YMD' &DATE08)
             CHGVAR     VAR(&YRMTH) VALUE(&DATE08 / 100)

             CALL       PGM(SGM585) PARM(&YRMTH &TPDTE &RYDTE)

 END:        ENDPGM
