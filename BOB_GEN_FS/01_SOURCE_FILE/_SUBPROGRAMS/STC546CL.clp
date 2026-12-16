/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('STC546')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&BATCH) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&BATCHC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TYPE) TYPE(*CHAR) LEN(1)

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

             CALL       PGM(STC546) PARM(&INNBR &KEY1 &BATCH &TYPE)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&BATCHC) VALUE(&BATCH)
   /***                                                            **/
             IF         COND(&TYPE *EQ '7') THEN(DO)
             OVRPRTF    FILE(SXM715RP) PAGESIZE(*N 180) CPI(12) +
                          DUPLEX(*YES)
             CALL       PGM(SXM715) PARM(&BATCHC)
             OVRPRTF    FILE(STC547R2) PAGESIZE(*N 180) CPI(12) +
                          DUPLEX(*YES)
             CALL       PGM(STC547) PARM(&BATCHC)
             ENDDO
   /***                                                            **/
             IF         COND(&TYPE *EQ '6') THEN(DO)
             OVRPRTF    FILE(SST220RP) PAGESIZE(*N 180) CPI(12) +
                          DUPLEX(*YES)
             CALL       PGM(SST220) PARM(&BATCHC)
             OVRPRTF    FILE(STC547R2) PAGESIZE(*N 180) CPI(12) +
                          DUPLEX(*YES)
             CALL       PGM(STC547) PARM(&BATCHC)
             ENDDO
   /***                                                            **/
             IF         COND(&TYPE *EQ '5') THEN(DO)
             OVRPRTF    FILE(STC547R2) PAGESIZE(*N 180) CPI(12) +
                          DUPLEX(*YES)
             CALL       PGM(STC547) PARM(&BATCHC)
             CALL       PGM(STC890CL) PARM(&BATCHC)
             ENDDO
   /***                                                            **/
             IF         COND(&TYPE *EQ '4') THEN(DO)
             OVRPRTF    FILE(STC547R2) PAGESIZE(*N 180) CPI(12) +
                          DUPLEX(*YES)
             CALL       PGM(STC547) PARM(&BATCHC)
             CALL       PGM(STC876CL) PARM(&BATCHC)
             ENDDO

   /***                                                            **/
             IF         COND(&TYPE *EQ '3') THEN(DO)
             SBMJOB     CMD(CALL PGM(SXM664CL) PARM(&BATCHC)) +
                          JOB(STC546) JOBQ(&JOBQ)
             ENDDO
   /***                                                            **/
             IF         COND(&TYPE *EQ '2' ) THEN(DO)
             OVRPRTF    FILE(STC547R2) PAGESIZE(*N 180) CPI(12) +
                          DUPLEX(*YES)
 /**         SBMJOB     CMD(CALL PGM(STC547) PARM(&BATCHC)) +  **/
 /**                      JOB(STC546) JOBQ(&JOBQ)              **/
             CALL       PGM(STC547) PARM(&BATCHC)
             ENDDO
   /***                                                            **/
             IF         COND(&TYPE *EQ '1') THEN(DO)
             OVRPRTF    FILE(STC755RP) PAGESIZE(*N 180) CPI(12) +
                          DUPLEX(*YES)
 /**         SBMJOB     CMD(CALL PGM(STC755) PARM(&BATCHC)) +   **/
 /**                      JOB(STC755) JOBQ(&JOBQ)               **/
 /**         CALL       PGM(MSGJOBQ) PARM('STC546')             **/
             CALL       PGM(STC755) PARM(&BATCHC)
             ENDDO

 END:        ENDPGM
