     /************************************************************* +
        PROGRAM NAME: STC673CL                                      +
        WRITTEN ON  : 16 Aug 2007                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for STC673                                 +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&ASYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&ASYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&JNTDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&JNTDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TRMDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TRMDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MSTR)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBSE)  TYPE(*CHAR) LEN(1)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('STC673')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCD2) TYPE(*CHAR) LEN(2)

/*===================================================================*/
/*  Check user program access authority                              */
/*===================================================================*/

             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCD2 &STRNUM &SPELVL)
             IF         COND(&CANCD2 *NE 'OK') THEN(GOTO +
                          CMDLBL(END))

/*===================================================================*/
/*  Start of program                                                 */
/*===================================================================*/
             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDPT'  &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC'  &MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)

             CALL       PGM(STC673)  PARM(&ASYM &MSTR &MBSE  +
                        &JNTDT &TRMDT &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             GOTO       END1
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             DLTOVR     FILE(*ALL)
             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)


             CHGVAR     VAR(&ASYMC)   VALUE(&ASYM)
             CHGVAR     VAR(&JNTDTC)  VALUE(&JNTDT)
             CHGVAR     VAR(&TRMDTC)  VALUE(&TRMDT)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(STC674JQ) PARM(&ASYMC &JNTDTC  +
                        &TRMDTC &MSTR &MBSE &MBR1))  +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'STC674JQ  '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(STC674JQ) PARM(&ASYMC &JNTDTC +
                        &TRMDTC &MSTR  &MBSE &MBR1))  JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('STC674JQ  ')
             GOTO       CMDLBL(END)

END1:        CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
END:         ENDPGM
