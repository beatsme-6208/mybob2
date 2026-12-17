/*===================================================================*/
/*                                                                   */
             PGM
             DCL        VAR(&CMDKEY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&POSCDE) TYPE(*CHAR) LEN(6)
             DCL        VAR(&ADD1) TYPE(*CHAR) LEN(40)
             DCL        VAR(&ADD2) TYPE(*CHAR) LEN(40)
             DCL        VAR(&ADD3) TYPE(*CHAR) LEN(40)
             DCL        VAR(&A1) TYPE(*CHAR) LEN(30)
             DCL        VAR(&A2) TYPE(*CHAR) LEN(30)
             DCL        VAR(&A3) TYPE(*CHAR) LEN(29)
             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             CALL       PGM(MKT686) PARM(&POSCDE &ADD1 &ADD2 &ADD3 +
                          &CMDKEY &A1 &A2 &A3 &FLAG)

             ENDPGM
