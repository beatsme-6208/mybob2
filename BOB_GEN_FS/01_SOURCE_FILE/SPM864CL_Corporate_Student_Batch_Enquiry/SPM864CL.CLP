     /************************************************************* +
        PROGRAM NAME: SPM864CL                                      +
        WRITTEN ON  : 31 May 2005                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM864                                 +
     /**************************************************************/
             PGM

             DCL        VAR(&BATCH#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1) VALUE('I')

             CALL       PGM(SPM864) PARM(&BATCH# &FLAG)

             ENDPGM
