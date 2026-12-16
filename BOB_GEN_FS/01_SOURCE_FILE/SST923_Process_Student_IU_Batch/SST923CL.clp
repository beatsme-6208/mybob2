/*===================================================================*/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST923')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&BATCH) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&RTIME) TYPE(*DEC) LEN(2 0)

             DCL        VAR(&CMDKEY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&STR#) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&CIUB#) TYPE(*DEC) LEN(8 0)

/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Business Table                                                  */
/*===================================================================*/

             CALL       PGM(SST923) PARM(&INNBR &CIUB# &CMDKEY)

             IF         COND(&CMDKEY *NE 'KG') THEN(GOTO CMDLBL(END))

/*Print Processed Detail Listing */

             CALL       PGM(SST917) PARM(&CIUB#)

/*CUT STOCK PROCESSING*/
             CALL       PGM(DEL554CL) PARM(&CIUB#)

 END:        ENDPGM
