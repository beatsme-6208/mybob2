/*********************************************************************/
/** Program Name : DEL551CL                                         **/
/** Created On   : 10/11/2008                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : print non-stock confirmed di listing prompt clp  **/
/*********************************************************************/
             PGM

             /**************************/
             /** to declare variables **/
             /**************************/
             DCL        VAR(&FRCYMD) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&TOCYMD) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&COMKEY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&FRCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&TOCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)

             /*************************************************/
             /** print non-stock confirmed di listing prompt **/
             /*************************************************/
             CALL       PGM(DEL551) PARM(&FRCYMD &TOCYMD &COMKEY)

             /********************************************************/
             /** to branch to end of program if user presses cmd 01 **/
             /********************************************************/
             IF         COND(&COMKEY *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&FRCYMD_C) VALUE(&FRCYMD)
             CHGVAR     VAR(&TOCYMD_C) VALUE(&TOCYMD)

             /*******************************/
             /** to determine name of jobq **/
             /*******************************/
             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             /*******************************************************/
             /** to submit non-stock confirmed di listing printing **/
             /*******************************************************/
             SBMJOB     CMD(CALL PGM(DEL552JQ) PARM(&FRCYMD_C +
                          &TOCYMD_C)) JOB(NON_STK_DI) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('NON_STK_DI')

 END:        ENDPGM
