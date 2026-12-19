/************************************************************/
/* Program Name: INV917CL                                   */
/* Written on  : 05/04/2000                                 */
/* Programmer  : Bin Abdullah                               */
/* Yamaha Req  :                                            */
/* Notes       : CL to generate income report for POS.      */
/************************************************************/
             PGM
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&INCTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DTDFR) TYPE(*CHAR) LEN(7)
             DCL        VAR(&DTDTO) TYPE(*CHAR) LEN(7)
             DCL        VAR(&NDTDFR) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&NDTDTO) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&LOCSL) TYPE(*CHAR) LEN(3)
             DCL        VAR(&MISCSL) TYPE(*CHAR) LEN(3)
             DCL        VAR(&SUMMRY) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DETAIL) TYPE(*CHAR) LEN(1)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CALL       MBRGET &MBR
             CALL       ADDMBR ('WRKSET' &MBR)
             CALL       ADDMBR ('WRKDLC' &MBR)
             OVRDBF     FILE(WRKSET) MBR(&MBR)
             OVRDBF     FILE(WRKDLC) MBR(&MBR)

/* prompt for selection screen */

             CALL       PGM(INV917) PARM(&INCTYP &NDTDFR &NDTDTO +
                          &LOCSL &MISCSL &SUMMRY &DETAIL &CANCOD)
/* del workfile if KA is activated */

             IF         COND(&CANCOD *EQ 'KA') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKSET' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKDLC' &MBR)
             GOTO       END
             ENDDO

/* call JQ for report */

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&DTDFR) VALUE(&NDTDFR)
             CHGVAR     VAR(&DTDTO) VALUE(&NDTDTO)
             SBMJOB     CMD(CALL PGM(INV917JQ) PARM(&INCTYP &DTDFR +
                          &DTDTO &SUMMRY &DETAIL &MBR)) JOBQ(&RUNQ)
             CALL MSGJOBQ 'MISC_INCOME'
/*           CALL       PGM(INV917JQ) PARM(&INCTYP &DTDFR +
                          &DTDTO &SUMMRY &DETAIL &MBR) */

/* end of CL */
 END:        ENDPGM

