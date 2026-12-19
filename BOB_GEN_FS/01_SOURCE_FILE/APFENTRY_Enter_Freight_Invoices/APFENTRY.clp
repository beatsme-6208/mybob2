/*********************************************************************/
/*  Modified On  :  15/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to write foreign amounts for foreign vendors     */
/*********************************************************************/
/*  Modified On  :  27/04/2016                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to add apifmd for matched ra freight/other chrgs */
/*********************************************************************/
             /* CL TO RUN ACCOUNTS PAYABLE FREIGHT ENTRY */
             PGM

             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        &WSID *CHAR 10
             DCL        &CANCOD *CHAR 6
             RTVJOBA    JOB(&WSID)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             CALL       PGM(AP0007) PARM('APFENTRY' 'A/P FREIGHT +
                          INVOICE ENTRY' &CANCOD &VENTYP &FWSID)
             IF         COND(&CANCOD *EQ 'CANCEL') THEN(GOTO END)

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       ADDMBR10 ('APIFRT' &WSID)
             CALL       ADDMBR10 ('APAFRT' &WSID)
             CALL       ADDMBR10 ('APIFMD' &WSID)
             OVRDBF     FILE(APIFRT) MBR(&WSID)
             OVRDBF     FILE(APAFRT) MBR(&WSID)
             OVRDBF     FILE(APIFMD) MBR(&WSID)
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(ADDMBR10) PARM('APIFRT' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APAFRT' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APAFRX' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APIFMD' &WSID)
             OVRDBF     FILE(APIFRT) MBR(&FWSID)
             OVRDBF     FILE(APAFRT) MBR(&FWSID)
             OVRDBF     FILE(APAFRX) MBR(&FWSID)
             OVRDBF     FILE(APIFMD) MBR(&WSID)
             ENDDO

             OVRDBF     FILE(APSUPPL1) TOFILE(APSUPPT3)

             IF         COND(&VENTYP *EQ 'L') THEN(CALL PGM(APF001) +
                          PARM(&VENTYP &WSID))
             ELSE       CMD(CALL PGM(APF001) PARM(&VENTYP &FWSID))

             RCLRSC
END:         ENDPGM
