/*===================================================================*/
             PGM

             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('STC702')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&PAYYM) TYPE(*DEC)  LEN(6)
             DCL        VAR(&TCHR#) TYPE(*DEC)  LEN(5) VALUE(0)
             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1) VALUE(' ')

             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Store extract data in WRKREG before output to screen            */
/*===================================================================*/
             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKREG' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKREGL1' 'WRKREG' &MBR1)
             OVRDBF     FILE(WRKREG) MBR(&MBR1)
             OVRDBF     FILE(WRKREGL1) MBR(&MBR1)

             CALL       PGM(STC702) PARM(&INNBR &TCHR# &PAYYM &FLAG)

             DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKREGL1' &MBR1)
             CALL       ZAPMBR ('WRKREG' &MBR1)
 END:        ENDPGM
