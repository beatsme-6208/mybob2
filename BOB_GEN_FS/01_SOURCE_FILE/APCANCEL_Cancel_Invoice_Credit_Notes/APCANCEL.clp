/*-----------------------------------------------------------*/
/* Modified On  : 26 Oct 95                                  */
/* Modified By  : Lee Lay Eng                                */
/* Modification : Must input Cancel Date from AP0059 & write */
/*                it to GLHEAD/GLJENT instead of using       */
/*                current system date when calling GL0103.   */
/*-----------------------------------------------------------*/
/* Modified On  : 17/08/1999                                 */
/* Modified By  : Chua Ee Shan                               */
/* Modification : to check whether signon user is authorised */
/*              : to perform the cancellation of invoice &   */
/*              : credit note function                       */
/*-----------------------------------------------------------*/
/* Modified On  : 18/04/2005                                 */
/* Modified By  : Chua Ee Shan                               */
/* Modification : to cater foreign amount                    */
/*-----------------------------------------------------------*/

             /* AP CL TO DO INVOICE CANCELATIONS */

             PGM
             DCL        VAR(&YESNO) TYPE(*CHAR) LEN(3)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&NUMBOF) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&MSGNUM) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&SELNAM) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CANCEL) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CHAR3) TYPE(*CHAR) LEN(3)
             DCL        VAR(&OPTION) TYPE(*DEC) LEN(4 0) VALUE(2213)
             DCL        VAR(&COMPNY) TYPE(*DEC) LEN(3) VALUE(0)
        /*   DCL        VAR(&DATE) TYPE(*CHAR) LEN(6)   */
             DCL        VAR(&XDATE) TYPE(*CHAR) LEN(6)

   /*        RTVSYSVAL  SYSVAL(QDATE) RTNVAR(&DATE)                  */
   /*        CVTDAT     DATE(&DATE) TOVAR(&XDATE) FROMFMT(*SYSVAL) + */
   /*                     TOFMT(*MDY) TOSEP(*NONE)                   */

             DCL        VAR(&USERID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&USER01) TYPE(*CHAR) LEN(10)
             DCL        VAR(&USER02) TYPE(*CHAR) LEN(10)
             DCL        VAR(&USER03) TYPE(*CHAR) LEN(10)
             DCL        VAR(&USER04) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MESNUM) TYPE(*DEC) LEN(5 0)

             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&TOTDST) TYPE(*DEC) LEN(9 0)
             DCL        VAR(&TOTDSX) TYPE(*DEC) LEN(9 0)
             DCL        VAR(&NEWJEM) TYPE(*CHAR) LEN(8)

             /**************************************************/
             /*  SEE WHICH COMPANY THEY WANT TO CANCEL FOR     */
             /**************************************************/
             CHGVAR     &SELNAM '        SELECT COMPANY FOR OPEN INVO+
                           ICE CANCELLATION        '
             CALL       GL0026 (&SELNAM &CANCEL)
             IF         COND(&CANCEL *EQ 'CANCEL') THEN(GOTO END)
             /*  GET COMPANY SELECTED (PUT INTO LDA)           */
             RTVDTAARA  DTAARA(*LDA (1 3)) RTNVAR(&CHAR3)
             CHGVAR     VAR(&COMPNY) VALUE(&CHAR3)

             /***************************************************/
             /** to check whether signon user is authorised to **/
             /** perform the cancellation of invoice & credit  **/
             /** note                                          **/
             /***************************************************/
             /** retrieve signon user id **/
             RTVJOBA    USER(&USERID)

             /** retrieve first authorised user id **/
             CHGVAR     VAR(&CTLQS) VALUE(9521)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&USER01) VALUE(&CTLQAL)

             /** retrieve second authorised user id **/
             CHGVAR     VAR(&CTLQS) VALUE(9522)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&USER02) VALUE(&CTLQAL)

             /** retrieve third authorised user id **/
             CHGVAR     VAR(&CTLQS) VALUE(9523)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&USER03) VALUE(&CTLQAL)

             /** retrieve fourth authorised user id **/
             CHGVAR     VAR(&CTLQS) VALUE(9524)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&USER04) VALUE(&CTLQAL)

             IF         COND((&USERID *NE &USER01) *AND (&USERID *NE +
                          &USER02) *AND (&USERID *NE &USER03) *AND +
                          (&USERID *NE &USER04)) THEN(DO)
             CHGVAR     VAR(&MESNUM) VALUE(9521)
             CALL       PGM(MESSAG) PARM(&MESNUM)
             GOTO       CMDLBL(END)
             ENDDO

             /**************************************************/
             /*  SEE IF THERE ARE ANY TO CANCEL                */
             /**************************************************/
             CALL       AP0058 (&YESNO &COMPNY)
             IF         (&YESNO *NE 'YES') DO
             CHGVAR     &MSGNUM 11
             CALL       MESSAG &MSGNUM
             GOTO       END
             ENDDO

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /**************************************************/
             /*   DISPLAY ONES TO BE CANCELLED,AND ALLOW CNCL  */
             /**************************************************/
             CALL       PGM(AP0059) PARM(&CANCOD &XDATE &VENTYP)
             IF         (&CANCOD = 'CANCEL  ') GOTO END

             /**************************************************/
             /*  SEE IF THERE ARE ANY TO CANCEL                */
             /**************************************************/
             CALL       AP0058 (&YESNO &COMPNY)
             IF         (&YESNO *NE 'YES') GOTO END

             /**************************************************/
             /*                                                */
             /**************************************************/
             IF         COND(&VENTYP *EQ 'L') THEN(CALL PGM(GLGET) +
                          PARM('AC' &MBR)) /*      MEMBER    */
             ELSE       CMD(CALL PGM(GLGET) PARM('FC' &MBR)) /*      +
                          MEMBER    */
             CALL       ADDMBR ('GLJENT' &MBR)  /* ADD MBR IF NOT */
             OVRDBF     FILE(GLJENT) MBR(&MBR)
             IF         COND(&VENTYP *EQ 'F') THEN(DO)
             CALL       PGM(ADDMBR) PARM('GLJENX' &MBR) /* ADD MBR +
                          IF NOT */
             OVRDBF     FILE(GLJENX) MBR(&MBR)
             ENDDO
 /*          CALL       AP0057 (&MBR  &NUMBOF)         */
             /* New Cancel Program */
             IF         COND(&VENTYP *EQ 'L') THEN(CALL PGM(AP0808) +
                          PARM(&MBR &NUMBOF &XDATE &VENTYP))
             ELSE       CMD(CALL PGM(AP0846) PARM(&MBR &NUMBOF +
                          &XDATE &VENTYP &NEWJEM &TOTDST &TOTDSX))
             /**************************************************/
             /*                                                */
             /**************************************************/
             IF (&NUMBOF = 0) DO        /* NO GL RECORDS */
             CALL       GL0011 &MBR
             CALL       ZAPMBR ('GLJENT' &MBR)
             IF         COND(&VENTYP *EQ 'F') THEN(CALL PGM(ZAPMBR) +
                          PARM('GLJENX' &MBR))
             GOTO       END
             ENDDO

             IF         COND(&VENTYP *EQ 'F') THEN(DO)
             IF         COND(&TOTDSX *EQ 0) THEN(CALL PGM(ZAPMBR) +
                          PARM('GLJENX' &MBR))
             IF         COND(&TOTDSX *LT &TOTDST) THEN(DO)
             RNMM       FILE(GLJENT) MBR(&MBR) NEWMBR(&NEWJEM)
             IF         COND(&TOTDSX *NE 0) THEN(RNMM FILE(GLJENX) +
                          MBR(&MBR) NEWMBR(&NEWJEM))
             OVRDBF     FILE(GLJENT) MBR(&NEWJEM)
             ENDDO
             ENDDO

             /**************************************************/
             /*                                                */
             /**************************************************/
             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       PGM(GL0012) PARM(&MBR 'INVOICE/CR NOTE +
                          CANCELLATION' 'APCANCEL' 'APCN')
             CALL       PGM(GL0103) PARM(&OPTION &MBR &XDATE)
             ENDDO

             IF         COND(&VENTYP *EQ 'F') THEN(DO)
             IF         COND(&TOTDSX *LT &TOTDST) THEN(DO)
             CALL       PGM(GL0012) PARM(&NEWJEM 'INVOICE/CR NOTE +
                          CANCELLATION' 'APCANCEL' 'APCN')
             CALL       PGM(GL0103) PARM(&OPTION &NEWJEM &XDATE)
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(GL0012) PARM(&MBR 'INVOICE/CR NOTE +
                          CANCELLATION' 'APCANCEL' 'APCN')
             CALL       PGM(GL0103) PARM(&OPTION &MBR &XDATE)
             ENDDO
             ENDDO

             DLTOVR     *ALL
 END:        ENDPGM
