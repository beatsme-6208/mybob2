/*********************************************************************/
/*  Modified On  :  14/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to cater foreign amounts for foreign vendors     */
/*********************************************************************/
             /* CL TO INITIATE TRADE PAYABLES LISTING */
             PGM

             DCL        VAR(&WSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             RTVJOBA    JOB(&WSID)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       ADDMBR10 ('APITRD' &WSID)
             CALL       ADDMBR10 ('APATRD' &WSID)
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('AP_TR_LIST')
             CALL       SBM001A ('APT002CL' &WSID)
             CALL       MSGJOBQ ('AP_TR_LIST')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(ADDMBR10) PARM('APITRD' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APATRD' &FWSID)
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('AP_TR_LIST')
             CALL       SBM001A ('APT002CL' &FWSID)
             CALL       MSGJOBQ ('AP_TR_LIST')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
             ENDDO

 END:        ENDPGM
