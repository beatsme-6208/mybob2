/*********************************************************************/
/*****  DATE MODIFIED :  17th November 1995                      *****/
/*****  MODIFIED BY   :  Jacinta Kong                            *****/
/*****  NOTES         :  AMEND PROCESSING TO BE BY DATE RANGE    *****/
/*****                   INSTEAD OF A SINGLE DATE                *****/
/*********************************************************************/
             PGM

             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&XFDATE) TYPE(*DEC) LEN(7) VALUE(0)
             DCL        VAR(&XTDATE) TYPE(*DEC) LEN(7) VALUE(0)

            /********************************************************/
            /*****   Request Dates for A/R End of Day Process   *****/
            /********************************************************/
             CALL       PGM(ARR815) PARM(&CANCOD &XFDATE &XTDATE)

             IF         COND(&CANCOD *EQ 'CANCEL  ') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO

            /********************************************************/
            /*****     Create A/R to G/L Interface entries      *****/
            /********************************************************/
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('CASH_TO_GL')
             CALL       PGM(SBM002) PARM('ARR814JQ' &XFDATE &XTDATE)
             CALL       PGM(MSGJOBQ) PARM('CASH_TO_GL')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')

 END:        ENDPGM
