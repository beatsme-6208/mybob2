/*===================================================================*/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&IUTRX#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST929')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&BCH#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STRNO) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&IU#) TYPE(*DEC) LEN(9 0)
             DCL        VAR(&CRSUNT) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CRS#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CRSU#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TCH#) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&CMDKEY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)

/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*===================================================================*/
/*   Business Table                                                  */
/*===================================================================*/
 START:      CALL       PGM(SST929) PARM(&INNBR &IUTRX# &CMDKEY)

             IF         COND(&CMDKEY *EQ 'KA') THEN(GOTO CMDLBL(END))

             CALL       PGM(SST928) PARM(&INNBR &IUTRX#)

 END:        ENDPGM
