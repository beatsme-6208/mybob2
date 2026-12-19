             PGM
             DCL        &INNBR  *DEC 5 0
             DCL        &INCNTR *DEC 8 0
             DCL        &LVL   *CHAR 1    VALUE('C')
             DCL        &NAME  *CHAR 30
             DCL        &CMD   *CHAR 1
             DCL        &VAL   *CHAR 1
             DCL        VAR(&LEVEL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40) VALUE(' ')
             DCL        VAR(&USER) TYPE(*CHAR) LEN(10)

/*===================================================================*/
/*  Retrieve Saleperson ID                                           */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&USER)
             CALL       PGM(GETUSR) PARM('SLP' &USER &LVL &INNBR +
                          &LEVEL &TITLE &CANCOD)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */

             CALL       SOE535 (&INNBR)
END:         ENDPGM
