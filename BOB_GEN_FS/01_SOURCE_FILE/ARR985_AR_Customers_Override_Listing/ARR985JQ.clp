/*********************************************************************/
/** Modified On  : 28/07/2026                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to add customer status option                    **/
/*********************************************************************/
/** START:      PGM        PARM(&FRDTC &TODTC &TYP &MBR) **/
/** START:      PGM        PARM(&FRDTC &TODTC &TYP &LMTYN &MBR) **/
 START:      PGM        PARM(&FRDTC &TODTC &TYP &LMTYN &STSSEL &MBR)

             DCL        VAR(&TYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FRDT)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODT)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(200)
             DCL        VAR(&LMTYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STSSEL) TYPE(*CHAR) LEN(1)

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBRX) TYPE(*CHAR) LEN(8)

             CHGVAR     VAR(&FRDT) VALUE(&FRDTC)
             CHGVAR     VAR(&TODT) VALUE(&TODTC)

             CALL       PGM(MBRGET) PARM(&MBRX)
             CALL       PGM(ADDMBR) PARM('WRKCRL' &MBRX)
             OVRDBF     FILE(WRKCRL) MBR(&MBRX)
             CALL       PGM(ADDMBR) PARM('WRKCR1' &MBRX)
             OVRDBF     FILE(WRKCR1) MBR(&MBRX)

             OVRDBF     FILE(WRKXXX) MBR(&MBR)
             OVRDBF     FILE(WRKCUS) MBR(&MBR)

             CALL       PGM(ARR986) PARM(&FRDT &TODT)
/***         CALL       PGM(ARR988) PARM(&FRDT &TODT &TYP) ***/
/***         CALL       PGM(ARR988) PARM(&FRDT &TODT &TYP &LMTYN) ***/
             OVRPRTF    FILE(ARR988RP) DUPLEX(*YES)
             OVRPRTF    FILE(ARR988R2) DUPLEX(*YES)
             CALL       PGM(ARR988) PARM(&FRDT &TODT &TYP &LMTYN +
                          &STSSEL)

             DLTOVR     FILE(WRKXXX)
             DLTOVR     FILE(WRKCUS)
             DLTOVR     FILE(WRKCRL)
             DLTOVR     FILE(WRKCR1)
             CALL       PGM(ZAPMBR) PARM('WRKXXX' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKCUS' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKCRL' &MBRX)
             CALL       PGM(ZAPMBR) PARM('WRKCR1' &MBRX)

             ENDPGM
