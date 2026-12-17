     /************************************************************* +
        PROGRAM NAME: SPM868CL                                      +
        WRITTEN ON  : 07 Jun 2005                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM868                                 +
     /**************************************************************/
             PGM

             DCL        VAR(&DN#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1) VALUE('I')

             CALL       PGM(SPM868) PARM(&DN# &FLAG)

             ENDPGM
