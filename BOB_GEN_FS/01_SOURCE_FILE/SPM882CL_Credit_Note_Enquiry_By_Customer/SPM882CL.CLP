     /************************************************************* +
        PROGRAM NAME: SPM882CL                                      +
        WRITTEN ON  : 01 Jul 2005                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM882                                 +
     /**************************************************************/
             PGM
             DCL        VAR(&CSM#) TYPE(*DEC) LEN(9 0)
             CALL       PGM(SPM882) PARM(&CSM#)
             ENDPGM
