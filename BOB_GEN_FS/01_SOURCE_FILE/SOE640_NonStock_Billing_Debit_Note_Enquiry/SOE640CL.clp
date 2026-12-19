/************************************************************/
/******                                                 *****/
/****** Program Name : SOE640CL                         *****/
/****** Written By   : Tee Chong Hong                   *****/
/****** Date Written : 26 April 2005                    *****/
/******                Foreign Shipping Invoice Enquiry *****/
/************************************************************/
             PGM
             DCL        &CANCOD *CHAR 2
             DCL        &CMD    *CHAR 2

             DCL        &SINV#     *DEC (8 0)
             DCL        &PI#       *DEC (8 0)

             DCL        VAR(&USRGRP) TYPE(*CHAR) LEN(3) VALUE('PRX')
             DCL        VAR(&USRJDA) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&USR400) TYPE(*CHAR) LEN(10)
             DCL        VAR(&USRJDA) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&MINLVL) TYPE(*CHAR) LEN(1) VALUE('C')
             DCL        VAR(&USRLVL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40) VALUE('  +
                          Foreign SP/PI Enquiry   ')

/*           RTVJOBA    USER(&USR400)*/
/*           CALL       PGM(GETUSR) PARM(&USRGRP &USR400 &MINLVL +
                          &USRJDA &USRLVL &TITLE &CANCOD)*/
/*           IF         COND(&CANCOD *EQ 'NO') THEN(GOTO CMDLBL(END))*/

             CALL       PGM(SOE640) PARM(&SINV# &PI# &CMD)


 END:        ENDPGM
