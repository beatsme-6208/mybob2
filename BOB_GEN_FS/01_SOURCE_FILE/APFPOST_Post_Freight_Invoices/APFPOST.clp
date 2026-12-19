/************************************************************/
/****** MODIFIED ON : 01/04/93                          *****/
/****** PROGRAMMER  : CATHEIRNE KONG CK                 *****/
/****** YAMAHA REQ  : GST                               *****/
/****** NOTES       : CHECK IF RECORD DUPLICATE IN      *****/
/******               APOPEN/APHIST                     *****/
/************************************************************/
/*----------------------------------------------------------*/
/*  Modified On  : 9 Nov 95                                 */
/*  Written By   : Lee Lay Eng                              */
/*  Description  : To rename the new logical file APIFRTL1. */
/*----------------------------------------------------------*/
/*  Modified On  :  15/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to cater foreign amounts for foreign vendors     */
/*********************************************************************/
/*  Modified On  :  28/04/2016                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to add matched ra freight/other charges info     */
/*********************************************************************/

             /* POST FREIGHT INVOICES */
             PGM
             DCL        &WSID *CHAR 10
             DCL        &MBR  *CHAR 8
             DCL        &ERRYN *CHAR 1
             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             RTVJOBA    JOB(&WSID)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       ADDMBR10 ('APIFRT' &WSID)
             CALL       ADDMBR10 ('APAFRT' &WSID)
             CALL       ADDMBR10 ('APIFMD' &WSID)
             OVRDBF     FILE(APIFRT) MBR(&WSID)
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(ADDMBR10) PARM('APIFRT' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APAFRT' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APAFRX' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APIFMD' &FWSID)
             OVRDBF     FILE(APIFRT) MBR(&FWSID)
             ENDDO

             CALL       PGM(APF021) PARM(&ERRYN)
             IF         COND(&ERRYN = 'Y') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO
             DLTOVR     FILE(APIFRT)

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       AP0011 ('APFENTRY' &WSID &ERRYN)
             IF         (&ERRYN = 'Y') DO
             CALL       AP0014 &WSID  /* INFORM OF ERROR */
             GOTO       END
             ENDDO
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(AP0011) PARM('APFENTRY' &FWSID &ERRYN)
             IF         COND(&ERRYN = 'Y') THEN(DO)
             CALL       PGM(AP0014) PARM(&FWSID) /* INFORM OF ERROR */
             GOTO       CMDLBL(END)
             ENDDO
             ENDDO

             /*-----------------------------------*/
             /*  NOW DO THE UPDATE                */
             /*-----------------------------------*/
             /*     REMOVE BATCH CONTROL RECORD   */
             /*-----------------------------------*/
             IF         COND(&VENTYP *EQ 'L') THEN(CALL PGM(AP0012) +
                          PARM('APFENTRY' &WSID))
             ELSE       CMD(CALL PGM(AP0012) PARM('APFENTRY' &FWSID))

             /*-----------------------------------*/
             /*  RENAME MEMBERS RANDOM NUMBER     */
             /*  SO WORKSTATION ENTRY CAN RESUME  */
             /*-----------------------------------*/
             CALL       MBRGET &MBR
             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             RNMM       FILE(APIFRTL1) MBR(&WSID) NEWMBR(&MBR)
             MONMSG     MSGID(CPF9815)
             MONMSG     MSGID(CPF3178)
             CALL       PGM(RNMMBR10) PARM('APIFRT' &WSID &MBR)
             CALL       PGM(RNMMBR10) PARM('APAFRT' &WSID &MBR)
             CALL       PGM(RNMMBR10) PARM('APIFMD' &WSID &MBR)
             ENDDO
             ELSE       CMD(DO)
             RNMM       FILE(APIFRTL1) MBR(&FWSID) NEWMBR(&MBR)
             MONMSG     MSGID(CPF9815)
             MONMSG     MSGID(CPF3178)
             CALL       PGM(RNMMBR10) PARM('APIFRT' &FWSID &MBR)
             CALL       PGM(RNMMBR10) PARM('APAFRT' &FWSID &MBR)
             CALL       PGM(RNMMBR10) PARM('APAFRX' &FWSID &MBR)
             CALL       PGM(RNMMBR10) PARM('APIFMD' &FWSID &MBR)
             ENDDO

             /*-----------------------------------*/
             /*  SUBMIT THE UPDATE TO BATCH       */
             /*-----------------------------------*/
/**********  CALL       SBM001 ('APFPOSTQ' &MBR)***********/
             CALL       PGM(SBM002) PARM('APFPOSTQ' &MBR &VENTYP)
             CALL       MSGJOBQ 'APFPOSTQ'
END:         ENDPGM
