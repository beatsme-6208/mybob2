/************************************************************/
/******                                                 *****/
/****** MODIFIED ON : 14/06/93                          *****/
/****** PROGRAMMER  : KONG CHEE KWAN (CATHERINE)        *****/
/****** YAMAHA REQ  : Y07008                            *****/
/****** NOTES       : MODIFIED FROM APFLIST             *****/
/******                                                 *****/
/*********************************************************************/
/*  Modified On  :  16/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to cater foreign amounts for foreign vendors     */
/*********************************************************************/
             /* LIST THE AP CREDIT NOTES WORKSTATION FILE */
             PGM
             DCL        &CRNMBR *CHAR 10
             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             CHGVAR     &CRNMBR 'CR_NOTE'
             RTVJOBA    JOB(&CRNMBR)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       ADDMBR10 ('APICRN' &CRNMBR)
             CALL       ADDMBR10 ('APACRN' &CRNMBR)
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('AP_CRD_LST')
             CALL       SBM001A ('APC503CL' &CRNMBR)
             CALL       MSGJOBQ ('AP_CRD_LST')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(ADDMBR10) PARM('APICRN' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APACRN' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APACRX' &FWSID)
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('AP_CRD_LST')
             CALL       PGM(SBM001A) PARM('APC503CL' &FWSID)
             CALL       PGM(MSGJOBQ) PARM('AP_CRD_LST')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
             ENDDO

 END:        ENDPGM
