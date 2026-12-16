/*===================================================================*/
             PGM

             DCL        VAR(&YTNUMB) TYPE(*DEC) LEN(8 0) VALUE(0)
             DCL        VAR(&YWBNUM) TYPE(*DEC) LEN(8 0) VALUE(0)
             DCL        VAR(&YSRC) TYPE(*DEC) LEN(2 0) VALUE(0)
             DCL        VAR(&YFLG) TYPE(*CHAR) LEN(1) VALUE(' ')
             DCL        VAR(&YSTS) TYPE(*CHAR) LEN(1) VALUE(' ')

             CALL       PGM(SPM756) PARM(&YTNUMB &YWBNUM &YSRC &YFLG +
                          &YSTS)

 END:        ENDPGM
