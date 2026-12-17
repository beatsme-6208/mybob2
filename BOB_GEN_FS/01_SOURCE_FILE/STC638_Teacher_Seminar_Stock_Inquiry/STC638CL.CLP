             PGM
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(1) VALUE(Y)
             DCL        VAR(&CTL#) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&INQ) TYPE(*CHAR) LEN(1) VALUE('N')

             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40) +
                          VALUE('           Create +
                          Seminar              ')
             DCL        VAR(&USRGRP) TYPE(*CHAR) LEN(3) VALUE('EDU')
             DCL        VAR(&USRJDA) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&USR400) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MINLVL) TYPE(*CHAR) LEN(1) VALUE('C')
             DCL        VAR(&USRLVL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&ABORT) TYPE(*CHAR) LEN(2)
             DCL        VAR(&SEM#) TYPE(*DEC) LEN(9 0) VALUE(0)

  /*  Get User Number and validate.                        */
             RTVJOBA    USER(&USR400)
 /*          CALL       PGM(GETUSR) PARM(&USRGRP &USR400 &MINLVL +
                          &USRJDA &USRLVL &TITLE &ABORT)    +
             IF         COND(&ABORT *EQ 'NO') THEN(GOTO CMDLBL(END1))*/

             CALL       PGM(STC638) PARM(&SEM# &INQ)

 END1:       ENDPGM
