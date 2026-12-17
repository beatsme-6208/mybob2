     /************************************************************* +
        PROGRAM NAME: SGM632C2                                      +
        WRITTEN ON  :  2 May 2017                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM632-Enrolement Generation Date      +
     /**************************************************************/
     /* Date     Name      Description                             */
     /* 020517   TAYLH     Change item YM to 999999 - for Enq only */
     /**************************************************************/
             PGM
             DCL        VAR(&PBPGM) TYPE(*CHAR) LEN(8) VALUE('SEN500')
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

/**          CALL       PGM(GETDAT) PARM(&DATE06)                    */
/**          CALL       PGM(DATCHG) PARM(&DATE06 'DMY' 'DMY' &DATE6 +
                          &CEN)                                      */
/**          CALL       PGM(DAT505) PARM(&CEN &DATE6 &DATE8)         */
/**          CALL       PGM(DAT507) PARM(&DATE8 'DMY' 'YMD' &DATE08) */
/**          CHGVAR     VAR(&PBIYM) VALUE(&DATE08 / 100)             */

             CALL       PGM(SGM632) PARM(&PBPGM &PBIYM &PBDAY)

 END:        ENDPGM
