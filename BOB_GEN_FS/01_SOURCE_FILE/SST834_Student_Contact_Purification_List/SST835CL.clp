/*===================================================================*/
             PGM        PARM(&INNBRC &STRC &CLASSC &TCHC)

             DCL        VAR(&STR#) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&STRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&CLASS) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CLASSC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TCH#) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&TCHC) TYPE(*CHAR) LEN(5)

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
             CHGVAR     VAR(&CLASS) VALUE(&CLASSC)
             CHGVAR     VAR(&TCH#) VALUE(&TCHC)

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKREG' &MBR)

             OVRDBF     FILE(WRKREG) MBR(&MBR)

             CALL       PGM(SST835) PARM(&INNBR &STR# &CLASS &TCH#)

             CALL       PGM(ADDLFMBR) PARM('WRKREGL1' 'WRKREG' &MBR)
             OVRDBF     FILE(WRKREGL1) MBR(&MBR)
             CALL       PGM(SST836)

             CALL       PGM(ADDLFMBR) PARM('WRKREGL2' 'WRKREG' &MBR)
             OVRDBF     FILE(WRKREGL2) MBR(&MBR)
             CALL       PGM(SST837)

             DLTOVR     FILE(WRKREG)

             CALL       PGM(ZAPMBR) PARM('WRKREGL1' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKREGL2' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKREG' &MBR)


 END:        ENDPGM
