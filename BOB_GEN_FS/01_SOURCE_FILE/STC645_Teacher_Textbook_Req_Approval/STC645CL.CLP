             PGM
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40) VALUE(' +
                          Teacher Textbook Requisition Approval  ')
             DCL        VAR(&USRGRP) TYPE(*CHAR) LEN(3) VALUE('SLP')
             DCL        VAR(&USRJDA) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&USR400) TYPE(*CHAR) LEN(10)
             DCL        VAR(&USRJDA) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&MINLVL) TYPE(*CHAR) LEN(1) VALUE('M')
             DCL        VAR(&USRLVL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

  /*  Get User Number and validate.                        */
             RTVJOBA    USER(&USR400)
             CALL       PGM(GETUSR) PARM(&USRGRP &USR400 &MINLVL +
                          &USRJDA &USRLVL &TITLE &CANCOD)
             IF         COND(&CANCOD *EQ 'NO') THEN(GOTO CMDLBL(END))

             CALL       PGM(STC645) PARM(&USRJDA)

 END:        ENDPGM
