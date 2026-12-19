     /************************************************************* +
        PROGRAM NAME: ARR985CL                                      +
        WRITTEN ON  : 08 Mar 2011                                   +
        PROGRAMMER  : Tee Chong Hong                                +
        Description : AR Customer Credit Limit Override Listing     **/
/*********************************************************************/
/** Modified On  : 20/04/2015                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to add without credit limit                      **/
/*********************************************************************/
/** Modified On  : 28/07/2026                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to add customer status option                    **/
/*********************************************************************/
             PGM
             DCL        &CANCOD *CHAR 2

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&FRDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&LMTYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STSSEL) TYPE(*CHAR) LEN(1)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKXXX' &MBR)
             OVRDBF     FILE(WRKXXX) MBR(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKCUS' &MBR)
             OVRDBF     FILE(WRKCUS) MBR(&MBR)

/***         CALL       PGM(ARR985) PARM(&FRDT &TODT &TYP &XRUNDT +
                        &XRUNTM  &CANCOD) **/
/***         CALL       PGM(ARR985) PARM(&FRDT &TODT &TYP &LMTYN +
                          &XRUNDT &XRUNTM &CANCOD) ***/
             CALL       PGM(ARR985) PARM(&FRDT &TODT &TYP &LMTYN +
                          &STSSEL &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'KA') THEN(DO)
             DLTOVR     FILE(WRKXXX)
             CALL       PGM(ZAPMBR) PARM('WRKXXX' &MBR)
             DLTOVR     FILE(WRKCUS)
             CALL       PGM(ZAPMBR) PARM('WRKCUS' &MBR)
             GOTO       END
             ENDDO

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&FRDTC)  VALUE(&FRDT)
             CHGVAR     VAR(&TODTC)  VALUE(&TODT)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
/***         SBMJOB     CMD(CALL PGM(ARR985JQ) PARM(&FRDTC &TODTC +
                          &TYP &MBR)) JOBQ(&RUNQ) SCDDATE(&XSCHDT) +
                          SCDTIME(&XSCHTM) ***/
/***         SBMJOB     CMD(CALL PGM(ARR985JQ) PARM(&FRDTC &TODTC +
                          &TYP &LMTYN &MBR)) JOBQ(&RUNQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) ***/
             SBMJOB     CMD(CALL PGM(ARR985JQ) PARM(&FRDTC &TODTC +
                          &TYP &LMTYN &STSSEL &MBR)) JOBQ(&RUNQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'ARR985JQ '

             GOTO       CMDLBL(END)

/** SCREEN1:    SBMJOB     CMD(CALL PGM(ARR985JQ) PARM(&FRDTC &TODTC +
                          &TYP &MBR)) JOBQ(&RUNQ) **/
/** SCREEN1:    SBMJOB     CMD(CALL PGM(ARR985JQ) PARM(&FRDTC &TODTC +
                          &TYP &LMTYN &MBR)) JOBQ(&RUNQ) **/
 SCREEN1:    SBMJOB     CMD(CALL PGM(ARR985JQ) PARM(&FRDTC &TODTC +
                          &TYP &LMTYN &STSSEL &MBR)) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('ARR985JQ  ')

END:
             ENDPGM
