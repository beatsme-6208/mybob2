     /************************************************************* +
        PROGRAM NAME: SXM561JQ                                      +
        WRITTEN ON  : 25 AUG 2003                                   +
        PROGRAMMER  : TEECH                                         +
        NOTES       : TO Submit Report printing in batch mode       +
     /**************************************************************/
 START:      PGM        PARM(&INNBRC &STRC &EXMC &PERC &TCHRC &TTYPE +
                          &ENERC &RTYPE)


             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&EXMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&PERC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TCHRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&TTYPE) TYPE(*CHAR) LEN(1)
             DCL        VAR(&ENERC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&RTYPE) TYPE(*CHAR) LEN(1)

             DCL        VAR(&MBR)   TYPE(*CHAR) LEN(8)

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKEAN' &MBR)
             OVRDBF     FILE(WRKEAN) MBR(&MBR)
             CALL       PGM(ADDLFMBR) PARM('WRKEANL1' 'WRKEAN' &MBR)
             OVRDBF     FILE(WRKEANL1) MBR(&MBR)
             CALL       PGM(ADDLFMBR) PARM('WRKEANL2' 'WRKEAN' &MBR)
             OVRDBF     FILE(WRKEANL2) MBR(&MBR)
             CALL       PGM(ADDLFMBR) PARM('WRKEANL3' 'WRKEAN' &MBR)
             OVRDBF     FILE(WRKEANL3) MBR(&MBR)


             IF         COND(&RTYPE *EQ '1') THEN(DO)
             CALL       PGM(SXM562) PARM(&INNBRC &STRC &EXMC &PERC +
                          &TCHRC &TTYPE &ENERC)
             ENDDO

             IF         COND(&RTYPE  *EQ '2') THEN(DO)

             CALL       PGM(SXM569) PARM(&INNBRC &STRC &EXMC &PERC +
                          &TCHRC &TTYPE &ENERC)
             ENDDO

             IF         COND(&RTYPE *EQ '3') THEN(DO)
             CALL       PGM(SXM573) PARM(&INNBRC &STRC &EXMC &PERC +
                          &TCHRC &TTYPE &ENERC)
             ENDDO

             IF         COND(&RTYPE *EQ '4') THEN(DO)
             CALL       PGM(SXM570) PARM(&INNBRC &STRC &EXMC &PERC +
                          &TCHRC &TTYPE &ENERC)
             ENDDO

             CALL       PGM(ZAPMBR) PARM('WRKEANL1' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKEANL2' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKEANL3' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKEAN  ' &MBR)
  END:       DLTOVR     FILE(*ALL)
             ENDPGM
