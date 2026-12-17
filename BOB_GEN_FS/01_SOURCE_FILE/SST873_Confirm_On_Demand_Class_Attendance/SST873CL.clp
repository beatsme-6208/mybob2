/*===================================================================*/
/*  Program     :  SST873CL                                          */
/*  Created By  :  Janice Tay                                        */
/*  Created Date:  14 Dec 2009                                       */
/*  Date    By     Description                                       */
/*===================================================================*/
             PGM

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
/*===================================================================*/

 SCREEN1:    CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSCH' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKSCN' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKSCNL2' 'WRKSCN' &MBR1)
             OVRDBF     FILE(WRKSCH) MBR(&MBR1)
             OVRDBF     FILE(WRKSCN) MBR(&MBR1)
             OVRDBF     FILE(WRKSCNL2) MBR(&MBR1)

             CALL       PGM(SST873) PARM(&KEY1)
             IF         COND(&KEY1 *EQ 'KA') THEN(DO)

   /* Clear work file and return to main menu */
             DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKSCH' &MBR1)
             CALL       ZAPMBR ('WRKSCNL2' &MBR1)
             CALL       ZAPMBR ('WRKSCN' &MBR1)
             GOTO CMDLBL(END)
             ENDDO

             DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKSCNL2' &MBR1)

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
    /*  TXN QUEUE IS STRJOBQ */

             CHGVAR     VAR(&CTLQS) VALUE(9325)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             SBMJOB     CMD(CALL PGM(SPM522JQ) PARM(&MBR1)) +
                   JOB(SPM522JQ) JOBQ(&RUNQ)
             SBMJOB     CMD(CALL PGM(SST877JQ) PARM(&MBR1)) +
                   JOB(SST877JQ) JOBQ(&RUNQ)

             GOTO CMDLBL(SCREEN1)

 END:        ENDPGM
