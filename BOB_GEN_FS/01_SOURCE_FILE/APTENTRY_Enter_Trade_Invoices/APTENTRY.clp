/*********************************************************************/
/*  Modified On  :  14/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to write foreign amounts for foreign vendors     */
/*********************************************************************/
             /* CL TO DO TRADE PAYABLES ENTRY */
             PGM

             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&WSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TRDYN) TYPE(*CHAR) LEN(1) VALUE('Y')
             RTVJOBA    JOB(&WSID)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             CALL       PGM(AP0007) PARM('APTENTRY' 'A/P TRADE +
                          INVOICE ENTRY' &CANCOD &VENTYP &FWSID)

             IF         COND(&CANCOD *EQ 'CANCEL') THEN(GOTO END)

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       PGM(ADDMBR10) PARM('APITRD' &WSID)
             CALL       PGM(ADDMBR10) PARM('APATRD' &WSID)

             OVRDBF     FILE(APUMCH) TOFILE(APITRD) MBR(&WSID)
             OVRDBF     FILE(APATRD) MBR(&WSID)
             OVRDBF     FILE(APITRD) MBR(&WSID)
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(ADDMBR10) PARM('APITRD' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APATRD' &FWSID)

             OVRDBF     FILE(APUMCH) TOFILE(APITRD) MBR(&FWSID)
             OVRDBF     FILE(APATRD) MBR(&FWSID)
             OVRDBF     FILE(APITRD) MBR(&FWSID)
             ENDDO

             OVRDBF     FILE(APSUPPL1) TOFILE(APSUPPT1)

             IF         COND(&VENTYP *EQ 'L') THEN(CALL PGM(APT001) +
                          PARM(&TRDYN &VENTYP &WSID))
             ELSE       CMD(CALL PGM(APT001) PARM(&TRDYN &VENTYP +
                          &FWSID))
             RCLRSC

END:         ENDPGM
