/*  Date     Name     Description                                    */
/* 230312    TAYLH    Create SGM672CL                                */
/*===================================================================*/
             PGM
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(1) VALUE(Y)
             DCL        VAR(&CTL#) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40) VALUE(' +
                          Course Product IU Maintenance         ')
             DCL        VAR(&USRGRP) TYPE(*CHAR) LEN(3) VALUE('EDU')
             DCL        VAR(&USRJDA) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&USR400) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MINLVL) TYPE(*CHAR) LEN(1) VALUE('C')
             DCL        VAR(&USRLVL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&ABORT) TYPE(*CHAR) LEN(2)

  /*  Get User Number and validate.                        */
             RTVJOBA    USER(&USR400)
             CALL       PGM(GETUSR) PARM(&USRGRP &USR400 &MINLVL +
                          &USRJDA &USRLVL &TITLE &ABORT)
             IF         COND(&ABORT *EQ 'NO') THEN(GOTO CMDLBL(END1))

             CALL       PGM(SGM672)

 END1:       ENDPGM
