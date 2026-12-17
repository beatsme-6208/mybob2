/*===================================================================*/
             PGM

             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&EXMNUM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EXMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&STRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&PERIOD) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&PERC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&SEL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC802')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
/*                                                                   */
/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/

             CALL       PGM(SFC802) PARM(&STRNUM &PERIOD +
                          &EXMNUM &SEL &KEY1 )

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&PERC) VALUE(&PERIOD)
             CHGVAR     VAR(&STRC) VALUE(&STRNUM)
             CHGVAR     VAR(&EXMC) VALUE(&EXMNUM)

             SBMJOB     CMD(CALL PGM(SFC803) PARM(&STRC &PERC +
                          &EXMC &SEL)) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SFC803JQ')

 END:        ENDPGM
/*                                                                   */
