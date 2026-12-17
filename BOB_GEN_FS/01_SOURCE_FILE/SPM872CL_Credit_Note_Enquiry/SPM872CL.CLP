     /************************************************************* +
        PROGRAM NAME: SPM872CL                                      +
        WRITTEN ON  : 14 Jun 2005                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM872                                 +
     /**************************************************************/
             PGM

             DCL        VAR(&CN#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1) VALUE('I')

             CALL       PGM(SPM872) PARM(&CN# &FLAG)

             ENDPGM
