/*===================================================================*/
             PGM        PARM(&EXMC &YMC &FIDC)

             DCL        VAR(&EXMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&YMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&FIDC) TYPE(*CHAR) LEN(3)

/*                                                                   */
             OVRPRTF    FILE(SXM651RP) PAGESIZE(*N 240) CPI(15)
             OVRPRTF    FILE(SXM651R2) PAGESIZE(*N 132) CPI(10)
/*                                                                   */
             CALL PGM(SXM651) PARM(&EXMC &YMC &FIDC)
/*                                                                   */
 END:        ENDPGM
