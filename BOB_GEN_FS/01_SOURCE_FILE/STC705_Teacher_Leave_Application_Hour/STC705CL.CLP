/*===================================================================*/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CMDKEY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('STC705')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&TCHR#) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&ETYPE) TYPE(*CHAR) LEN(2)
             DCL        VAR(&FTIME) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CMDKEA) TYPE(*CHAR) LEN(2)
             DCL        VAR(&LUNIT) TYPE(*CHAR) LEN(1)
             DCL        VAR(&LSDTE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&LEDTE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&RMK) TYPE(*CHAR) LEN(80)
             DCL        VAR(&CMDKEB) TYPE(*CHAR) LEN(2)
             DCL        VAR(&EFRYM) TYPE(*DEC) LEN(6 0)

             DCL        VAR(&CMDKEC) TYPE(*CHAR) LEN(2)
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
 START1:     CALL       PGM(STC705) PARM(&INNBR &TCHR# &ETYPE &CMDKEY)

             IF         COND(&CMDKEY *EQ 'KA') THEN(GOTO CMDLBL(END))

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKTML' &MBR)

             OVRDBF     FILE(WRKTML) MBR(&MBR)

             CALL       PGM(ADDLFMBR) PARM('WRKTMLL1' 'WRKTML' &MBR)
             OVRDBF     FILE(WRKTMLL1) MBR(&MBR)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKREG' &MBR1)

             OVRDBF     FILE(WRKREG) MBR(&MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKREGL1' 'WRKREG' &MBR1)
             OVRDBF     FILE(WRKREGL1) MBR(&MBR1)

             OVRDBF     FILE(WRKREG) MBR(&MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKREGL5' 'WRKREG' &MBR1)
             OVRDBF     FILE(WRKREGL5) MBR(&MBR1)

 START2:     CALL       PGM(STC706) PARM(&INNBR &TCHR# &LUNIT &ETYPE +
                          &LSDTE &LEDTE &FTIME &RMK &CMDKEA &EFRYM)

             IF        (&CMDKEA *EQ 'KA') DO
             CALL       PGM(ZAPMBR) PARM('WRKREGL1' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKREGL5' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKREG' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKTMLL1' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKTML' &MBR)
             DLTOVR     FILE(WRKTML)
             DLTOVR     FILE(WRKREG)
             GOTO       CMDLBL(START1)
             ENDDO

 START3:     CALL       PGM(STC713) PARM(&INNBR &TCHR# &LUNIT &ETYPE +
                          &LSDTE &LEDTE &FTIME &RMK &CMDKEB)

             IF         (&CMDKEB *EQ 'KA') DO
                        GOTO START2
             ENDDO

             CALL       PGM(STC711) PARM(&INNBR &TCHR# &LUNIT &ETYPE +
                          &LSDTE &LEDTE &FTIME &EFRYM &RMK &CMDKEC)

             IF         (&CMDKEC *EQ 'KA') DO
                        GOTO START3
             ENDDO

             CALL       PGM(STC712) PARM(&INNBR &TCHR# &LUNIT &ETYPE +
                          &LSDTE &LEDTE &FTIME &RMK &EFRYM)

 CLEARF:     CALL       PGM(ZAPMBR) PARM('WRKREGL1' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKREGL5' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKREG' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKTMLL1' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKTML' &MBR)
             DLTOVR     FILE(WRKTML)
             DLTOVR     FILE(WRKREG)

 END:        ENDPGM
