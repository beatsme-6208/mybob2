/*********************************************************************/
/*  Modified On  :  15/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to cater foreign amounts for foreign vendors     */
/*********************************************************************/
/*  Modified On  :  27/04/2016                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to add matched ra freight/other charges info     */
/*********************************************************************/
             /* LIST THE FREIGHT PAYABLES WORKSTATION FILE */
             PGM
             DCL        &WSID *CHAR 10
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
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('AP_FR_LIST')
             CALL       SBM001A ('APF002CL' &WSID)
             CALL       MSGJOBQ ('AP_FR_LIST')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(ADDMBR10) PARM('APIFRT' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APAFRT' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APAFRX' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APIFMD' &FWSID)
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('AP_FR_LIST')
             CALL       PGM(SBM001A) PARM('APF002CL' &FWSID)
             CALL       PGM(MSGJOBQ) PARM('AP_FR_LIST')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
             ENDDO

 END:        ENDPGM
