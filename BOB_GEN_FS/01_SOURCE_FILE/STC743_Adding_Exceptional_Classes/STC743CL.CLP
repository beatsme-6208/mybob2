/*===================================================================*/
/* Date    Name     Description                                      */
/* 140714  TAYLH    Add Seq#, for update only rec pending hrs        */
/*===================================================================*/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&KEY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('STC743')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&CLS#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TCHR#) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&MAPP#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&SEQ#)  TYPE(*DEC) LEN(3 0)
             DCL        VAR(&YM)    TYPE(*DEC) LEN(6 0)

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

 SCR1:       CALL       PGM(STC743) PARM(&INNBR &CLS# &TCHR# &MAPP# +
                        &YM  &KEY)

             IF         COND(&KEY *EQ 'KA') THEN(GOTO CMDLBL(END))

             CALL       PGM(STC744) PARM(&INNBR &CLS# &TCHR# &MAPP# +
                        &SEQ# &YM &KEY1)

 /***        IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(SCR1))**/

 /***          To update total hours in STCAPL                     ***/
 /***        CALL       PGM(*TC745) PARM(&INNBR &MAPP# &SEQ#)      ***/

 END:        ENDPGM
