     /************************************************************* +
        PROGRAM NAME: STC827CL                                      +
        WRITTEN ON  : 20 Apr 2017                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for STC827-Payment statement generate date +
     /**************************************************************/
             PGM
             DCL        VAR(&MTPYM) TYPE(*DEC) LEN(6 0) VALUE(999999)
/*                                                                   */
/*===================================================================*/

             CALL       PGM(STC827) PARM(&MTPYM)

 END:        ENDPGM
