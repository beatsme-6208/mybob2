/*===================================================================*/
             PGM

             DCL        VAR(&OUTSTR) TYPE(*DEC) LEN(3)
             DCL        VAR(&PHONE) TYPE(*CHAR) LEN(20)
             DCL        VAR(&STRNM) TYPE(*CHAR) LEN(8)
/*                                                                   */

             CALL       PGM(SST903) PARM(&OUTSTR &PHONE &STRNM)

 END:        ENDPGM
