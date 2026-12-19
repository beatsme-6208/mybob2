/*===================================================================*/
             PGM

             DCL        VAR(&PRTDN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&PRTPK) TYPE(*CHAR) LEN(1)
             DCL        &MBR    *CHAR 8
             DCL        &MBR1   *CHAR 8
             DCL        &MBR2   *CHAR 8
             DCL        &MBR3   *CHAR 8
             DCL        &OPTION *DEC (4 0) VALUE(1908)
             DCL        VAR(&TRM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&INFPI#) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&INFSP#) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&LVL) TYPE(*CHAR) LEN(1) VALUE('C')
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&VAL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&USER) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&CANCO1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&CANCO2) TYPE(*CHAR) LEN(2)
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
/*  SET UP FILES FOR INVENTORY UPDATE                       */

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('INVTRN' &MBR)
             OVRDBF     FILE(INVTRN) MBR(&MBR)

             CALL       PGM(MBRGET) PARM(&MBR3)
             CALL       PGM(ADDMBR) PARM('LIMITS' &MBR3)
             OVRDBF     FILE(LIMITS) MBR(&MBR3)

             CALL       PGM(SOE669) PARM(&INNBR &INFPI# &INFSP# +
                          &CANCOD &TRM)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END1))

             CALL       PGM(SBM002) PARM('INV038CL' &MBR &OPTION)

             OVRPRTF    FILE(DEL547IP) RPLUNPRT(*NO)
             CALL       PGM(DEL547) PARM(&PRTPK &PRTDN)

             DLTOVR     FILE(LIMITS)
             CALL       PGM(ZAPMBR) PARM('LIMITS' &MBR3)

             CALL       PGM(SOE672CL) PARM(&INFSP# &TRM)

 END1:       ENDPGM
