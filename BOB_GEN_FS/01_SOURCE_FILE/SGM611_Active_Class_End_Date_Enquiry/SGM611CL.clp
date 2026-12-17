/* Date       Name       Description                                 */
/* 10/11/08   TAYLH  Add mtd flg, if call by cl program allow mtd    */
/*===================================================================*/
             PGM

             DCL        VAR(&INNBR)  TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&CLNUM)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ASUSR)  TYPE(*CHAR) LEN(10)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&PRGNM)  TYPE(*CHAR) LEN(8) VALUE('SGM611')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&MTDFLG) TYPE(*CHAR) LEN(1) VALUE('Y')

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)

/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/

             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO +
                          CMDLBL(ENDALL))

/*                                                                   */
/*===================================================================*/
/*   Class End Date Enquiry                                          */
/*===================================================================*/
/*                                                                   */
/* Add work file WRKSST since program may call SGM600 and it required*/
/* WRKSST as work file.                                              */
/*                                                                   */
             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSST' &MBR1)
             OVRDBF     FILE(WRKSST) MBR(&MBR1)
/*                                                                   */
/****        CALL       PGM(SGM611) PARM(&INNBR &STRNUM)            **/
             CALL       PGM(SGM611) PARM(&INNBR &STRNUM &MTDFLG)
/*                                                                   */
/* Clear work file and return    */
             DLTOVR     FILE(WRKSST)
             CALL       ZAPMBR ('WRKSST' &MBR1)

 ENDALL:     ENDPGM
