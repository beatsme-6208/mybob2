/*  Date     Name     Description                                    */
/* 020315    TAYLH    Add parameters Franchise/Licensee id from & to */
/*                    & ITMYM                                        */
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC781')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&ITMYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&ITMYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&FIDFR) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDFRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FIDTO) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDTOC) TYPE(*CHAR) LEN(3)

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
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/
             CALL       PGM(SFC781) PARM(&INNBR &KEY1 &FIDFR &FIDTO +
                         &YYMM &ITMYM)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)
             CHGVAR     VAR(&ITMYMC) VALUE(&ITMYM)
             CHGVAR     VAR(&YYMMC) VALUE(&YYMM)
             CHGVAR     VAR(&FIDFRC) VALUE(&FIDFR)
             CHGVAR     VAR(&FIDTOC) VALUE(&FIDTO)

             /** to submit job as batch job **/

             SBMJOB     CMD(CALL PGM(SFC751) PARM(&FIDFRC &FIDTOC +
                        &YYMMC &ITMYMC)) JOB(SFC751)

             CALL       PGM(MSGJOBQ) PARM('SFC751')

 END:        ENDPGM
