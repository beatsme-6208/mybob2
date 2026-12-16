 /********************************************************************/
 /*****  PROGRAM NAME :  SST614CL                                *****/
 /*****  DESCRIPTION  :  Print Student Special Discount Details  *****/
 /*****  DATE WRITTEN :  02/10/2001                              *****/
 /*****  WRITTEN BY   :  Janice Tay                              *****/
 /********************************************************************/
 /*****  AMENDMENT    :                                          *****/
 /*****  DATE   NAME   DESCRIPTION                               *****/
 /***** 040105  TAYLH  Chg report layout & add param XCDE        *****/
 /*****                add rep opt from 2 to 4                   *****/
 /***** 260805  TAYLH  Chg call SST615 to Call SST615CL          *****/
 /********************************************************************/
             PGM

             DCL        VAR(&INNBR)  TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&ASUSR)  TYPE(*CHAR) LEN(10)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&PRGNM)  TYPE(*CHAR) LEN(8) VALUE('SST614')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&XCMDKY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&XCDE)   TYPE(*DEC) LEN(2 0)
             DCL        VAR(&ZCDE)   TYPE(*CHAR) LEN(2)
             DCL        VAR(&XUSRG)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&XSTS)   TYPE(*CHAR) LEN(1)
             DCL        VAR(&XOPTN)  TYPE(*DEC)  LEN(1 0)
             DCL        VAR(&ZOPTN)  TYPE(*CHAR) LEN(1)


             DCL        VAR(&PGMNAM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&QUE) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBD) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)


             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/

             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO +
                          CMDLBL(END))


 /*==================================================================*/
 /*  PROMPT THE USER FOR REPORT SELECTIONS                           */
 /*==================================================================*/

             CHGVAR     VAR(&XCMDKY) VALUE('  ')
             CALL       PGM(SST614) PARM(&INNBR &XCMDKY &XCDE &XUSRG +
                        &XSTS &XOPTN)

             IF         COND(&XCMDKY *EQ 'KA') THEN(GOTO CMDLBL(END))
             CHGVAR     VAR(&ZOPTN)  VALUE(&XOPTN)
             CHGVAR     VAR(&ZCDE)   VALUE(&XCDE)

             CALL       PGM(GETQJ) PARM(&QUE &JOBD &JOBQ &PGMNAM)
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)


             SBMJOB     CMD(CALL PGM(SST615CL) PARM(&XUSRG &ZCDE +
                          &XSTS &ZOPTN)) JOB(SST615) JOBD(&JOBD) +
                          JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SST615RP')

END:         ENDPGM
