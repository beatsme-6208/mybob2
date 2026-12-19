/*********************************************************************/
/*****  PROGRAM NAME :  ARR895CL                                 *****/
/*****  DESCRIPTION  :  GENERATE LISTING PRIOR TO A/R TO G/L     *****/
/*****                  INTERFACE                                *****/
/*********************************************************************/
/*****  DATE MODIFIED :  21st November 1995                      *****/
/*****  MODIFIED BY   :  Jacinta Kong                            *****/
/*****  NOTES         :  AMEND PROCESSING TO BE BY DATE RANGE    *****/
/*****                   INSTEAD OF A SINGLE DATE                *****/
/*********************************************************************/
/** Modified On  : 13/04/2004                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to add sales/school flag to indicate sales       **/
/**              : & school transactions                            **/
/*********************************************************************/
/** Modified On  : 01/07/2010                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to add multiple store selection                  **/
/*********************************************************************/
             PGM

             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&XFDATE) TYPE(*DEC) LEN(7) VALUE(0)
             DCL        VAR(&XTDATE) TYPE(*DEC) LEN(7) VALUE(0)
             DCL        VAR(&XSTORE) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SLSSCH) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELSTR) TYPE(*CHAR) LEN(1)

             /*****************************/
             /** to add work file member **/
             /*****************************/
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR)
             OVRDBF     FILE(WRKDLC) MBR(&MBR)

             /*****************************************************/
             /*****  Request Date for A/R End of Day Process  *****/
             /*****************************************************/
             CALL       PGM(ARR895) PARM(&CANCOD &XFDATE &XTDATE +
                          &XSTORE &SLSSCH &SELSTR)

             IF         COND(&CANCOD *EQ 'CANCEL  ') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDLC' &MBR)
             GOTO       CMDLBL(END)
             ENDDO

             /*****************************************************/
             /*****    Create A/R to G/L Interface Entries    *****/
             /*****************************************************/
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('CASH_TO_GL')
/**          CALL       PGM(SBM004) PARM('ARR894JQ' &XFDATE &XTDATE +
                          &XSTORE &SLSSCH) **/
             CALL       PGM(SBM006) PARM('ARR894JQ' &XFDATE &XTDATE +
                          &XSTORE &SLSSCH &MBR &SELSTR)
             CALL       PGM(MSGJOBQ) PARM('CASH_TO_GL')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

 END:        ENDPGM
