/*********************************************************************/
/*  Modified On  :  15/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to cater foreign amounts for foreign vendors     */
/*********************************************************************/
             /* CL TO SUBMIT LIST OF EXPENSE INVOICES */
             PGM
             DCL        &WSID *CHAR 10
             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             RTVJOBA    JOB(&WSID)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       ADDMBR10 ('APIEXP' &WSID)
             CALL       ADDMBR10 ('APAEXP' &WSID)
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('AP_EX_LIST')
             CALL       SBM001A ('APX002CL' &WSID)
             CALL       MSGJOBQ ('AP_EX_LIST')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(ADDMBR10) PARM('APIEXP' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APAEXP' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APAEXX' &FWSID)
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('AP_EX_LIST')
             CALL       SBM001A ('APX002CL' &FWSID)
             CALL       MSGJOBQ ('AP_EX_LIST')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
             ENDDO

 END:        ENDPGM
