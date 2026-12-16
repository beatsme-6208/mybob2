     /************************************************************* +
        PROGRAM NAME: SGM632C3                                      +
        WRITTEN ON  :  2 May 2017                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM632-SMS Payment Due Date Reminder   +
     /**************************************************************/
             PGM
             DCL        VAR(&PBPGM) TYPE(*CHAR) LEN(8) VALUE('SST979')
             DCL        VAR(&PBIYM) TYPE(*DEC) LEN(6 0) VALUE(999999)
             DCL        VAR(&PBDAY) TYPE(*DEC) LEN(2 0)
/*                                                                   */
             DCL        VAR(&DATE06) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&DATE6)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CEN)    TYPE(*DEC) LEN(1 0)
             DCL        VAR(&DATE8)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&DATE08) TYPE(*DEC) LEN(8 0)
/*                                                                   */
/*===================================================================*/

             CALL       PGM(SGM632) PARM(&PBPGM &PBIYM &PBDAY)

 END:        ENDPGM
