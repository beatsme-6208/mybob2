             PGM
             DCL        VAR(&USER) TYPE(*CHAR) LEN(10)
             DCL        &INNBR  *DEC 5 0
             DCL        &LVL   *CHAR 1    VALUE('S')
             DCL        &NAME  *CHAR 30
             DCL        &CMD   *CHAR 1
             DCL        &VAL   *CHAR 1
             DCL        VAR(&LEVEL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40) VALUE(' ')

/*===================================================================*/
/*  Retrieve Saleperson ID                                           */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&USER)
             CALL       PGM(GETUSR) PARM('SLP' &USER &LVL &INNBR +
                          &LEVEL &TITLE &CANCOD)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
             CALL       SOE532 (&INNBR)
END:         ENDPGM
