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
/*  Description  : To rename the new logical file APIEXPL1. */
/*----------------------------------------------------------*/
/*  Modified On  :  15/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to cater foreign amounts for foreign vendors     */
/*********************************************************************/

             /* POST AP BATCHES TO GL & AL */
             PGM
             DCL        VAR(&WSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&ERRYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             RTVJOBA    JOB(&WSID)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       PGM(ADDMBR10) PARM('APIEXP' &WSID)
             CALL       PGM(ADDMBR10) PARM('APAEXP' &WSID)
             OVRDBF     FILE(APIEXP) MBR(&WSID)
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(ADDMBR10) PARM('APIEXP' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APAEXP' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APAEXX' &FWSID)
             OVRDBF     FILE(APIEXP) MBR(&FWSID)
             ENDDO

             /*-----------------------------------*/
             CALL       PGM(APX021) PARM(&ERRYN)
             IF         COND(&ERRYN = 'Y') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO
             DLTOVR     FILE(APIEXP)

             /*-----------------------------------*/
             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       AP0011 ('APXENTRY' &WSID &ERRYN)
             IF         (&ERRYN = 'Y') DO
             CALL       AP0014 &WSID  /* INFORM OF ERROR */
             GOTO       END
             ENDDO
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(AP0011) PARM('APXENTRY' &FWSID &ERRYN)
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
                          PARM('APXENTRY' &WSID))
             ELSE       CMD(CALL PGM(AP0012) PARM('APXENTRY' &FWSID))

             /*-----------------------------------*/
             /*  RENAME MEMBERS RANDOM NUMBER     */
             /*  SO WORKSTATION ENTRY CAN RESUME  */
             /*-----------------------------------*/
             CALL       PGM(MBRGET) PARM(&MBR)
             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             RNMM       FILE(APIEXPL1) MBR(&WSID) NEWMBR(&MBR)
             MONMSG     MSGID(CPF9815)
             MONMSG     MSGID(CPF3178)
             CALL       PGM(RNMMBR10) PARM('APIEXP' &WSID &MBR)
             CALL       PGM(RNMMBR10) PARM('APAEXP' &WSID &MBR)
             ENDDO
             ELSE       CMD(DO)
             RNMM       FILE(APIEXPL1) MBR(&FWSID) NEWMBR(&MBR)
             MONMSG     MSGID(CPF9815)
             MONMSG     MSGID(CPF3178)
             CALL       PGM(RNMMBR10) PARM('APIEXP' &FWSID &MBR)
             CALL       PGM(RNMMBR10) PARM('APAEXP' &FWSID &MBR)
             CALL       PGM(RNMMBR10) PARM('APAEXX' &FWSID &MBR)
             ENDDO

             /*-----------------------------------*/
             /*  SUBMIT THE UPDATE TO BATCH       */
             /*-----------------------------------*/
/*********   CALL       PGM(SBM001) PARM('APXPOSTQ' &MBR)********/
             CALL       PGM(SBM002) PARM('APXPOSTQ' &MBR &VENTYP)
             CALL       PGM(MSGJOBQ) PARM('APXPOSTQ')

END:         ENDPGM
