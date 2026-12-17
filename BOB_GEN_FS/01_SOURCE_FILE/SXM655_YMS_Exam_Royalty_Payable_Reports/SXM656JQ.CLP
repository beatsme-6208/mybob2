/*===================================================================*/
             PGM        PARM(&EXMC &YMC &FIDC)

             DCL        VAR(&EXMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&YMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&FIDC) TYPE(*CHAR) LEN(3)

             OVRPRTF    FILE(SXM656RP) PAGESIZE(*N 240) CPI(15)
             OVRPRTF    FILE(SXM656R2) PAGESIZE(*N 240) CPI(15)
/*                                                                   */
             CALL       PGM(SXM656) PARM(&EXMC &YMC &FIDC)
/*                                                                   */
 END:        ENDPGM
