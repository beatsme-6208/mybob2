/*===================================================================*/
/*  SOE008CL  INVOICE ENTRY/UPDATE CALLING PROGRAM                   */
/*===================================================================*/
             PGM        PARM(&FLAG)

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&LVL) TYPE(*CHAR) LEN(1) VALUE('C')
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&VAL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&USER) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&LEVEL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40) VALUE(' ')

/*===================================================================*/
/*  Retrieve Saleperson ID                                           */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&USER)
             CALL       PGM(GETUSR) PARM('SLP' &USER &LVL &INNBR +
                          &LEVEL &TITLE &CANCOD)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END1))
/*                                                                   */
/* exit if not valid userid for sales staff                          */
/*                                                                   */
/*===================================================================*/
/*   Customer Invoice Entry                                          */
/*===================================================================*/
             OVRDBF     FILE(ARCDTL) NBRRCDS(300)
             OVRDBF     FILE(ARCNTR) WAITFILE(*IMMED) WAITRCD(*IMMED)
             OVRDBF     FILE(ARCEMP) WAITFILE(*IMMED) WAITRCD(*IMMED)

             CALL       PGM(SOE520) PARM(&INNBR &INCNTR &FLAG)

 END:        RCLRSC
             DLTOVR     FILE(*ALL)
 END1:       ENDPGM
