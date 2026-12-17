/*  Date     Name     Description                                    */
/*===================================================================*/
             PGM

             DCL        VAR(&WYYMM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&WSTS)  TYPE(*CHAR) LEN(2)

             DCL        VAR(&INNBR)  TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&CLNUM)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ASUSR)  TYPE(*CHAR) LEN(10)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&PRGNM)  TYPE(*CHAR) LEN(8) VALUE('STC849')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/

             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO +
                          CMDLBL(ENDALL))

/*                                                                   */
/*===================================================================*/
/*  View YMS & Lic/Sat Teacher Payroll Approved By Branch Head       */
/*===================================================================*/

             CALL       PGM(STC854) PARM(&WYYMM &WSTS)

 ENDALL:     ENDPGM
