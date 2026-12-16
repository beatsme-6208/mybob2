/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('STC772')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Business Table                                                  */
/*===================================================================*/
 START1:
             CALL       PGM(MBRGET) PARM(&MBR)

             CALL       PGM(ADDMBR) PARM('WRKTML' &MBR)
             OVRDBF     FILE(WRKTML) MBR(&MBR)
             CALL       PGM(ADDLFMBR) PARM('WRKTMLL1' 'WRKTML' &MBR)
             OVRDBF     FILE(WRKTMLL1) MBR(&MBR)

             CALL       PGM(ADDMBR) PARM('WRKREG' &MBR)
             OVRDBF     FILE(WRKREG) MBR(&MBR)
             CALL       PGM(ADDLFMBR) PARM('WRKREGL1' 'WRKREG' &MBR)
             OVRDBF     FILE(WRKREGL1) MBR(&MBR)
             CALL       PGM(ADDLFMBR) PARM('WRKREGL5' 'WRKREG' &MBR)
             OVRDBF     FILE(WRKREGL5) MBR(&MBR)

 START2:     CALL       PGM(STC772)

             CALL       PGM(ZAPMBR) PARM('WRKREGL1' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKREGL5' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKREG' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKTMLL1' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKTML' &MBR)
             DLTOVR     FILE(WRKTML)
             DLTOVR     FILE(WRKREG)


 END:        ENDPGM
