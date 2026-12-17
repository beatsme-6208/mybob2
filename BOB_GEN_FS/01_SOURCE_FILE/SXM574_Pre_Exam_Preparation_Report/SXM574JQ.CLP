     /************************************************************* +
        PROGRAM NAME: SXM574JQ                                      +
        WRITTEN ON  : 05 SEP 2003                                   +
        PROGRAMMER  : TEECH                                         +
        NOTES       : TO Submit Report printing in batch mode       +
     /**************************************************************/
 START:      PGM        PARM(&INNBRC &STRC &PERC &EXMC &RTYPE)


             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&EXMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&PERC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&RTYPE) TYPE(*CHAR) LEN(1)

             DCL        VAR(&MBR)   TYPE(*CHAR) LEN(8)

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKEAN' &MBR)
             OVRDBF     FILE(WRKEAN) MBR(&MBR)


             IF         COND(&RTYPE *EQ '1') THEN(DO)
             CALL       PGM(ADDLFMBR) PARM('WRKEANL3' 'WRKEAN' &MBR)
             OVRDBF     FILE(WRKEANL3) MBR(&MBR)
             CALL       PGM(SXM575) PARM(&STRC &PERC +
                          &EXMC)
             CALL       PGM(ZAPMBR) PARM('WRKEANL3' &MBR)

             ENDDO

             IF         COND(&RTYPE *EQ '2') THEN(DO)
             CALL       PGM(ADDLFMBR) PARM('WRKEANL4' 'WRKEAN' &MBR)
             OVRDBF     FILE(WRKEANL4) MBR(&MBR)
             CALL       PGM(SXM576) PARM(&STRC &PERC +
                          &EXMC)
             CALL       PGM(ZAPMBR) PARM('WRKEANL4' &MBR)

             ENDDO

             IF         COND(&RTYPE *EQ '3') THEN(DO)
             CALL       PGM(ADDLFMBR) PARM('WRKEANL3' 'WRKEAN' &MBR)
             OVRDBF     FILE(WRKEANL3) MBR(&MBR)
             CALL       PGM(SXM575) PARM(&STRC &PERC +
                          &EXMC)
             CALL       PGM(ZAPMBR) PARM('WRKEANL3' &MBR)

             CALL       PGM(ADDLFMBR) PARM('WRKEANL4' 'WRKEAN' &MBR)
             OVRDBF     FILE(WRKEANL4) MBR(&MBR)
             CALL       PGM(SXM576) PARM(&STRC &PERC +
                          &EXMC)
             CALL       PGM(ZAPMBR) PARM('WRKEANL4' &MBR)

             ENDDO


             CALL       PGM(ZAPMBR) PARM('WRKEAN  ' &MBR)
  END:       DLTOVR     FILE(*ALL)
             ENDPGM
