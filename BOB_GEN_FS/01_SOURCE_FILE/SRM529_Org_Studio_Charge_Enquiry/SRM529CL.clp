 /********************************************************************/
 /*****  PROGRAM NAME :  SRM529CL                                *****/
 /*****  DESCRIPTION  :  CLP to Org Studio Booking Charge        *****/
 /*****  DATE WRITTEN :  11st Apr 2024                           *****/
 /*****  WRITTEN BY   :  TAYLH                                   *****/
 /********************************************************************/
             PGM

             DCL        VAR(&CHRG#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SRM529')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&STR#)   TYPE(*DEC) LEN(3 0)


/*===================================================================*/
/*  Retrieve User ID                                                 */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
 /*==================================================================*/
 /*  PROMPT THE USER FOR REPORT SELECTIONS                           */
 /*==================================================================*/

             CALL       PGM(SRM529) PARM(&INNBR &CHRG# &STR#)

END:         ENDPGM
