     /************************************************************* +
        PROGRAM NAME: SXM512JQ                                      +
        WRITTEN ON  : 27 Aug 2003                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       :                                               +
     /**************************************************************/
 START:      PGM        PARM(&WXESTS &WXECDTC &MBR1)

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&WXESTS) TYPE(*CHAR) LEN(1)
             DCL        VAR(&WXECDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&WXECDTC) TYPE(*CHAR) LEN(8)

             OVRDBF     FILE(WRKDPT) MBR(&MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)

             CHGVAR     VAR(&WXECDT) VALUE(&WXECDTC)

             CALL       PGM(SXM512) PARM(&WXESTS &WXECDT)

             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
