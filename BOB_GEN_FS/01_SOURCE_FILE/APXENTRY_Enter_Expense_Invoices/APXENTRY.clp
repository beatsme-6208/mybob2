/*********************************************************************/
/*  Modified On  :  14/04/2005                                       */
/*  Modified By  :  Chua Ee Shan                                     */
/*  Modification :  to write foreign amounts for foreign vendors     */
/*********************************************************************/
             /* AP EXPENSE INVOICE DATA ENTRY ROUTINE */
             PGM

             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&WSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(6)

             RTVJOBA    JOB(&WSID)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       ADDMBR10 ('APIEXP' &WSID)
             CALL       ADDMBR10 ('APAEXP' &WSID)
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(ADDMBR10) PARM('APIEXP' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APAEXP' &FWSID)
             CALL       PGM(ADDMBR10) PARM('APAEXX' &FWSID)
             ENDDO

             CALL       PGM(APX007) PARM('APXENTRY' 'A/P EXPENSE +
                          INVOICE ENTRY' &CANCOD &VENTYP &FWSID)

             IF         COND(&CANCOD *EQ 'CANCEL') THEN(GOTO +
                          CMDLBL(END))

             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             OVRDBF     FILE(APIEXP) MBR(&WSID)
             OVRDBF     FILE(APAEXP) MBR(&WSID)
             ENDDO
             ELSE       CMD(DO)
             OVRDBF     FILE(APIEXP) MBR(&FWSID)
             OVRDBF     FILE(APAEXP) MBR(&FWSID)
             OVRDBF     FILE(APAEXX) MBR(&FWSID)
             ENDDO

             OVRDBF     FILE(APSUPPL1) TOFILE(APSUPPT2)

             IF         COND(&VENTYP *EQ 'L') THEN(CALL PGM(APX001) +
                          PARM(&VENTYP &WSID))
             ELSE       CMD(CALL PGM(APX001) PARM(&VENTYP &FWSID))

             DLTOVR     FILE(APIEXP)
             DLTOVR     FILE(APAEXP)
             DLTOVR     FILE(APSUPPL1)
             IF         COND(&VENTYP *EQ 'F') THEN(DLTOVR FILE(APAEXX))

END:         ENDPGM
