/*********************************************************************/
/** Program Name : ARR587CL                                         **/
/** Created On   : 07/11/2014                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Print Bounced/Invalid Cheque Control Listing CLP **/
/*********************************************************************/
             PGM

             /**************************/
             /** to declare variables **/
             /**************************/
             DCL        VAR(&FRCYMD) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&TOCYMD) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&FRCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&TOCYMD_C) TYPE(*CHAR) LEN(7)
             DCL        VAR(&FRDMYY) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TODMYY) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FRDMYY_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODMYY_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SORTBY) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&SORTBY_C) TYPE(*CHAR) LEN(1)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             /****************************************************/
             /** to print bounced cheque control listing prompt **/
             /****************************************************/
             CALL       PGM(ARR587) PARM(&FRCYMD &TOCYMD &FRDMYY +
                          &TODMYY &SORTBY &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /******************************************/
             /** to change variables from dec to char **/
             /******************************************/
             CHGVAR     VAR(&FRCYMD_C) VALUE(&FRCYMD)
             CHGVAR     VAR(&TOCYMD_C) VALUE(&TOCYMD)
             CHGVAR     VAR(&FRDMYY_C) VALUE(&FRDMYY)
             CHGVAR     VAR(&TODMYY_C) VALUE(&TODMYY)
             CHGVAR     VAR(&SORTBY_C) VALUE(&SORTBY)

             /*******************************************************/
             /** to submit printing bounced cheque control listing **/
             /*******************************************************/
             SBMJOB     CMD(CALL PGM(ARR588JQ) PARM(&FRCYMD_C +
                          &TOCYMD_C &FRDMYY_C &TODMYY_C &SORTBY_C)) +
                          JOB(BOUNCE_CHQ)

             CALL       PGM(MSGJOBQ) PARM('BOUNCE_CHQ')

 END:        ENDPGM
