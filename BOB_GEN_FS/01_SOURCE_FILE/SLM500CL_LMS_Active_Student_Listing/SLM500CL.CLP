     /************************************************************* +
        PROGRAM NAME: SLM500CL                                      +
        WRITTEN ON  :  4 Aug 2025                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SLM500                                 +
     /**************************************************************/

             DCL        VAR(&CMDKY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&RYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&RYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YNC)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SLM500')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)

/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO +
                          CMDLBL(END))
/*                                                                   */
/*===================================================================*/


             CALL       PGM(SLM500) PARM(&RYM &YNC &CMDKY +
                          &XRUNDT &XRUNTM )

             IF         COND(&CMDKY = 'KA') THEN(DO)
             GOTO       END
             ENDDO


    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&RYMC)  VALUE(&RYM)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SLM501JQ) PARM(&RYMC &YNC)) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'LMS_ActLst'

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SLM501JQ) PARM(&RYMC &YNC)) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('LMS_ActLst')

 END:        ENDPGM
