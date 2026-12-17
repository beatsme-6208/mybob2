/*===================================================================*/
             PGM        PARM(&INNBRC &STRC &TCHC &IUB#C)

             DCL        VAR(&STR#) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&STRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&TCH#) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&TCHC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&IUB#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&IUB#C) TYPE(*CHAR) LEN(8)

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR2) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST523')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&INNBR) VALUE(&INNBRC)

             CHGVAR     VAR(&STR#) VALUE(&STRC)
             CHGVAR     VAR(&TCH#) VALUE(&TCHC)
             CHGVAR     VAR(&IUB#) VALUE(&IUB#C)

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKREG' &MBR)

             OVRDBF     FILE(WRKREG) MBR(&MBR)
  /*Retrieve records*/
             CALL       PGM(SST931) PARM(&INNBR &STR# &TCH#)

             CALL       PGM(ADDLFMBR) PARM('WRKREGL3' 'WRKREG' &MBR)
             OVRDBF     FILE(WRKREGL3) MBR(&MBR)

             IF         COND(&IUB# *EQ 0) THEN(DO)
             CALL       PGM(SST932) PARM(&INNBR &STR# &TCH#)
             ENDDO
             IF         COND(&IUB# *NE 0) THEN(DO)
             CALL       PGM(SST935) PARM(&INNBR &STR# &TCH# &IUB#)
             ENDDO

             DLTOVR     FILE(WRKREG)

             CALL       PGM(ZAPMBR) PARM('WRKREGL3' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKREG' &MBR)

 END:        ENDPGM
