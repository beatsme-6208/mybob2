/*===================================================================*/
             PGM

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&CYYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CYYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&WTRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&WTRNUC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&WGUSNM) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTYPE) TYPE(*CHAR) LEN(1)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
             DCL        VAR(&KEY) TYPE(*CHAR) LEN(2)


      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)


        /*   To request screen                        **/

             CALL       PGM(SST545) PARM(&INNBR &KEY &CTYPE &CYYMM +
                          &WTRNUM &WGUSNM)

             IF         COND(&KEY *EQ 'KA') THEN(GOTO CMDLBL(END))

             CHGVAR     VAR(&CYYMMC) VALUE(&CYYMM)
             CHGVAR     VAR(&WTRNUC) VALUE(&WTRNUM)

  /* SUBMIT REPORT IN BATCH*/

             SBMJOB     CMD(CALL PGM(SST546) PARM(&CTYPE &CYYMMC +
                          &WTRNUC &WGUSNM)) JOB(SST536) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SST546')

 END:        ENDPGM
