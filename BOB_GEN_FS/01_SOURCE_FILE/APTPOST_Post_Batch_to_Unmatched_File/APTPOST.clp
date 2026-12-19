/************************************************************/
/****** MODIFIED ON : 01/04/93                          *****/
/****** PROGRAMMER  : CATHEIRNE KONG CK                 *****/
/****** YAMAHA REQ  : GST                               *****/
/****** NOTES       : CHECK IF RECORD DUPLICATE IN      *****/
/******               APUMCH/APOPEN/APHIST              *****/
/************************************************************/
/*----------------------------------------------------------*/
/*  Modified On  : 9 Nov 95                                 */
/*  Written By   : Lee Lay Eng                              */
/*  Description  : To rename the new logical file APITRDL1. */
/*********************************************************************/
/*  Modified On  :  14/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to cater foreign amounts for foreign vendors     */
/*********************************************************************/
             /* CL TO POST TRADE PAYABLES TO UNMATCHED */
             PGM
             DCL        &WSID *CHAR 10
             DCL        &MBR  *CHAR 8
             DCL        &ERRYN *CHAR 1
             DCL        &WSID8 *CHAR 8
             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             RTVJOBA    JOB(&WSID)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       ADDMBR10 ('APITRD' &WSID)
             CALL       ADDMBR10 ('APATRD' &WSID)
             OVRDBF     FILE(APITRD) MBR(&WSID)
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(ADDMBR10) PARM('APITRD' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APATRD' &FWSID)
             OVRDBF     FILE(APITRD) MBR(&FWSID)
             ENDDO

             CALL       PGM(APT021) PARM(&ERRYN)
             IF         COND(&ERRYN = 'Y') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO
             DLTOVR     FILE(APITRD)

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       AP0011 ('APTENTRY' &WSID &ERRYN)
             IF         (&ERRYN = 'Y') DO
             CALL       AP0014 &WSID  /* INFORM OF ERROR */
             GOTO       END
             ENDDO
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(AP0011) PARM('APTENTRY' &FWSID &ERRYN)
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
                          PARM('APTENTRY' &WSID))
             ELSE       CMD(CALL PGM(AP0012) PARM('APTENTRY' &FWSID))
             /*-----------------------------------*/
             /*  RENAME MEMBERS RANDOM NUMBER     */
             /*  SO WORKSTATION ENTRY CAN RESUME  */
             /*-----------------------------------*/
             CALL       PGM(MBRGET) PARM(&MBR)
             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             RNMM       FILE(APITRDL1) MBR(&WSID) NEWMBR(&MBR)
             MONMSG     MSGID(CPF9815)
             MONMSG     MSGID(CPF3178)
             ENDDO
             ELSE       CMD(DO)
             RNMM       FILE(APITRDL1) MBR(&FWSID) NEWMBR(&MBR)
             MONMSG     MSGID(CPF9815)
             MONMSG     MSGID(CPF3178)
             ENDDO

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       PGM(RNMMBR10) PARM('APITRD' &WSID &MBR)
             CALL       PGM(RNMMBR10) PARM('APATRD' &WSID &MBR)
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(RNMMBR10) PARM('APITRD' &FWSID &MBR)
             CALL       PGM(RNMMBR10) PARM('APATRD' &FWSID &MBR)
             ENDDO

             /*-----------------------------------*/
             /*  SUBMIT THE UPDATE TO BATCH       */
             /*-----------------------------------*/
             CALL       PGM(SBM001) PARM('APTPOSTQ' &MBR)
             CALL       PGM(MSGJOBQ) PARM('APTPOSTQ')

END:         ENDPGM
