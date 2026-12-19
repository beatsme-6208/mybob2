             PGM

             DCL        VAR(&INTIME) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CASHNO) TYPE(*DEC) LEN(5 0)
             DCL        VAR(&STR#) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&DRAWER) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&PREDRW) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&REQYN) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TRANTY) TYPE(*DEC) LEN(2 0)
             DCL        VAR(&INV#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CUS#) TYPE(*DEC) LEN(9 0)
             DCL        VAR(&PAYTP1) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&PAYTP2) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&PAYTP3) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&PAYTP4) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&PAYTP5) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&AMT1) TYPE(*DEC) LEN(9 2)
             DCL        VAR(&AMT2) TYPE(*DEC) LEN(9 2)
             DCL        VAR(&AMT3) TYPE(*DEC) LEN(9 2)
             DCL        VAR(&AMT4) TYPE(*DEC) LEN(9 2)
             DCL        VAR(&AMT5) TYPE(*DEC) LEN(9 2)
             DCL        VAR(&TERMID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRTID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRTLOG) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&POSBAT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&DRWOP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TYPE) TYPE(*CHAR) LEN(1)
             DCL        &CATORD *CHAR 1
             DCL        &TXNTYP *CHAR 3

    /* ===================================== */
    /* KEY1 IS REFER TO CMD KEY FOR SCREEN 1 */
    /* KEY2 IS REFER TO CMD KEY FOR SCREEN 2 */
    /* KEY3 IS REFER TO CMD KEY FOR SCREEN 3 */
    /* KEY4 IS REFER TO CMD KEY FOR SCREEN 4 */
    /* KEY5 REFERS TO CMD KEY FOR CREDIT CARD CUSTOMER/INVOICE ENTRY */
    /* KEY6 REFERS TO CMD KEY FOR CREDIT CARD PAYMENT */
    /* ===================================== */

             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY2) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY3) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY4) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY5) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY6) TYPE(*CHAR) LEN(2)

             CHGVAR     VAR(&REQYN) VALUE('N')
             CHGVAR     VAR(&CATORD) VALUE('Y')
             CHGVAR     VAR(&TXNTYP) VALUE('SOE')

    /**/
    /*   CALL CASHIER AUTHORIATION VERFICATION  */
    /**/

 SCREEN1:    CALL       PGM(ARR805) PARM(&CASHNO &STR# &DRAWER +
                          &REQYN &TERMID &PRTID &KEY1 &PREDRW)
             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(ENDALL))

             /**********************************************/
             /** to write foreign currency drawer details **/
             /**********************************************/
             CALL       PGM(ARR734) PARM(&CASHNO &STR# &DRAWER)

    /**/
    /*   CALL CASHIER TRANSACTION TYPE PROMPT */
    /**/

 SCREEN2:    CALL       PGM(ARR806) PARM(&CASHNO &STR# &DRAWER +
                          &TRANTY &TERMID &KEY2 &PREDRW &CATORD +
                          &TXNTYP)

             IF         COND((&KEY2 *EQ 'KA') *OR (&KEY2 *EQ 'KL')) +
                          THEN(GOTO CMDLBL(ENDALL))

    /**/
    /*   TRANSACTION TYPE 01 IS IGNORE BECAUSE IT WILL BE CALL BY */
    /*   POINT OF SALE CL */
    /**/

             IF         COND(&TRANTY *EQ 01) THEN(GOTO CMDLBL(SCREEN2))

             IF         COND((&TRANTY *EQ 02) *OR (&TRANTY *EQ 03)) +
                          THEN(DO)
    /**/
    /*   CALL INVOICE AND CUSTOMER MATCHING PROMPT */
    /**/

             CALL       PGM(ARR807) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &INV# &CUS# &KEY3)
             IF         COND(&KEY3 *EQ 'KA') THEN(GOTO CMDLBL(SCREEN2))
             IF         COND(&KEY3 *EQ 'KG') THEN(DO)
    /**/
    /*   CALL APPLIED CREDIT BALANCE */
    /**/
             CALL       PGM(ARR828) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &INV# &CUS# &TYPE)

             IF         COND(&TYPE *EQ 'N') THEN(DO)
             GOTO       CMDLBL(SCREEN2)
                          ENDDO
    /**/
    /*   CALL PAYMENT SCREEN */
    /**/
             CALL       PGM(ARR808) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &POSBAT &AMT1 &AMT2 &AMT3 +
                          &AMT4 &AMT5 &PAYTP1 &PAYTP2 &PAYTP3 +
                          &PAYTP4 &PAYTP5 &INV# &CUS# &DRWOP +
                          &PRTLOG &INTIME &KEY4 &REQYN)
             IF         COND(&KEY4 *EQ 'KA') THEN(GOTO CMDLBL(SCREEN2))
             IF         COND(&KEY4 *EQ 'KG') THEN(DO)
    /**/
    /*   CALL PRINTING AND DRAWER ACTIVATION */
    /**/

             IF         COND(&DRWOP *EQ 'Y') THEN(DO)
             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POS511)
             ENDDO
             OVRPRTF    FILE(REPPOS) RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(ARR809) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &POSBAT &AMT1 &AMT2 &AMT3 +
                          &AMT4 &AMT5 &PAYTP1 &PAYTP2 &PAYTP3 +
                          &PAYTP4 &PAYTP5 &INV# &CUS# &PRTLOG &INTIME)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT1)

             OVRPRTF    FILE(REPASC) DEVTYPE(*USERASCII) +
                          RPLUNPRT(*NO) OUTQ(&PRTID)
             CALL       PGM(POSCUT)

             GOTO       CMDLBL(SCREEN2)
             ENDDO
             ENDDO
             ENDDO

    /**/
    /*   CALL FOR CREDIT COMPANY PAYMENT PROMPT */
    /**/

             IF         COND(&TRANTY *EQ 04) THEN(DO)
             CALL       PGM(ARR810) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &INV# &CUS# &KEY5)
             IF         COND(&KEY5 *EQ 'KG') THEN(DO)
             CALL       PGM(ARR811) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY &INV# &CUS# &KEY6)
             GOTO       CMDLBL(SCREEN2)
             ENDDO
             ENDDO

    /**/
    /*   CALL FOR PETTY CASH ENTRY */
    /**/
             IF         COND(&TRANTY *EQ 08) THEN(DO)
             CALL       PGM(ARR817) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY)
             GOTO       CMDLBL(SCREEN2)
             ENDDO

    /**/
    /*   CALL FOR CASH LOAN OUT ENTRY */
    /**/
             IF         COND(&TRANTY *EQ 09) THEN(DO)
             CALL       PGM(ARR871) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY)
             GOTO       CMDLBL(SCREEN2)
             ENDDO

    /**/
    /*   CALL FOR CASH LOAN RETURN ENTRY */
    /**/
             IF         COND(&TRANTY *EQ 10) THEN(DO)
             CALL       PGM(ARR872) PARM(&CASHNO &STR# &DRAWER +
                          &TERMID &TRANTY)
             GOTO       CMDLBL(SCREEN2)
             ENDDO

 ENDALL:     ENDPGM
