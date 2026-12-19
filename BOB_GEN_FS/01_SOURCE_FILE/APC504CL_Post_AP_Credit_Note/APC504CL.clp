/************************************************************/
/****** MODIFIED ON : 14/06/93                          *****/
/****** PROGRAMMER  : KONG CHEE KWAN (CATHERINE)        *****/
/****** YAMAHA REQ  : Y07008                            *****/
/****** NOTES       : MODIFIED FROM APFPOST             *****/
/************************************************************/
/****** MODIFIED ON : 01/04/93                          *****/
/****** PROGRAMMER  : CATHERINE KONG CK                 *****/
/****** YAMAHA REQ  : GST                               *****/
/****** NOTES       : CHECK IF RECORD DUPLICATE IN      *****/
/******               APOPEN/APHIST                     *****/
/************************************************************/
/*----------------------------------------------------------*/
/*  Modified On  : 9 Nov 95                                 */
/*  Written By   : Lee Lay Eng                              */
/*  Description  : To rename the new logical file APICRNL1. */
/*----------------------------------------------------------*/
/*********************************************************************/
/*  Modified On  :  16/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to cater foreign amounts for foreign vendors     */
/*********************************************************************/
             /* POST ACCOUNTS PAYABLE CREDIT NOTES */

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
             CALL       ADDMBR10 ('APICRN' &WSID)
             CALL       ADDMBR10 ('APACRN' &WSID)
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(ADDMBR10) PARM('APICRN' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APACRN' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APACRX' &FWSID)
             ENDDO

             /*-----------------------------------*/
             IF         COND(&VENTYP *EQ 'L') THEN(OVRDBF +
                          FILE(APICRN) MBR(&WSID))
             ELSE       CMD(OVRDBF FILE(APICRN) MBR(&FWSID))
             CALL       PGM(APC507) PARM(&ERRYN)
             IF         COND(&ERRYN = 'Y') THEN(DO)
             GOTO       CMDLBL(END)
             ENDDO
             DLTOVR     FILE(APICRN)

             /*-----------------------------------*/
             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       AP0011 ('APCRDNT' &WSID &ERRYN)
             IF         (&ERRYN = 'Y') DO
             CALL       AP0014 &WSID  /* INFORM OF ERROR */
             GOTO       END
             ENDDO
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(AP0011) PARM('APCRDNT' &FWSID &ERRYN)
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
                          PARM('APCRDNT' &WSID))
             ELSE       CMD(CALL PGM(AP0012) PARM('APCRDNT' &FWSID))
             /*-----------------------------------*/
             /*  RENAME MEMBERS RANDOM NUMBER     */
             /*  SO WORKSTATION ENTRY CAN RESUME  */
             /*-----------------------------------*/
             CALL       PGM(MBRGET) PARM(&MBR)
             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             RNMM       FILE(APICRNL1) MBR(&WSID) NEWMBR(&MBR)
             MONMSG     MSGID(CPF9815)
             MONMSG     MSGID(CPF3178)
             CALL       PGM(RNMMBR10) PARM('APICRN' &WSID &MBR)
             CALL       PGM(RNMMBR10) PARM('APACRN' &WSID &MBR)
             ENDDO
             ELSE       CMD(DO)
             RNMM       FILE(APICRNL1) MBR(&FWSID) NEWMBR(&MBR)
             MONMSG     MSGID(CPF9815)
             MONMSG     MSGID(CPF3178)
             CALL       PGM(RNMMBR10) PARM('APICRN' &FWSID &MBR)
             CALL       PGM(RNMMBR10) PARM('APACRN' &FWSID &MBR)
             CALL       PGM(RNMMBR10) PARM('APACRX' &FWSID &MBR)
             ENDDO

             /*-----------------------------------*/
             /*  Submit the update to Batch       */
             /*-----------------------------------*/
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('POST_CR_NT')
/***         CALL       PGM(SBM001) PARM('APC504Q' &MBR)**/
             CALL       PGM(SBM002) PARM('APC504Q' &MBR &VENTYP)
             CALL       PGM(MSGJOBQ) PARM('POST_CR_NT')

END:         ENDPGM
