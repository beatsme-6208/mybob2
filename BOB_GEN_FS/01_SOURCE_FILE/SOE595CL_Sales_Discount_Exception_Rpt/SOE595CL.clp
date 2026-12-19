             PGM

             DCL        VAR(&USER) TYPE(*CHAR) LEN(10)
             DCL        VAR(&LVL) TYPE(*CHAR) LEN(1) VALUE('S')
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&VAL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&LEVEL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40) VALUE(' ')
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&SDATE) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EDATE) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&STYPE) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DISC) TYPE(*DEC) LEN(5 2)
             DCL        VAR(&KEY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&STAFF) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&OVRFLG) TYPE(*CHAR) LEN(1)

             DCL        VAR(&ONHALF) TYPE(*DEC) LEN(5 0)

/*===================================================================*/
/*  Retrieve ARRUSR ID                                               */
/*===================================================================*/

             RTVUSRPRF  RTNUSRPRF(&USER)
             CALL       PGM(GETUSR) PARM('ARR' &USER &LVL &INNBR +
                          &LEVEL &TITLE &CANCOD)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END1))

             CALL       PGM(SOE595) PARM(&INNBR &SDATE &EDATE &STYPE +
                          &DISC &STAFF &KEY &OVRFLG &ONHALF)
             IF         COND(&KEY *NE 'OK') THEN(GOTO CMDLBL(END1))

             CALL       PGM(SOE595JQ) PARM(&SDATE &EDATE &STYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

      /*     SBMJOB     CMD(CALL PGM(SOE595JQ) PARM(&SDATE &EDATE +
                          &STYPE &DISC &STAFF))   */

 END1:       ENDPGM
