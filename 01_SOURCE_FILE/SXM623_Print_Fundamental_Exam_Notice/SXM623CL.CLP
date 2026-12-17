/*===================================================================*/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SXM623')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             DCL        VAR(&STRNO) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&PERIOD) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EXMDTE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&EXMNO) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&GRDNO) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&RPTIME) TYPE(*DEC) LEN(2 0)

             DCL        VAR(&CSTRNO) TYPE(*CHAR) LEN(3)
             DCL        VAR(&CPERIO) TYPE(*CHAR) LEN(6)
             DCL        VAR(&CEXMDT) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CEXMNO) TYPE(*CHAR) LEN(6)
             DCL        VAR(&CGRDNO) TYPE(*CHAR) LEN(6)
             DCL        VAR(&CRPTIM) TYPE(*CHAR) LEN(2)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)

             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)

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

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKEXM' &MBR)
             OVRDBF     FILE(WRKEXM) MBR(&MBR)

             CALL       PGM(SXM623) PARM(&INNBR &STRNO &PERIOD +
                          &EXMDTE &EXMNO &GRDNO &RPTIME &KEY1)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
   /*Submit batch job */

             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)
             CHGVAR     VAR(&CSTRNO) VALUE(&STRNO)
             CHGVAR     VAR(&CPERIO) VALUE(&PERIOD)
             CHGVAR     VAR(&CEXMDT) VALUE(&EXMDTE)
             CHGVAR     VAR(&CEXMNO) VALUE(&EXMNO)
             CHGVAR     VAR(&CGRDNO) VALUE(&GRDNO)
             CHGVAR     VAR(&CRPTIM) VALUE(&RPTIME)

             SBMJOB     CMD(CALL PGM(SXM618JQ) PARM(&INNBRC +
                          &CSTRNO &CPERIO &CEXMDT &CEXMNO &CGRDNO +
                          &CRPTIM &MBR))

             CALL       PGM(MSGJOBQ) PARM('SXM618JQ')


   /** END:  DLTOVR     FILE(WRKEXM)                         **/
   /***      CALL       PGM(ZAPMBR) PARM('WRKEXM' &MBR)      **/
   END:
             ENDPGM
