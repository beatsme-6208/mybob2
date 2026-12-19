/************************************************************/
/****** MODIFIED ON : 11/06/93                          *****/
/****** PROGRAMMER  : KONG CHEE KWAN (CATHERINE)        *****/
/****** YAMAHA REQ  : Y07008                            *****/
/****** NOTES       : MODIFIED FROM APFENTRY            *****/
/************************************************************/
/****** Modified On : 08/01/1999                        *****/
/****** Modified By : Chua Ee Shan                      *****/
/****** Modification: remove overriding APSUPPL1 to     *****/
/******             : APSUPPT3                          *****/
/*********************************************************************/
/*  Modified On  :  16/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to write foreign amounts for foreign vendors     */
/*********************************************************************/

             /* CL TO RUN A/P CREDIT NOTE */
             PGM

             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        &CANCOD *CHAR 6
             DCL        &CRNMBR *CHAR 10
             CHGVAR     &CRNMBR 'CR_NOTE'
             RTVJOBA    JOB(&CRNMBR)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             CALL       PGM(AP0803) PARM('APCRDNT' 'ACCT PAYABLE +
                          CREDIT NOTE ENTRY' &CANCOD &VENTYP &FWSID)
             IF         COND(&CANCOD *EQ 'CANCEL') THEN(GOTO END)

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       ADDMBR10 ('APICRN' &CRNMBR)
             CALL       ADDMBR10 ('APACRN' &CRNMBR)
             OVRDBF     FILE(APICRN) MBR(&CRNMBR)
             OVRDBF     FILE(APACRN) MBR(&CRNMBR)
             CALL       PGM(APC501) PARM(&VENTYP &CRNMBR)
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(ADDMBR10) PARM('APICRN' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APACRN' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APACRX' &FWSID)
             OVRDBF     FILE(APICRN) MBR(&FWSID)
             OVRDBF     FILE(APACRN) MBR(&FWSID)
             OVRDBF     FILE(APACRX) MBR(&FWSID)
             CALL       PGM(APC501) PARM(&VENTYP &FWSID)
             ENDDO

/*           OVRDBF     FILE(APSUPPL1) TOFILE(APSUPPT3)*/
/***         CALL       PGM(APC501) **/
             RCLRSC
END:         ENDPGM
