/*===================================================================*/
             PGM

             DCL        VAR(&YTNUMB) TYPE(*DEC) LEN(8) VALUE(99999999)
             DCL        VAR(&YTTYPE) TYPE(*CHAR) LEN(1)
             DCL        VAR(&YPGTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&YPGYMN) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YPGCDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&YPGCTI) TYPE(*DEC) LEN(6 0)

             CALL       PGM(SPM752) PARM(&YTNUMB &YTTYPE &YPGTYP +
                          &YPGYMN &YPGCDT &YPGCTI)

 END:        ENDPGM
