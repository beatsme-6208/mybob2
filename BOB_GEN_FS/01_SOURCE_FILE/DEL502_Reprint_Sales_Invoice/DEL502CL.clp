/***************************************************************/
/* YAMAHA MUSIC (ASIA) PTE LTD,INFORMATION TECHNOLOGY DIVISION */
/*-------------------------------------------------------------*/
/* PROGRAM NAME : DEL502CL                                     */
/* MODIFIED ON  : 31/05/93                                     */
/* PROGRAMMER   : JULIE KUAH                                   */
/* YAMAHA REQ   : Y12001                                       */
/* NOTES        : CL TO CALL RE-PRINT OF DELIVERY NOTE/        */
/*                INVOICE.                                     */
/*                                                             */
/***************************************************************/
             PGM
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CANCD) TYPE(*CHAR) LEN(6)
             DCL        VAR(&PRTID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&RTNCDE) TYPE(*CHAR) LEN(1)
             DCL        &PP *DEC (3 0)
             DCL        &CTLQNV  *DEC (10 3)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4) VALUE(0)
             DCL        VAR(&PRTDN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&PRTPK) TYPE(*CHAR) LEN(1)

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('LIMITS' &MBR)
             OVRDBF     FILE(LIMITS) MBR(&MBR)

             CHGVAR     &CTLQS VALUE(9394)
             CALL       MENU16 (&CTLQS ' ' ' ' &CTLQNV ' ' ' ')
             CHGVAR     &PP VALUE(&CTLQNV * 1000)

  /*=================================================================*/
  /*  Select DI to be Re-printed - output to LIMITS file             */
  /*=================================================================*/
             CALL       PGM(DEL502) PARM(&CANCD &PRTID)

             IF         COND(&CANCD *EQ 'CANCEL') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('LIMITS' &MBR)
             GOTO       CMDLBL(END)
             ENDDO

  /*=================================================================*/
  /*  Submit Job to print Delivery Note/Invoice                      */
  /*=================================================================*/
             CALL       CHKOBJ (&PRTID '*OUTQ      ' &RTNCDE)

             IF         COND(&PP *EQ 1) THEN(DO)

             IF         (&RTNCDE *EQ 'Y') THEN(DO)
             OVRPRTF    FILE(DEL547IP) RPLUNPRT(*NO) OUTQ(&PRTID)
             ENDDO

             CALL       PGM(DEL547) PARM(&PRTPK &PRTDN)
                                  /* INFOPRINT FORMAT DI */
             GOTO       CMDLBL(JUMP)
             ENDDO

             IF         (&RTNCDE *EQ 'Y') THEN(DO)
             OVRPRTF    FILE(REPORT) RPLUNPRT(*NO) OUTQ(&PRTID)
             ENDDO

             CALL       DEL515

 JUMP:       CALL       PGM(ZAPMBR) PARM('LIMITS' &MBR)

 END:        ENDPGM

