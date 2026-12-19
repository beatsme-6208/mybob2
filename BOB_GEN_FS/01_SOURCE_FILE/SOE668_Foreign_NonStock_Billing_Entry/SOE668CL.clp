/*===================================================================*/
             PGM

             DCL        VAR(&SALTYP) TYPE(*CHAR) LEN(1) VALUE('N')
             DCL        VAR(&INFSA#) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&LVL) TYPE(*CHAR) LEN(1) VALUE('C')
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&VAL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&USER) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&CANCO1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&LEVEL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40) VALUE(' ')
             DCL        VAR(&STS) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FLG) TYPE(*CHAR) LEN(1)

/*===================================================================*/
/*  Retrieve Saleperson ID                                           */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&USER)
             CALL       PGM(GETUSR) PARM('PRX' &USER &LVL &INNBR +
                          &LEVEL &TITLE &CANCOD)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END1))
/*                                                                   */
/* exit if not valid userid for sales staff                          */
/*                                                                   */
/*===================================================================*/
/*   Customer Foreign Sales Order                                    */
/*===================================================================*/

             CALL       PGM(SOE600) PARM(&INNBR &INFSA# &CANCO1 +
                          &SALTYP)
             IF         COND(&CANCO1 *NE 'OK') THEN(GOTO CMDLBL(END1))
             CALL       PGM(SOE603) PARM(&INFSA# &INNBR &STS &FLG)
             CALL       PGM(SOE604) PARM(&INFSA#)

 END1:       ENDPGM
